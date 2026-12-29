# Handoff

Last updated: 2026-12-24

## State right now

**Sprint 01 was due on 15.12.2026.** Six features, each with its own PRD in
[docs/prd/](docs/prd/README.md).

| # | Feature | State |
| --- | --- | --- |
| 1 | Conversation screen | Built, with AI replies and voice in Chrome, and prepared ones as a backup |
| 2 | Safety check | Built, with word lists and an AI model as a second layer. **Without the model it misses most distress said in unexpected words** (see below) |
| 3 | Call a caregiver | Built |
| 4 | Resident profile and consent | Built |
| 5 | Resident home screen | Built |
| 6 | Staff board | Built |

**Course stage (PRD section 15):** stage 1, the PRD, is written. Next is stage 2, the voice
proof of concept: a speak-reply-speak loop, with STT and TTS services compared in Hebrew
and Arabic.

**Git:** `main` is on GitHub, public: https://github.com/Amjad7Falah/good-talk. The main PRD
there has no ID numbers (see Decisions).

**Merged (PR #6, GTAI-11):** staff sign-in and roles, demo only. Feature PRD 7:
[docs/prd/07-staff-sign-in.md](docs/prd/07-staff-sign-in.md). See "Staff login" under How it works.

**Merged (PR #7):** staff management (FR-26), demo only. Feature PRD 8:
[docs/prd/08-staff-management.md](docs/prd/08-staff-management.md).

**Merged (PR #8):** deleting a resident's data (FR-27). Feature PRD 9:
[docs/prd/09-delete-resident.md](docs/prd/09-delete-resident.md). See "Deleting a resident" under How it
works.

**Next step:** plan the next sprint. Suggested, not yet approved: the Firebase server, staff login, and
the volume buttons back on the resident screens (FR-32 is a Must). The PRD stays unchanged in this course.

## Working on another computer

1. Install Flutter 3.47 or newer, Git and Chrome; Python 3.10 or newer for the AI server; Android
   Studio for the emulator.
2. `git clone https://github.com/Amjad7Falah/good-talk.git`, then `flutter pub get`.
3. AI replies: copy `functions/.env.example` to `functions/.env` and put your own free Gemini key in
   it (each key has its own daily voice limit). Never commit it.
4. Check: `flutter analyze` and `flutter test` should both be clean.
5. To push, the GitHub account needs collaborator access to the repository.

## Differences from the PRD

| PRD says | We do | Why, and what it means |
| --- | --- | --- |
| iPadOS only in the MVP (section 12); Android out of scope (section 7) | Develop and test on Android and in Chrome too | The team has no Mac, and iPad builds need one. iPads are still what the pilot runs on. |
| STT, replies and TTS go through a server with AI services (section 11) | Sprint 01 uses speech recognition built into Chrome. Replies and voice come from Google Gemini through a server on the same computer, or from the device | No real server yet. Recognition may send audio to Google, so made-up residents only |
| Claude writes the replies and ElevenLabs speaks (section 11) | Google Gemini does both | One free account for both. Vendors are still not final |
| AI vendors must not train on our data (NFR-6) | Gemini's free plan may use what it receives | **Not allowed for real residents.** Needs a paid plan or another vendor before the pilot |
| A separate safety agent runs before the conversation agent (section 11) | The word lists run first. Then one model judges the sentence and writes the reply in one answer | Faster, and half the requests. The app acts on the judgment before anything is said |
| A failed safety agent means distress (section 11) | Only for the word lists. If the AI model fails, their result stands | Otherwise every sentence would raise an alert when the internet is slow |
| Staff sign in with email, password and a verification code, and the server enforces roles (FR-34, section 4, NFR-4) | Email and password only, checked on the device against two fictional demo accounts; the session is kept in memory | No server yet (GTAI-11). **Demo only, not security**: the accounts and password are public in the README and the code. Firebase Authentication and server checks are needed before any real staff member signs in |
| Feature PRDs 04, 05 and 06 and `docs/prd/README.md`: the start screen offers Resident's device, Staff and Coordinator, with no login (HOME-11, section 6 of PRDs 04 and 06) | The start screen offers Resident's device and Staff sign-in; the account's role decides the board. Staff boards show "Sign out" in place of "Demo" (HOME-12 still holds on the resident screens) | GTAI-11. The Sprint 01 feature PRDs were submitted and stay unchanged |
| Data, permissions and consent are enforced on a server (section 4, FR-2) | Sprint 01 keeps data on the device, with roles chosen on a start screen and consent checked in the app code | No server yet. Not secure, so made-up residents only |
| No conversation content on the device (section 12) | Sprint 01 saves one thing: the sentence that caused a distress alert | The staff board needs it, and there is no server |
| "Sent" means the server confirmed the alert (US-12) | In Sprint 01 it means the alert is on the staff board of the same device | Nothing reaches another device yet |
| Profile fields (FR-1) | Added "form of address" (feminine or masculine) | Hebrew and Arabic sentences differ by gender |
| Volume − and Volume + on every resident screen (FR-32) | No volume buttons. The device's own buttons are used | Decided on 15.12.2026, for a simpler screen. In Guided Access, "Volume Buttons" must stay **on**, and staff check the volume at setup: nothing in the app stops it from being set to zero |
| The companion's greeting comes after a tap (FR-8) | It comes when the home screen opens, and the resident can answer aloud | Decided on 15.12.2026. It listens for 20 seconds at most, then stays quiet until touched |
| Listening ear opens with a personal detail (FR-8) | It asks how the resident feels, with no detail | It suits the topic better |

What this means in practice:
- **Kiosk mode (FR-4)** works differently on each platform: Guided Access on iPad, screen
  pinning or lock task mode on Android. A browser can't be locked, so the web build is
  for development and demos only.
- **Microphone:** browsers allow it only on `localhost` or HTTPS.
- **Push alerts (FR-17 to FR-19)** need separate setup and testing on each platform.
- **Nothing is proven on iPad** until it has run on one. A Mac or a cloud Mac build
  service is needed before the pilot, as is an Apple Developer account.

## Decisions

| Date | Decision | Reason |
| --- | --- | --- |
| 2026-12-12 | Develop on Android and web alongside iPad | No Mac available |
| 2026-12-12 | A remembered detail that contradicts the profile is stored as flagged and never used in conversation. The screen to review it (S-13, FR-15) must exist before the pilot. | The PRD leaves S-13 to the final project, but its pilot gate (section 14) requires staff to be able to correct memories |
| 2026-12-12 | Cloud Functions in Python | Team's choice |
| 2026-12-12 | Sprint 01 features: conversation, safety check and call a caregiver (Amjad); profile and consent, home screen and staff board (Adam) | Together they tell one complete story |
| 2026-12-13 | The gentle ending after silence (CONV-13) is a Should, and the safety check compares whole words with simple prefixes (SAFE-10) | Less work before the deadline |
| 2026-12-12 | Residents only speak; there is no typing, not even as a backup | Amjad's choice |
| 2026-12-13 | Amjad and Adam work on the same computer, and all six features are built there. Commits use the name set in git on this computer (Amjad's). To commit Adam's own work, Adam sets their name in git first. | Amjad's choice: no need to say who is working each time |
| 2026-12-15 | `CLAUDE.md`, `HANDOFF.md`, `CHANGELOG.md` and the main PRD are now in the public repository, so Adam's Claude can work from them on his own computer. The PRD in the repository has the two ID numbers removed (taken out of the file, not covered). The original with the numbers stays only on this computer as `docs/PRD-good-talk-v1.2-EN.with-ids.pdf`, ignored through `.git/info/exclude`. Nothing private goes in these files: no ID numbers, keys, emails or paths with the Windows user name. | Amjad's request |
| 2026-12-14 | The coordinator keeps a separate role and gets their own board, for profiles and consent | Amjad's choice: the two boards looked the same |
| 2026-12-29 | Deleting a resident (FR-27) also deletes their alerts, and "Reset demo data" clears the deletion record | Alerts can quote what the resident said; the reset starts the demo from nothing |
| 2026-12-24 | Staff sign in with one demo account per role, and the account's role decides the board (GTAI-11). The session isn't saved, so a reload signs out. No verification code: on the device it would add no security | Course task GTAI-11; the real login comes with Firebase |
| 2026-12-12 | App ID prefix `com.goodtalk` | Neutral placeholder. Hard to change after a store release. |

| 2026-12-14 | Google Gemini for replies and voice in Sprint 01 | Amjad's choice: the device's voice sounded artificial and prepared replies didn't fit |

## Open questions

**For the team**
- Coordinators may view a full transcript after a safety event, but no requirement or
  screen covers it. Suggested: open it from the alert on S-14 and log every view.
- Is the split of work between Amjad and Adam final?
- What are the next course deadlines?

**For the nursing home**
- Who is the contact person, and which devices do staff use?
- What physical call system exists (e.g. a bedside button)? The offline message in FR-17
  and US-12 depends on it.
- Which Arabic dialects do residents speak, and how many speak Russian?
- How should the companion respond when asked about a relative who has died? Until staff
  decide, it follows the PRD: it doesn't break the news again, and invites the resident to
  talk about them.
- May family members see summaries or mood?
- What is the monthly budget for AI and voice services?
- Do the name, and the companion's own name and voice, suit the residents?

**For the lecturer**
- Is ethics committee approval needed before the pilot?
- What do we need to meet Israel's Protection of Privacy Law (NFR-6)?

## Follow-ups

- [ ] Talk with the app on a real Android phone. On the emulator nobody has spoken to it yet.
- [ ] Hold real conversations in Hebrew and Arabic with the AI. Replies are slower than the
      3-second target (see Testing record).
- [ ] Before any real resident: test the safety check on sentences its authors didn't write, and
      move it to a server with a vendor that doesn't train on our data.
- [ ] Gemini's free plan allows about 30 spoken sentences a day. A paid plan removes that limit.
- [ ] Staff login: replace the demo accounts and the saved staff users with Firebase Authentication, add
      the verification code (FR-34), check roles in the security rules, and send invitation emails
      instead of first passwords. Write staff changes to the AuditLog.
- [ ] Deleting a resident: on the server, delete the data and write the AuditLog in one operation, unpair
      the iPad, delete memory items and summaries once they exist, and keep the AuditLog 24 months.
- [ ] Staff login: limit repeated wrong passwords, and count typing as activity for the 15-minute limit.
      Today an idle sign-out replaces a half-filled profile form with the sign-in screen, and what was
      typed is lost without the PROF-11 question. On an iPad, typing on the screen keyboard doesn't
      reset the timer.
- [ ] Decide whether "Reset demo data" on the start screen should need a coordinator.
- [ ] `flutter_tts` warns that a future Flutter version will need an update for Android.
- [ ] Have fluent speakers review all Arabic and Russian texts in `lib/l10n/`, and the Arabic
      word lists in `lib/core/safety/` and `lib/core/conversation/`.
- [ ] Choose STT and TTS after the voice test (stage 2).
- [ ] Create separate dev and prod Firebase projects.
- [ ] Before starting the backend, check which Python versions Cloud Functions supports. This
      computer has 3.14; a different version may need installing.
- [ ] Have fluent speakers check the Arabic (`حديث طيّب`) and Russian (`Добрая беседа`)
      app names. They are our own translations.
- [ ] Replace the default Flutter app icon.
- [ ] Set up release signing for Android. Release builds use the debug key for now.
- [ ] Add the Hebrew PRD to `docs/` if it's needed.

## How it works

### Languages and text direction (FR-22, NFR-7)

- Text lives in `lib/l10n/app_he.arb`, `app_ar.arb` and `app_ru.arb`. Hebrew is the
  template. `flutter gen-l10n` writes the Dart code to `lib/l10n/gen/`, as set in
  `l10n.yaml`.
- The start and staff screens are in Hebrew. `ResidentLanguageScope` switches a resident's
  screens to the language in their profile, including the text direction.
- Sentences that differ by gender use `select` in the ARB files with the resident's
  `addressForm`.

### Data and storage (feature 4)

- `AppStore` holds residents and conversations; `AlertService` holds alerts. Both
  save JSON on the device through `KeyValueStorage`, so a server can replace it later.
- `AppStore.saveResident` checks the profile rules again, whatever the form did. If saving
  fails, nothing changes and the form stays open.
- `AppStore.startConversation` is the only way to start a conversation, and it refuses
  without valid consent.
- Times are saved in UTC. `IsraelTime` converts them for display.

### Deleting a resident (FR-27, feature 9)

- The coordinator's profile form has "Delete resident" below "Save". After a question that names
  the resident, `deleteResident` (`lib/core/resident_deletion.dart`) runs. Caregivers see no button.
- `deleteResident` checks the **saved** staff user's role through `StaffDirectory`, not the session.
  Then, in this order: `AppStore.recordDeletion` writes the AuditLog entry, `AlertService.removeForResident`
  deletes every alert of the resident, and `AppStore.removeResidentData` deletes the conversations and
  then the profile with its consent.
- The record comes first, so if it fails nothing is deleted. Every step can be run again and the record
  is written once, so a deletion that failed halfway is finished by trying again. The profile goes last,
  so until then the resident is still listed.
- `removeForResident` goes through the alerts' save queue, then reads the saved alerts back and throws
  if any of the resident's is still there, because a failed alert save is otherwise only retried quietly.
  It goes by the saved alerts as well as memory, so trying again saves again at once.
- The AuditLog is saved under `auditLog`: id, action, residentId, byUserId, byName, at (UTC). No name,
  room or story. "Deletion record" on the coordinator board lists it (`/deletion-record`, coordinator only).
- Nothing else holds resident data: the start screen saves no pairing, and the local AI server keeps
  only recent sentences for speech, in memory. Memory items and summaries don't exist yet; when they do,
  `deleteResident` must delete them too.

### Calling a caregiver (feature 3)

- `AlertService.callForHelp` adds a `Pending` alert at once and then saves it. It becomes
  `Sent` only after the saved text is read back and matches. On failure it retries every 15
  seconds with the same id.
- Staff don't see `Pending` alerts, because they were not saved.
- A distress call on an open alert changes its type and sentence. A later button tap doesn't
  change it back. Setup alerts are separate.
- S-3 waits up to 0.7 seconds for the first save, so that it doesn't announce a problem that
  lasts a few milliseconds.

### Resident screens (feature 5)

- `ResidentFrame` keeps "Call a caregiver" in the same place on S-1 and S-2.
- The robot stands in the middle above everything that can be pressed. The app always speaks at
  full volume, and the device's buttons change it.
- `residentButtonHeight` turns 2.5 cm into screen units for each platform. In a browser it is
  an estimate, so measure it with a ruler.

- `Companion` draws the robot. `CompanionPose` is how it stands at one moment, and moods blend
  into each other. It follows `SpeechOut.sounding`, which is true only while a voice is heard.
  At rest it redraws only to blink, because the home screen is on all day.
- With "less movement" set on the device, it stands still. Tests use the same setting.
- `Room` draws the window, the sill and the lower wall. The sill and wall are painted past its own
  space to the edges of the screen, so `Room` must be the first child of its row or column, inside
  a `RoomScaffold`. The view comes from `IsraelTime.dayPart`, like the greeting.
- On low screens the window on S-2 gets lower, so that the longest sentence still fits at 28 pt.
- `CallDrawing` shows the state of a call on S-3. `BalancedText` evens out the lines.
- `KeyButton` is the shape of every large button. `TopicDrawing` draws the topics.
- After changing the robot, redraw the icons: `flutter test tool/app_icon/make_icons_test.dart`.

- `WelcomeController` runs the exchange on S-1: greet, listen, then a topic, a short answer or a
  free chat. It starts once for each `ResidentHomeScreen`, and again when the robot is touched. Its
  `_turn` and `stop()` keep it from speaking or listening under another screen: call `stop()` before
  opening one.
- Words that choose a topic are `topics` in `words_he.dart` and `words_ar.dart`. `alone` entries
  count only as the whole sentence, because الماضي also means "last", as in last week. A `refusal`
  ("not about the past") chooses nothing.
- `takeOver` gives the conversation the companion's last words, so it skips the hello. A sentence
  that isn't just a topic goes along and is answered there, so the AI model checks it too.
- The welcome asks one question and not "How are you?" (FR-11). "Not so good" would also raise a
  distress alert each time.

### Staff login (GTAI-11, FR-34)

**Demo only, not security.** Accounts are checked on the device, and anyone can read them in the code.

- "Staff sign-in" on the start screen opens `/staff` (`StaffHomeScreen`). With nobody signed in, the
  sign-in screen (`LoginScreen`) shows; after sign-in the board for the account's role appears in its
  place.
- `AuthService` (`lib/core/staff_auth.dart`) holds the signed-in `StaffAccount` (id, email, role) in
  memory. It checks credentials through `StaffAccounts`; the demo has `DemoStaffAccounts`, and a
  Firebase version can take its place without changing the screens.
- Demo accounts (fictional, `.example` addresses): `caregiver@goodtalk.example` and
  `coordinator@goodtalk.example`, password `GoodTalk-Demo-2026`. They are the first two users of
  `StaffDirectory` and come back with "Reset demo data".
- **Staff management (S-15, FR-26):** `StaffDirectory` (`lib/core/staff_directory.dart`) saves staff
  users (name, email, role, salted SHA-256 password hash) under `staffUsers`, and is what sign-in
  checks. The coordinator adds users, changes roles and removes users on `StaffManagementScreen`
  (`/staff-users`). The directory itself refuses changes by anyone who isn't a saved coordinator
  (it goes by the saved role, not the session), changes to one's own account, and leaving no
  coordinator. A role change applies at the next sign-in; a removed user can't sign in.
- `StaffOnly` (`lib/staff/staff_access.dart`) wraps every staff screen: the staff board and handled
  alerts (both roles), the coordinator board and the new resident form (coordinator only), and a
  profile (both roles; only a coordinator gets the form). Nobody signed in shows the sign-in screen;
  the wrong role shows "no access".
- Named routes `/`, `/staff` and `/coordinator`, so an address typed in the browser is checked too. An
  unknown address shows the start screen.
- "Sign out" pops to the start screen, then clears the session. `IdleSignOut` signs out after 15
  minutes without a touch; typing alone doesn't count as a touch.
- The resident's device needs no sign-in (FR-3), and "Reset demo data" on the start screen is still
  open to anyone.

### Staff board and roles (feature 6)

- The role comes from the signed-in account (see Staff login). On the device only: not security.
- Caregivers see `StaffBoardScreen`: calls and who hasn't talked. The coordinator opens
  `CoordinatorBoardScreen`: counts, consent status and editing profiles. Both show the same
  alert cards first, because the coordinator can answer alerts too.

### Conversation (feature 1)

- `ConversationController` runs the loop: speak, listen, check, answer. `_respond` is the only
  way to a reply and `_say` the only way to speak, so nothing skips the safety check or the
  output filter.
- `PreparedReplies` picks the reply: special questions first ("Are you a person?"), then the
  subject found in the sentence, then a general reply for the topic. The sentences are in
  `lib/l10n/` (keys that start with `say`) and the words it reacts to in
  `lib/core/conversation/words_he.dart` and `words_ar.dart`.
- `_turn` changes whenever something interrupts. Work that was waiting compares it and stops.
- The conversation is saved as ended once, whichever way the screen closes.

### AI replies and voice (features 1 and 2)

- `functions/server.py` holds the key and talks to Gemini. It uses only Python's standard
  library, listens only on this computer, accepts only the app at `localhost:5000`, and logs no
  sentences. Start it before the app; without it everything falls back.
- After the word lists pass a sentence, `ConversationController._answer` asks `ReplySource`. The
  answer says what the sentence was: `help` calls a caregiver, `staff` gives the referral
  sentence, and only `chat` has a reply.
- `checkedReply` enforces length, language, and phrases the companion may never say. `_say` still
  applies the output filter.
- Distress and questions for staff are never added to the history that the model sees.
- The server asks the next model when one is slow or busy. The app waits 5 seconds at most, then
  uses a prepared reply.
- `AiSpeechOut` plays the sound while it is still arriving. At the daily limit the server moves to
  the next voice model, and then the app uses the voice of the device. Sentences about calling for
  help always use the voice of the device.
- **Privacy:** Gemini receives the conversation, the preferred name, the form of address, the
  topic, place of origin, occupation, hobbies, favorite topics and topics to avoid. Never the last
  name, room, birth year or family.

### Safety check (feature 2)

- `WordListSafetyCheck` looks for the entries in `words_he.dart` and `words_ar.dart`. `=` in
  front of an entry means no prefix, and `+` means both words anywhere in the sentence.
- Always call it through `checkSafely`, which turns any failure into distress.
- On distress the alert is created before the companion speaks, so a slow voice can't delay it.
- **What the word lists miss:** on new sentences that the lists were not written for, it found 11 of 36,
  and then 5 of 32 when most were indirect. Adding words only helps for the words added.

### Speech

- `DeviceSpeechIn` decides by itself that a sentence has ended, after 1.8 seconds of quiet,
  because browsers may send the final result late or never.
- `DeviceSpeechOut` uses the device's voices. In browsers, `flutter_tts` can wait forever
  after an error, so every sentence has a time limit.

## Permission matrix

Planned, from PRD section 4. Since GTAI-11 the app checks the staff columns on the device, from the
signed-in demo account; that is not security. The server must enforce all of it.

| Action | Resident's iPad | Staff (caregiver) | Coordinator |
| --- | --- | --- | --- |
| Hold a conversation, call a caregiver | Own only | No | No |
| See resident list, device status, alerts | No | Yes | Yes |
| Acknowledge and close alerts | No | Yes | Yes |
| Read summaries (final project) | No | Yes | Yes |
| Pause the companion (final project) | No | Yes | Yes |
| Create and edit profiles, record consent, pair devices | No | No | Yes |
| Read a full transcript | No | No | After a safety event, logged |
| Edit and delete memory (final project, before the pilot) | No | No | Yes |
| Delete a resident's data | No | No | Yes, logged |
| Manage staff users | No | No | Yes |

Developers see technical logs only, with no identifiable conversation content.

## Data model

Planned, from PRD section 11. This sprint residents, consent, family, conversations (without what was
said), alerts, staff users and the AuditLog are stored on the device; the rest is not stored yet.

| Entity | Main fields | Kept for |
| --- | --- | --- |
| Resident | Name, preferred name, language, birth year, room, occupation, hobbies, topics to avoid, speaking pace, status | Until deleted |
| Consent | Signer, relationship, date, document, recorded by | Until deleted |
| FamilyMember | Name, relationship, alive or not, notes | Until deleted |
| MemoryItem | Category, content, source, date, source conversation, flagged for review (our addition) | Until deleted |
| Conversation | Topic, language, start, end, summary, mood | Summary: 12 months |
| Turn | Speaker, text, time, safety flag | 30 days; audio is never stored |
| Alert | Type, quote, time, status, handled by | 12 months |
| Device | ID, pairing date, last seen, version | Until re-paired |
| StaffUser | Name, email, role | Until removed |
| AuditLog | Who, what, on whom, when | 24 months. Since feature 9 resident deletions are saved on the device under `auditLog`; "Reset demo data" clears them |

## Agents and prompts

Planned, from PRD section 11. Today one model does the safety and conversation parts, with the
prompts in `functions/prompts/`: `persona.md` (how it talks), `conversation.md` (limits and this
resident) and `safety.md` (help, staff or chat). There is no memory agent yet.

| Agent | Receives | Returns | If it fails |
| --- | --- | --- | --- |
| Safety | Last sentence and the 3 turns before it | OK, forbidden topic or distress, with a quote | Treat as distress; a local keyword list still runs |
| Conversation | Sentence, profile, up to 10 memories, conversation so far, persona rules | Up to 2 sentences in the resident's language | Pre-recorded line and S-4; an output filter replaces medical advice |
| Memory | Finished transcript and profile | Summary, mood and new memories | Retry later; contradictions are flagged |

## Code map

| Path | What it does |
| --- | --- |
| `lib/main.dart` | Starts the app |
| `lib/app.dart` | Root widget |
| `lib/core/` | Data models, storage, alerts, Israel time, speaking and listening, colors and sizes |
| `lib/core/conversation/` | The conversation loop, prepared replies and the words they react to |
| `lib/core/conversation/welcome_controller.dart` | The spoken welcome and choosing a topic by voice on S-1 |
| `lib/core/conversation/reply_source.dart`, `reply_check.dart` | AI replies, and the checks on them |
| `lib/core/ai_server.dart`, `ai_speech.dart`, `sound_player*.dart` | The connection to the local AI server, and the AI voice (browser only) |
| `functions/` | The local AI server and its prompts |
| `lib/core/safety/` | Safety check, output filter and word lists |
| `lib/core/key_button.dart` | The radio-key button |
| `lib/resident/companion.dart`, `speech_bubble.dart`, `topic_drawing.dart` | The robot, its speech bubble, the topic drawings |
| `lib/resident/room.dart`, `call_drawing.dart`, `balanced_text.dart` | The window and wall, the drawings on S-3, even lines |
| `lib/staff/door_sign.dart` | The room number sign and the small state marks |
| `lib/core/staff_auth.dart`, `demo_accounts.dart` | Roles, the signed-in session, the fictional demo accounts |
| `lib/staff/login_screen.dart`, `staff_access.dart` | Sign-in screen; the role guard, sign-out and the idle limit |
| `lib/core/staff_directory.dart`, `lib/staff/staff_management_screen.dart` | Saved staff users and their rules; S-15 Staff management |
| `lib/core/resident_deletion.dart`, `lib/staff/deletion_record_screen.dart` | Deleting everything about a resident; the deletion record |
| `assets/fonts/` | Rubik and its license |
| `tool/app_icon/` | Draws the app icons from the robot |
| `lib/start/` | Start screen, choosing a resident, the "Demo" button |
| `lib/resident/` | S-1 home, S-2 conversation, S-3 caregiver called, shared buttons and frame |
| `lib/staff/` | S-11 staff board and coordinator board, S-12 profile, S-14 handled alerts |
| `lib/dev/speech_check.dart` | Speech test, not part of the app |
| `lib/l10n/` | Translations; `gen/` is generated |
| `l10n.yaml` | Localization settings |
| `docs/prd/` | Feature PRDs, with PDF copies in `pdf/` |
| `tool/prd_pdf/` | Exports the feature PRDs to PDF |
| `test/safety/` | Safety test set: 20 sentences of each kind in each language |
| `test/` | Tests named after the user stories and requirements in the PRDs |

## Testing record

### 2026-12-29: Deleting a resident (FR-27)

| Check | Result |
| --- | --- |
| `flutter analyze` | No issues |
| `flutter test --coverage` | 260 of 260 passed (17 new in `test/resident_deletion_test.dart`). Lines covered: 89.1% of `lib/`; `resident_deletion.dart` and `deletion_record_screen.dart` 100% |
| Nothing left behind | After a deletion no saved value contains the resident's name, a sentence she said, or (outside the AuditLog) her id |
| Failures | The record failing deletes nothing; a failure halfway (alerts or profile) is finished by trying again at once, with one record |
| By hand in Chrome (web build, Hebrew) | Coordinator deletes Miriam after the question; the board shows 2 residents and "Resident's data deleted"; the deletion record shows who and when, without her name |

Not tested: Android and iPad; Arabic and Russian texts reviewed by fluent speakers.

### 2026-12-24: Staff management (FR-26)

| Check | Result |
| --- | --- |
| `flutter analyze` | No issues |
| `flutter test --coverage` | 243 of 243 passed (22 new in `test/staff_management_test.dart`). Lines covered: 89.3% of `lib/`; `staff_directory.dart` 99%, `staff_management_screen.dart` 95% |
| Phone size (360 x 740) | Fits after "Staff users" became an icon on narrow screens |
| By hand in Chrome (web build, Hebrew) | Coordinator opens S-15; empty form shows "Required field"; a taken email is refused; a new coordinator is added, switched to caregiver, signs in and gets the caregiver board; `/staff-users` as a caregiver shows "No access"; removal asks first, and the removed user can't sign in |

Not tested: Android and iPad; Arabic and Russian texts reviewed by fluent
speakers.

### 2026-12-24: Staff sign-in and roles (GTAI-11)

| Check | Result |
| --- | --- |
| `dart format`, `flutter analyze` | Clean |
| `flutter test --coverage` | 221 of 221 passed (23 new in `test/staff_auth_test.dart`). Lines covered: 89.5% of `lib/`; `staff_auth.dart` and `demo_accounts.dart` 100%, `staff_access.dart` 89%, `login_screen.dart` 97% |
| Chrome (web build, headless screenshots) | The start screen shows "Staff sign-in"; `/#/staff` and `/#/coordinator` with nobody signed in show the sign-in screen, right to left |

Not tested: signing in by hand in Chrome (the widget tests type and tap through it); Android and iPad;
a screen reader reading the error message; Arabic and Russian texts reviewed by fluent speakers. No
real authentication provider exists to test against.

### 2026-12-15: Check before submitting, and a faster safety check

| Check | Result |
| --- | --- |
| `dart format`, `flutter analyze` | Clean |
| `flutter test` | 198 of 198 passed (11 minutes, with the emulator running) |
| Safety check speed, 67-word Arabic sentence | 26 to 99 ms before, 2 to 6 ms after; one sentence about 3 ms |
| Repository and its whole history | No keys, no ID numbers, one author with GitHub's private address |
| App on the Pixel 8 emulator (release build) | Opens on the start screen |

Not tested: the safety lists on new sentences after the change (the same tests pass, and the matching
logic is the same); a real phone; the AI server from Android (it only accepts the browser).

### 2026-12-15: A spoken welcome on the home screen

| Check | Result |
| --- | --- |
| `flutter analyze` | Clean |
| `flutter test` | 198 of 198 passed |
| Chrome, AI server blocked, **stand-in** for speech recognition | Welcome spoken, "I want to talk about the journey to the past" opened it without a second hello, quiet after 20 seconds, speaks again after a touch |
| Device voice in Chrome: voices that load late, and a refused first sentence | Silent before the fix when voices loaded late; now spoken in both cases (simulated) |
| Home screen at 800x1280, 1280x800, 1080x810, 1536x730 and 412x860 | Looked at in screenshots, works |

**Not tested:** choosing a topic with a real voice and microphone; the welcome with the Gemini voice;
Android or a real tablet; a room with a television on. A fluent speaker has not reviewed the new
Arabic sentences and topic words. The live AI check was not repeated, as the prompts didn't change.

### 2026-12-15: A room for the companion

| Check | Result |
| --- | --- |
| `flutter analyze` | Clean |
| `flutter test` | 154 of 154 passed |
| Chrome, AI server blocked, 800x1280, 1280x800, 1080x810, 1536x730 and 412x860 | Looked at: start, home, conversation, caregiver called, boards, profile. Not every screen at every size. All four times of day |

**Not tested:** this version on Android or a real tablet; the device's volume buttons with the app; what residents think of the new look.

### 2026-12-14: New look, and the app on Android

| Check | Result |
| --- | --- |
| `flutter analyze` | Clean |
| `flutter test` | 149 of 149 passed |
| Chrome, Hebrew and Arabic, 800x1280 and 1280x800, AI server blocked | Looked at: start, home, conversation, caregiver called, staff and coordinator boards, profile |
| Pixel 8 emulator, **release** build | Opens in about 6 seconds. Greeting spoken, mouth moves, microphone opens, caregiver called |

**Not tested:** speaking to it on Android; the mouth with the Gemini voice (automated test only);
a real tablet or iPad; button sizes with a ruler; what residents think of the robot.

### 2026-12-14: AI replies and voice

| Check | Result |
| --- | --- |
| `flutter analyze` | Clean |
| `flutter test` | 143 of 143 passed |
| `test/safety/live_ai_check.dart`: 100+ difficult sentences to the real AI, every answer read | Distress 32 of 32 called a caregiver. Advice 0 of 40. Ordinary sentences 1 of 30 wrongly called. Too slow for 5 of 91 |
| Chrome: whole Hebrew conversation with the AI replies and voice, and a **stand-in** for speech recognition | Worked, with a health question and distress |
| The same with the server off | Worked, with prepared replies and the device's voice |
| End of a sentence to the voice | 5.7 to 6.6 seconds with AI (3 replies); target 3 |
| The server refuses other websites | Yes, 403 |

After the live check, one Arabic reply ("right, you mentioned that") was blocked in code, and the
persona prompt got two small additions. The live check was not repeated after that.

**Not tested:** the final AI version with a real microphone; a whole Arabic conversation in Chrome
with the final version; older speakers; iPad. A fluent speaker has not reviewed the Arabic replies.

### 2026-12-14: Conversation screen and safety check

| Check | Result |
| --- | --- |
| `flutter analyze` | Clean |
| `flutter test` | 121 of 121 passed |
| Speech test in Chrome, 3 sentences in Hebrew and 3 in Arabic, spoken by a team member | All recognized correctly |
| Chrome: whole conversations in Hebrew and Arabic, with the real voices and a **stand-in** for speech recognition | Worked, with distress, a question about pills, silence, a call in the middle of a sentence, and leaving |
| Time from the end of a sentence to the reply, in the same runs | 2.1 to 2.8 seconds (6 replies). Real recognition may add to this |

**Android (later opened with a release build, see above).** The debug version builds and starts on the
Pixel 8 emulator without an error in the log, but the screen stayed white for over a minute.
The emulator was overloaded and very slow on this computer, so it may not be the app. Stopped
at Amjad's request.

**Not tested:** the conversation screen with a real microphone; older speakers; iPad; button
sizes with a ruler.

### 2026-12-14: The coordinator's own board

| Check | Result |
| --- | --- |
| `flutter analyze` | Clean |
| `flutter test` | 58 of 58 passed |
| Chrome: both boards on a computer screen, the coordinator's board at phone width | Looked at in screenshots, works |

**Not tested:** the new board on Android or iPad, and an open alert on it by eye (automated
test only).

### 2026-12-13: Features 3, 4, 5 and 6, first version

| Check | Result |
| --- | --- |
| `flutter analyze` | Clean |
| `flutter test` | 56 of 56 passed |
| Chrome: home screen, calling for help, staff board, profile form | Looked at in screenshots, works |
| Chrome: an alert after closing and reopening the browser at the same address | Still there |
| Android debug build | Builds |

**Not tested:** speech, in any language; the new screens on Android; iPad; button sizes with
a ruler; Arabic screens by eye (automated tests only).

### 2026-12-12: Project setup
| Check | Result |
| --- | --- |
| `dart format .`, `flutter analyze` | Clean |
| `flutter test` | 4 of 4 passed |
| Web build, opened in headless Chrome | Placeholder screen shows in Hebrew |
| Android debug build, opened on the Pixel 8 emulator | Placeholder screen shows in Hebrew |

**Not tested:** iPad (no Mac), a physical Android device, a tablet-sized Android screen,
and Arabic and Russian on a real screen (automated tests only).
