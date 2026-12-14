import '../ai_server.dart';
import '../models.dart';

/// One sentence of the conversation so far.
typedef Said = ({bool byResident, String text});

/// What the model decided about a sentence. `help` calls a caregiver and `staff`
/// refers the resident to staff, both with the app's own sentences. Only `chat`
/// has a reply.
enum AnswerKind { help, staff, chat }

typedef Answer = ({AnswerKind kind, String reply});

/// Writes replies that fit what was said. It is asked only about a sentence that
/// passed the safety check, and [history] holds only such sentences.
abstract interface class ReplySource {
  /// Returns null when there is no reply; the companion then uses a prepared one.
  Future<Answer?> reply({
    required Resident resident,
    required Topic topic,
    required List<String> details,
    required List<Said> history,
    required String sentence,
  });
}

/// Replies from an AI model, through the server.
class AiReplies implements ReplySource {
  AiReplies(this._server);

  /// After this, a prepared reply is better than more silence (NFR-1).
  static const patience = Duration(seconds: 5);

  final AiServer _server;

  @override
  Future<Answer?> reply({
    required Resident resident,
    required Topic topic,
    required List<String> details,
    required List<Said> history,
    required String sentence,
  }) async {
    // Only the preferred name: never the full name, the room or the family
    // (NFR-5).
    final answer = await _server.post('/reply', {
      'language': resident.language.code,
      'name': resident.nameToUse,
      'form': resident.addressForm.name,
      'topic': topic.name,
      'details': details,
      'avoid': resident.topicsToAvoid,
      'history': [
        for (final said in history)
          {'by': said.byResident ? 'resident' : 'companion', 'text': said.text},
      ],
      'sentence': sentence,
    }, timeout: patience);
    final kind = AnswerKind.values.asNameMap()[answer?['kind']];
    final reply = answer?['reply'];
    return kind == null || reply is! String ? null : (kind: kind, reply: reply);
  }
}
