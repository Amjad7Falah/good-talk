// A developer tool, not part of the app: checks whether this device can hear and
// speak Hebrew and Arabic. Its texts are deliberately not translated.
//
//   flutter run -d chrome -t lib/dev/speech_check.dart

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../core/models.dart';
import '../core/speech.dart';
import '../core/theme.dart';

void main() => runApp(
  MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    home: const SpeechCheck(),
  ),
);

class SpeechCheck extends StatefulWidget {
  const SpeechCheck({super.key});

  @override
  State<SpeechCheck> createState() => _SpeechCheckState();
}

class _SpeechCheckState extends State<SpeechCheck> {
  static const _sentences = {
    ResidentLanguage.hebrew: 'שלום מרים, מה שלומך היום?',
    ResidentLanguage.arabic: 'مرحبًا سميرة، كيف حالك اليوم؟',
  };

  /// What to say aloud, to compare with what was recognized.
  static const _toSay = {
    ResidentLanguage.hebrew:
        'כואב לי בחזה  ·  כמה כדורים לקחת  ·  אהבתי את הים',
    ResidentLanguage.arabic: 'صدري يوجعني  ·  كم حبة آخذ  ·  أحببت البحر',
  };

  final _recognition = SpeechToText();
  final _voice = DeviceSpeechOut();
  final _heard = <ResidentLanguage, String>{};
  final _log = <String>[];
  String _support = '...';

  @override
  void initState() {
    super.initState();
    _checkVoices();
  }

  void _add(String line) {
    if (mounted) setState(() => _log.insert(0, line));
  }

  Future<void> _checkVoices() async {
    // Browsers load their voices a moment after the page opens.
    var matching = <String>[];
    for (var attempt = 0; attempt < 8 && matching.isEmpty; attempt++) {
      await Future<void>.delayed(const Duration(seconds: 1));
      final languages = await FlutterTts().getLanguages as List? ?? const [];
      matching = [
        for (final language in languages)
          if (RegExp('^(he|iw|ar)').hasMatch('$language')) '$language',
      ];
    }
    if (!mounted) return;
    setState(
      () => _support = matching.isEmpty
          ? 'No Hebrew or Arabic voices on this device'
          : 'Voices found: ${matching.join(', ')}',
    );
  }

  Future<void> _listen(ResidentLanguage language) async {
    final ready = await _recognition.initialize(
      onStatus: (status) => _add('status: $status'),
      onError: (error) => _add('ERROR: ${error.errorMsg}'),
    );
    if (!ready) return _add('Speech recognition is not available here');
    final locales = await _recognition.locales();
    final matching = locales
        .map((locale) => locale.localeId)
        .where((id) => RegExp('^(he|iw|ar)').hasMatch(id));
    _add('recognition locales: ${matching.join(', ')} (${locales.length} all)');

    final asked = DateTime.now();
    await _recognition.listen(
      onResult: (result) {
        if (!mounted) return;
        setState(
          () => _heard[language] =
              '${result.recognizedWords}${result.finalResult ? '  ✓' : ' ...'}',
        );
        if (result.finalResult) {
          final seconds =
              DateTime.now().difference(asked).inMilliseconds / 1000;
          _add('final result ${seconds.toStringAsFixed(1)} s after listening');
        }
      },
      listenOptions: SpeechListenOptions(
        localeId: switch (language) {
          ResidentLanguage.hebrew => 'he-IL',
          ResidentLanguage.arabic => 'ar-IL',
        },
        listenMode: ListenMode.dictation,
        pauseFor: const Duration(seconds: 3),
        listenFor: const Duration(seconds: 20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Speech check')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(_support, style: const TextStyle(fontSize: 18)),
        for (final language in ResidentLanguage.values)
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Text(
                      language.name.toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilledButton.icon(
                          onPressed: () async {
                            final started = DateTime.now();
                            await _voice.speak(
                              _sentences[language]!,
                              language: language,
                              volume: 1,
                            );
                            final time = DateTime.now().difference(started);
                            _add('spoke for ${time.inMilliseconds} ms');
                          },
                          icon: const Icon(Icons.volume_up_rounded),
                          label: const Text('1. Speak to me'),
                        ),
                        FilledButton.icon(
                          onPressed: () => _listen(language),
                          icon: const Icon(Icons.mic_rounded),
                          label: const Text('2. Listen to me'),
                        ),
                      ],
                    ),
                    Text(
                      'Say one of:  ${_toSay[language]}',
                      style: const TextStyle(fontSize: 18),
                    ),
                    Text(
                      'Heard:  ${_heard[language] ?? '-'}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 18),
        SelectableText(_log.take(14).join('\n')),
      ],
    ),
  );
}
