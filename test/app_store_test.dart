import 'package:flutter_test/flutter_test.dart';
import 'package:good_talk/core/app_store.dart';
import 'package:good_talk/core/israel_time.dart';
import 'package:good_talk/core/models.dart';

import 'helpers.dart';

void main() {
  late MemoryStorage storage;
  late DateTime now;
  late AppStore store;

  setUp(() async {
    storage = MemoryStorage();
    now = morning;
    store = AppStore(storage, clock: () => now);
    await store.load();
  });

  Resident edited(String id, Map<String, dynamic> changes) =>
      Resident.fromJson({...store.residentById(id)!.toJson(), ...changes});

  test('PROF-10: starts with three valid sample residents', () {
    expect(store.residents, hasLength(3));
    for (final resident in store.residents) {
      expect(resident.isValid(today: morning), isTrue, reason: resident.id);
    }
  });

  test('CONV-US-6: without consent, a conversation is refused', () async {
    await expectLater(
      store.startConversation(yosef, Topic.free),
      throwsA(isA<ConsentRequiredException>()),
    );
    expect(store.conversations, isEmpty);
  });

  test(
    'PROF-US-4: after consent is withdrawn, conversations are refused',
    () async {
      await store.startConversation(miriam, Topic.past);
      await store.withdrawConsent(miriam);
      expect(store.residentById(miriam)!.consent!.withdrawnAt, morning);
      await expectLater(
        store.startConversation(miriam, Topic.past),
        throwsA(isA<ConsentRequiredException>()),
      );
      expect(store.conversations, hasLength(1));
    },
  );

  test(
    'CONV-15: the conversation is saved at the start and at the end',
    () async {
      final conversation = await store.startConversation(miriam, Topic.past);
      expect(store.lastConversationAt(miriam), morning);
      now = now.add(const Duration(minutes: 5));
      await store.endConversation(conversation.id, EndReason.goodbye);
      // A second ending must not replace the first.
      await store.endConversation(conversation.id, EndReason.error);
      final saved = store.conversations.single;
      expect(saved.endedAt, now);
      expect(saved.endReason, EndReason.goodbye);
    },
  );

  test('PROF-US-6: everything is unchanged after a restart', () async {
    await store.saveResident(edited(miriam, {'preferredName': 'מירי'}));
    await store.startConversation(miriam, Topic.interests);
    await store.changeVolume(-2);
    final restarted = AppStore(storage);
    await restarted.load();
    expect(
      [for (final resident in restarted.residents) resident.toJson()],
      [for (final resident in store.residents) resident.toJson()],
    );
    expect(restarted.conversations.single.topic, Topic.interests);
    expect(restarted.volumeStep, 2);
  });

  test('PROF-2: a profile that breaks the rules is not saved', () async {
    final invalid = <Map<String, dynamic>>[
      {'firstName': ' '},
      {'room': ''},
      {'lastName': 'א' * 41},
      {'birthYear': 1899},
      {'birthYear': 2027},
      {'hobbies': List.filled(11, 'שחמט')},
      {
        'consent': Consent(
          signedBy: 'מרים',
          relationship: 'הדיירת עצמה',
          signedOn: DateTime(2026, 12, 15),
          recordedBy: 'דנה',
        ).toJson(),
      },
    ];
    for (final changes in invalid) {
      await expectLater(
        store.saveResident(edited(miriam, changes)),
        throwsA(isA<InvalidProfileException>()),
        reason: '$changes',
      );
    }
    expect(store.residentById(miriam)!.firstName, 'מרים');
  });

  test('a failed save changes nothing', () async {
    storage.failing = true;
    await expectLater(
      store.saveResident(edited(miriam, {'room': '99'})),
      throwsException,
    );
    expect(store.residentById(miriam)!.room, '12');
  });

  test('PROF-4: the first name is used when there is no preferred name', () {
    expect(edited(miriam, {'preferredName': ''}).nameToUse, 'מרים');
    expect(edited(miriam, {'preferredName': 'מירי'}).nameToUse, 'מירי');
  });

  test(
    'HOME-6, HOME-7: volume has 5 steps, starts at 4 and is never silent',
    () async {
      expect(store.volumeStep, 4);
      await store.changeVolume(1);
      await store.changeVolume(1);
      expect(store.volumeStep, 5);
      for (var i = 0; i < 9; i++) {
        await store.changeVolume(-1);
      }
      expect(store.volumeStep, 1);
      expect(store.volume, greaterThan(0));
    },
  );

  test('HOME-1: the part of the day follows Israel time', () {
    // Winter is UTC+2 and summer is UTC+3.
    expect(IsraelTime.dayPart(DateTime.utc(2026, 12, 14, 3)), DayPart.morning);
    expect(IsraelTime.dayPart(DateTime.utc(2026, 12, 14, 2)), DayPart.night);
    expect(IsraelTime.dayPart(DateTime.utc(2026, 7, 1, 2)), DayPart.morning);
    expect(
      IsraelTime.dayPart(DateTime.utc(2026, 12, 14, 10)),
      DayPart.afternoon,
    );
    expect(IsraelTime.dayPart(DateTime.utc(2026, 12, 14, 15)), DayPart.evening);
    expect(IsraelTime.dayPart(DateTime.utc(2026, 12, 14, 19)), DayPart.night);
  });
}
