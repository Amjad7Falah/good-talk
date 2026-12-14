# Good Talk (שיחה טובה)

A voice companion for nursing-home residents, built with Flutter and Dart. A resident has a
large, simple screen and talks aloud with the companion in Hebrew or Arabic; staff have a board with calls for help and a list of residents.

Course project by Amjad Falah and Adam Fraira. Developing Smart Mobile Apps with AI,
Kinneret College, 2026-27.

> **Demo version.** Use made-up details only. Everything is saved on one device, so a call for
> help does **not** reach any other device yet. The companion uses prepared replies, not AI, and
> its safety check misses distress that is said in unexpected words.

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.47 or newer, and Google
Chrome or an Android device.

```bash
flutter pub get
flutter run -d chrome --web-port=5000
```

Keep the same port each time, because the browser saves data separately for each address. Use
Chrome: the Android version builds, but it is not confirmed to work yet.

Talking needs a microphone, internet, and a Hebrew or Arabic voice on the device. Without a
voice, the sentences still appear in large text. Speech recognition may send audio to Google.

Run the tests with `flutter test`.

## Try it

1. Choose **המכשיר של הדייר** (Resident's device), then **מרים לוי**.
2. Tap a topic, such as **מסע אל העבר** (Journey to the past), and allow the microphone. Answer
   aloud when the circle turns green. Try "אהבתי את הים" (I loved the sea), then "כואב לי בחזה"
   (my chest hurts), which calls a caregiver.
3. Go home and tap **קריאה למטפל** (Call a caregiver). The screen shows the real status.
4. Tap **הדגמה** (Demo), choose **צוות** (Staff), and answer the call with **בדרך** (On my way).
5. Choose **רכז** (Coordinator) for a separate board, where you can see whose consent is
   missing, add a resident, or edit a profile and consent.

## Features in Sprint 01

| Feature | State |
| --- | --- |
| Resident profile and consent | Working |
| Resident home screen | Working |
| Call a caregiver | Working |
| Staff board | Working |
| Conversation screen | Working in Chrome, with prepared replies |
| Safety check | Working, with word lists |

Each feature has its own PRD in [docs/prd/](docs/prd/README.md).

More: [CHANGELOG.md](CHANGELOG.md), [HANDOFF.md](HANDOFF.md) and [CLAUDE.md](CLAUDE.md).
