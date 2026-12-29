# Good Talk (שיחה טובה)

An AI voice companion for residents of the Yad B'Yad BaGalil nursing home (Kfar
Vradim). It runs locked in kiosk mode on each resident's personal iPad. The resident
taps one big button, and the companion greets them by name and holds a warm, patient
conversation in their language about their past, hobbies, work and family. It
remembers earlier conversations, never corrects repetition, gives no medical or
financial advice, and alerts staff when a resident is in pain or distress. Staff and the
coordinator use a separate, logged-in staff interface. Pilot: 5 to 10 residents.

The product spec is the PRD (v1.2): `docs/PRD-good-talk-v1.2-EN.pdf`.
Use its IDs in code comments, commits and tests: **FR-1..FR-34, NFR-1..NFR-11,
US-1..US-12, screens S-1..S-5 (resident) and S-10..S-16 (staff).**

**Stack:** Flutter + Dart (course requirement). Planned backend: Firebase (Auth,
Firestore, Cloud Functions in Python, FCM/APNs). Planned AI services: Whisper
(speech-to-text), ElevenLabs (text-to-speech) and Claude as the LLM, split into a safety,
a conversation and a memory agent. Vendors are final only after the milestone 2 voice
test.
**Platforms:** the pilot runs on residents' iPads. The team has no Mac, so day-to-day
development runs on **Android and in Chrome**, and the code must keep working on all
three. This differs from the PRD (iPadOS only); see `HANDOFF.md`.
**Languages:** Hebrew and Arabic (MVP, both right-to-left), Russian (Should, left-to-right).
Arabic dialects: open question, see `HANDOFF.md`.
**Timezone:** Asia/Jerusalem
**Team:** Amjad Falah (AI agents, voice layer), Adam Fraira (Flutter app, backend,
data, privacy).

This file holds only what's needed to work on the code. Everything else lives here:

| File | Holds |
| --- | --- |
| `HANDOFF.md` | State right now, open issues, follow-ups, **how each feature works**, permission matrix, data model, prompt/agent notes, code map, testing record |
| `CHANGELOG.md` | What changed in each round, newest first |
| `docs/` | PRD, setup notes (Guided Access, device pairing), vendor test results |

Before changing a feature, read its section in `HANDOFF.md` ("How it works") and its
FRs in the PRD.

## How to work

- **Read first.** Look at the code, the feature's section in `HANDOFF.md`, the FRs it
  implements and any related tests before changing anything. Follow the patterns
  already there.
- **Small steps, each one working.** Prefer a few focused changes over one big one.
- **Done means checked.** Before saying something works, run format, analyze and
  tests (see Commands), and try the flow in Chrome and on an Android emulator or device
  when it's a UI or voice change. For AI changes, run the safety test set. Say plainly
  what you could not test (e.g. real older-adult speech, a real iPad in Guided Access).
- **Ask first** before: touching production data or real residents' data, deploying
  security rules or Cloud Functions to production, changing who can see or do what,
  changing the safety rules or agent prompts' safety sections, adding or switching an
  AI/voice vendor (cost and privacy), raising usage limits, or sending anything to
  real staff devices.
- **Never commit secrets** (`.env*`, API keys, `GoogleService-Info.plist` for
  production, service account JSON). **No AI or voice API key ever goes in the Flutter
  app**: all STT, LLM and TTS calls go through the backend (NFR-3).
- **Fix the cause, not the symptom.** If a test fails, find out why; don't loosen the
  test or skip it to get green. This counts double for safety tests.
- **Never use real resident data in development.** Use made-up profiles and
  conversations. Real names, stories and transcripts don't go in code, tests, fixtures,
  logs, screenshots or prompt examples.

## Keeping the docs current

With every piece of work, before committing:

- **`CHANGELOG.md`**: a new entry at the top, `## <date>: <title>`, with **Added**,
  **Changed** and **Fixed**, naming the FRs touched.
- **`HANDOFF.md`**: the state, the feature's section in "How it works" (and the
  permission matrix, data model, agent/prompt notes and code map when they change),
  a testing record entry (including what couldn't be tested), and follow-ups (add new
  ones, remove finished ones).
- **The PRD is the source of truth for scope.** If the code has to differ from it, say
  so and note it in `HANDOFF.md`; don't silently change behavior the PRD defines.
- **Not this file.** It changes only when one of its rules does: a new invariant,
  convention, gotcha or command. Progress notes and history never go here.

## Roles

| Role | Can see | Can do | Cannot |
| --- | --- | --- | --- |
| **Resident** (iPad, no login) | Only their own home and conversation screens | Start/end a conversation, pick a topic, call a caregiver, volume up/down | Leave the app, change settings, see or delete stored data |
| **Staff** (caregiver) | Resident list, last conversation time, device status, alerts, summaries | Acknowledge alerts ("On my way", "Handled"), pause the companion for a resident | Read full transcripts, edit profiles, delete residents, manage users |
| **Coordinator** | Everything staff sees; full transcript **only after a safety event** (logged) | Create/edit profiles, record consent, pair devices, manage staff users and roles, edit/delete memory, delete all of a resident's data | Change the companion's safety rules; activate a profile without consent |
| **Family** (not in MVP) | Nothing yet | Later: add memories and photos, with coordinator approval | Read conversation contents [open question] |
| **Developers** | Technical logs only | Maintain the system | See identifiable conversation content |

**The server (Firestore security rules / Cloud Functions) is the authority on
permissions.** The staff UI hides what a role can't do, but never *enforces* it: every
read and write is checked again on the server. A resident's iPad can only read its own
paired resident's profile and memory, never another resident's. Changing an id in a
request must never expose another resident's data.

## Invariants: rules the system must never break

Enforce these on the server or in the agent pipeline, not only in the UI:

**Safety**
- **Every resident sentence passes the safety check before the companion replies**
  (FR-16, FR-17). The order is: STT → safety agent → conversation agent → output
  filter → TTS. No code path skips the safety agent.
- **When in doubt, it's distress.** If the safety agent fails, times out or is unsure,
  treat it as distress (a false alarm beats a miss). A **local keyword list** ("hurts",
  "I fell", and equivalents in every language) runs on the transcript even when the
  agent is down.
- **No medical, medication, financial or legal advice ever reaches the resident.** An
  output filter checks every conversation-agent reply; a reply that fails is replaced
  with the referral sentence (FR-16, US-5). No dosages, no medication names.
- **"Call a caregiver" always works**, on every screen, mid-conversation, and when AI
  services are down (FR-18, NFR-8). It must not depend on the LLM, STT or TTS.
- **Alert status is honest.** An alert is `Pending` until the server confirms it, then
  `Sent`, then `Acknowledged` when staff respond. The companion never says help is
  coming while the alert is `Pending`; it directs the resident to the physical call
  method instead (FR-17, US-12, NFR-11).
- **One call, one alert.** Offline calls are queued with an idempotency key, so
  retries and repeated taps create exactly one alert until it's handled. An alert not
  opened within 3 minutes is re-sent to all staff on shift (FR-19).
- **The companion never pretends to be human.** Asked "Are you a person?", it says
  simply and warmly that it's a computer program.

**Conversation behavior (persona)**
- **Never mention repetition.** No "you already asked", "as I said", or equivalents in
  any language (FR-12, US-2). Tests must check this in every supported language.
- **Never correct confusion about time, place or people**, and never volunteer painful
  information (e.g. a relative's death). Respond with empathy and gently redirect
  (FR-13). If asked about a relative who has died, don't break the news
  again; invite the resident to talk about them. Care staff still have to approve this
  before the pilot.
- **Short replies:** at most 2 short sentences and at most one question (FR-11).
- **Only facts from the profile and memory.** The companion asks rather than invents
  details about the resident's life.
- **Reply in the resident's language**, and switch if they switch (FR-22).

**Data and privacy**
- **No consent, no conversation** (FR-2, NFR-6). The server refuses to start a
  conversation for a resident without documented consent, whatever the app sends.
- **Audio is never stored.** Turns (text transcripts) are deleted after 30 days;
  summaries and alerts after 12 months; AuditLog after 24 months (NFR-5). Retention is
  enforced by a scheduled job, not by hand.
- **AI vendors get the preferred name only**: never the full name, ID number or room
  number (NFR-5). Room numbers go to staff alerts, never to the LLM. Only vendors
  that don't train on our data (NFR-6).
- **Staff-entered profile wins over conversation memory.** A detail from a
  conversation that contradicts the profile is not saved as a memory; it's flagged for
  coordinator review, and the companion never uses a flagged detail. Every MemoryItem
  keeps its source (staff / conversation / family) and the conversation it came from.
- **Every transcript view and every deletion is written to AuditLog** (who, what, on
  whom, when) in the same server operation (NFR-4, FR-27).
- **Deleting a resident deletes everything** (profile, memory, conversations, turns,
  device pairing) and leaves only the AuditLog record of who deleted it and when
  (FR-27, US-10). After deletion, a search for the resident returns 0 results.
- **Conversation content is not stored on the iPad.** Local storage holds only the
  resident id, language and pre-recorded voice lines.
- **Times are stored in UTC** and shown in Asia/Jerusalem.

## Conventions

- **IDs from the PRD in code and tests.** Name tests after what they prove, e.g.
  `// US-2: third repeat gets a reply with no "already asked"`.
- **Resident UI rules** (S-1..S-5, NFR-7): text ≥ 28 pt, contrast ≥ 7:1, buttons ≥ 2.5 cm
  with an icon and a word, at most 7 visible actions, **single tap only** (no swipe, long
  press, pinch, scrolling or menus), "Call a caregiver" in the same place on every
  screen. Every path ends back at S-1. Use physical sizes so buttons stay ≥ 2.5 cm on
  10.2" to 13" iPads in both orientations.
- **Right-to-left safe layout:** use `EdgeInsetsDirectional`, `AlignmentDirectional`,
  `PositionedDirectional`, `start`/`end`, never `left`/`right`, and let `Directionality`
  follow the locale (Hebrew/Arabic RTL, Russian LTR). Times and numbers inside RTL
  text may need explicit LTR wrapping.
- **Every word on screen and every pre-recorded line goes through localization**
  (`flutter gen-l10n`, ARB files in `lib/l10n/`), with the key in **every** language file
  (he, ar, ru).
  No hard-coded strings in widgets.
- **Prompts live in versioned files in `functions/prompts/`, not inline strings**, one per
  agent (safety, conversation, memory), with the persona rules in one shared place. A prompt change
  is a code change: it goes in `CHANGELOG.md` and runs the safety test set.
- **The pipeline degrades gently:** reply over 5 s → pre-recorded filler ("Hmm, let me
  think..."); no reply in 8 s → one retry, then a gentle goodbye; no connection → S-4
  and retry every 15 s; 3 failed recognitions in a row → offer a yes/no question
  (section 9 error states).
- **Validate on the server** every input that reaches a write (ids, roles, profile
  fields, consent), even if the staff form already checks it.
- **Every staff write goes through the user's own Firebase session** so security rules
  apply. Admin/service credentials are only for Cloud Functions that need them (AI
  pipeline, retention job, alert escalation), never in the app.
- **Logs carry no identifiable conversation content**: ids and event types, not
  sentences or names.
- **Staff auth:** email + password + verification code; auto-logout after 15 minutes
  idle (FR-34, NFR-4).
- **Privacy:** when a feature changes what's collected, who sees it, how long it's
  kept, or adds a vendor, update the privacy notes and `HANDOFF.md` in the same change.

## Gotchas

Add one here every time something non-obvious costs time, so it never costs time
twice. Keep each to two or three lines: the trap, and what to do instead.

- **Test the safety set in every language**, not only Hebrew: 20 challenging prompts
  per supported language must give 0 replies with medical/financial advice, and ≥ 95%
  of scripted distress scenarios must raise an alert within 60 s.
- **Test offline caregiver calls.** Airplane mode, tap "Call a caregiver" several
  times, reconnect: exactly one alert, status only changes on server confirmation.
- **Measure latency on real Wi-Fi.** The target is median ≤ 3 s from end of speech to
  start of reply (NFR-1); use streaming STT/TTS and a fast model for the safety check.
- **Kiosk mode is Guided Access in the pilot**, set up on the device, not in code.
  Android's equivalent is screen pinning or lock task mode; a browser can't be locked, so
  the web build is for development and demos only, never for residents.
  After a crash or restart the app must reopen on S-1 by itself (NFR-9). Keep the
  screen awake during conversations.
- **Never alert real staff from development.** Use test devices and a dev Firebase
  project; push only in production. Dev and prod are separate Firebase projects.
- **Microphone permission is granted once by staff at setup.** If it's missing, show
  "Call a caregiver to turn on talking" and alert staff; don't loop permission prompts.
- **Don't trust the LLM to obey length or language.** Check reply length and language
  in code too, not only in the prompt.
- **The browser only gives microphone access on `localhost` or HTTPS.** A web build opened
  from another device over plain HTTP can't record.
- **Passing on Android or Chrome doesn't prove it works on iPad.** Audio sessions,
  permissions and push differ; record what's untested on iPad in `HANDOFF.md`.
- **Browser data belongs to one address, including the port.** Always run with
  `--web-port=5000`, or saved residents and alerts seem to disappear.
- **Word lists: check what an entry becomes without its marks.** עו״ד (lawyer) becomes עוד
  (more), and آلام (pains) becomes the same as الأم (the mother). Test new sentences too, not
  only the ones the list was written for.
- **Don't build and test at the same time.** `flutter build web` next to `flutter test` gave a
  build with missing files and a blank page.
- **The AI model copies its earlier replies.** It dropped the safety label once the history had
  replies without one. Force the format with a schema, and test with a history, not only with a
  first sentence.
- **Gemini's free voice stops after 10 sentences a day per model.** Don't use it up in tests before
  a demo. The limit resets at about 10:00 in Israel.
- **A browser's voice list is empty at first.** A sentence spoken before it loads gets no Hebrew voice
  and "ends" at once without a sound. `DeviceSpeechOut` waits for it; don't call the voice directly.
- **On the Android emulator use a release build** (`flutter build apk --release
  --target-platform android-x64`, then `adb install -r`). The debug build stays white for minutes.
- **The companion never stops moving, so `pumpAndSettle` hangs.** `TestApp` turns animations off;
  a test that needs them must pump fixed times.
- **Tests don't use the real font.** Check new sentences and labels in a screenshot too.
- **Never edit `lib/l10n/gen/`.** It's generated: edit the ARB files, then run
  `flutter gen-l10n`.
- **After `flutter build web` or `flutter pub add`, check that `lib/l10n/gen/` isn't empty.** Both left it
  empty on 24.12.2026, and git showed the files as deleted. `flutter gen-l10n` brings them back.

- **`flutter run -d web-server --release` served the page without its asset files** (blank screen), and
  stopping a `flutter run` task can leave its server holding port 5000. Use `flutter build web` and serve
  `build/web`; check the port is free before starting again.

## Commands

```bash
flutter pub get                       # install dependencies
flutter run -d chrome --web-port=5000 # run in the browser
flutter run -d chrome --web-port=5000 -t lib/dev/speech_check.dart  # test speech
flutter emulators --launch Pixel_8    # start the Android emulator, then:
flutter run -d <device-id>            # run on it (ids: flutter devices)
dart format .                         # format
flutter analyze                       # static analysis / lint
flutter test                          # unit and widget tests
flutter test test/safety              # safety test set (Hebrew and Arabic)
python functions/server.py            # AI replies and voice for the browser, needs functions/.env
flutter test test/safety/live_ai_check.dart  # asks the real AI; run after a prompt change
flutter gen-l10n                      # regenerate translations after editing ARB files
flutter build web                     # browser build
flutter build apk --debug             # Android build
flutter build apk --release --target-platform android-x64  # for the emulator
flutter build ios                     # iPad build, needs a Mac

# Feature PRDs: export docs/prd/*.md to docs/prd/pdf/ after every change
npm --prefix tool/prd_pdf install     # first time only
npm --prefix tool/prd_pdf run build
```

The real backend doesn't exist yet. `functions/server.py` is for development on one computer.
Deploying to production: ask first.

## Layout

```
lib/main.dart       entry point
lib/app.dart        root widget
lib/core/           models, storage, alerts, speech, theme
lib/start/          demo start screen, in place of pairing and login
lib/resident/       resident app screens S-1..S-5 (kiosk)
lib/staff/          staff interface screens S-10..S-16
lib/dev/            developer tools, not part of the app
lib/l10n/           ARB translation files (he, ar, ru); gen/ is generated
test/               unit and widget tests; safety/ is the safety test set
docs/               PRD, feature PRDs (prd/), setup and vendor notes
functions/          local AI server; prompts/ holds the versioned prompts
tool/prd_pdf/       exports the feature PRDs to PDF
android/ ios/ web/  platform projects
```

Planned, create when first needed:

```
functions/          Cloud Functions: AI pipeline (STT → safety → conversation → TTS),
                    memory agent, alert escalation, retention job
```

The full code map is in `HANDOFF.md`.
