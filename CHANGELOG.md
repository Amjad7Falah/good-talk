# Changelog

Newest first. Each entry names the PRD requirements it touches.

## 2026-12-29: Deleting a resident's data (FR-27)

**Added**
- "Delete resident" on the coordinator's profile screen (S-12), with a question that names the
  resident and says it can't be undone (FR-27, DEL-1).
- `deleteResident`: deletes the resident's alerts, conversations, and then the profile with its
  consent. Only a saved coordinator may do it (DEL-2 to DEL-4).
- The AuditLog: before deleting, a record of the resident's id, who deleted and when, with no name,
  room or story (NFR-4, DEL-6). "Deletion record" on the coordinator board lists it (DEL-7).
- Feature PRD 9, `docs/prd/09-delete-resident.md`, with its PDF and wireframe.
- `test/resident_deletion_test.dart`.

**Changed**
- "Reset demo data" also clears the deletion record.
- A resident's alerts are deleted with the resident (was an open question in `HANDOFF.md`).

## 2026-12-24: Staff management (FR-26)

**Demo only.** Staff users are saved on the device; this is not security.

**Added**
- S-15 Staff management, for coordinators: a list of staff users with name, email and role; adding a
  user with a first password; changing another user's role; removing another user after a question
  (FR-26, STAFF-1 to STAFF-14).
- `StaffDirectory`: staff users saved on the device. Sign-in now checks passwords against it, and the
  two demo accounts are its first two users. Passwords are saved as a salted SHA-256 hash.
- The data layer refuses changes by anyone who isn't a saved coordinator, changes to one's own
  account, and removing or demoting the last coordinator.
- "Staff users" on the coordinator board (an icon on phones), and the address `/staff-users`.
- The `crypto` package (Dart team) for the password hash.
- Feature PRD 8, `docs/prd/08-staff-management.md`, with its PDF and the S-15 wireframe.
- `test/staff_management_test.dart`.

**Changed**
- "Reset demo data" also brings back the two demo accounts.
- `DemoStaffAccounts` now only holds the demo accounts' details; it no longer checks passwords.

## 2026-12-24: Staff sign-in and roles (GTAI-11)

**Demo only.** The accounts are fictional and checked on the device, with no authentication provider.
This is not security; see `HANDOFF.md`, Staff login.

**Added**
- A staff sign-in screen with email and password (FR-34). Empty fields, an email without its shape and
  a wrong email or password each get their own message; a wrong email and a wrong password get the
  same one, so the screen doesn't show which emails have accounts.
- `AuthService`: who is signed in, kept in memory only. Two fictional demo accounts, a caregiver and a
  coordinator (`DemoStaffAccounts`).
- `StaffOnly`: every staff screen checks the signed-in role itself, so opening it directly (a pushed
  route, an address in the browser) is checked like a button (section 4, NFR-4).
- Named routes `/staff` and `/coordinator`; an unknown address leads to the start screen.
- "Sign out" on the staff boards: ends the session and returns to the start screen.
- Sign-out after 15 minutes without a touch (FR-34, NFR-4).
- `test/staff_auth_test.dart`: sign-in, roles, opening screens directly, sign-out and the idle limit.
- Feature PRD 7, `docs/prd/07-staff-sign-in.md` (AUTH-1 to AUTH-16), with its PDF, the S-10 wireframe,
  listed with the Sprint 01 features in `docs/prd/README.md`. PRDs 1 to 6 are unchanged.

**Changed**
- The start screen has one "Staff sign-in" button in place of "Staff" and "Coordinator". The role of
  the account decides which board opens.
- The profile screen (S-12) takes the role from the signed-in account, not from the screen that
  opened it. Only a coordinator can open the new resident form.
- `StaffRole.staff` is now `StaffRole.caregiver`, and moved to `lib/core/staff_auth.dart`.
- The staff tests sign in first (`signIn` in `test/helpers.dart`).

**Not done:** the verification code in FR-34, managing staff users (FR-26), and checks on a server.

## 2026-12-15: A faster safety check

**Fixed**
- The word-list safety check (FR-16, FR-17, SAFE-10) split a sentence again for every part of every
  "all parts anywhere" entry. A 67-word sentence took 26 to 99 ms, close to the 100 ms limit, and the
  timing test failed when the computer was busy. The sentence is now split once: 2 to 6 ms. What is
  found has not changed.

## 2026-12-15: Project notes and the PRD in the repository

**Added**
- `CLAUDE.md`, `HANDOFF.md`, `CHANGELOG.md` and the main PRD (`docs/PRD-good-talk-v1.2-EN.pdf`) are
  in the repository, so the whole team works from the same notes.

**Changed**
- The PRD in the repository has the students' ID numbers removed. No requirement changed.

## 2026-12-15: A spoken welcome on the home screen

**Added**
- S-1: the companion greets the resident, asks what to talk about, and listens (HOME-13 to HOME-18,
  FR-6, FR-8). The resident can say a topic in Hebrew or Arabic. Any other sentence opens a free chat
  that answers it.
- A touch on the companion starts the welcome again after a silence.
- Every sentence on S-1 goes through the safety check first (FR-16, FR-17).
- `test/welcome_test.dart` and `test/home_words_test.dart`.

**Changed**
- A conversation that follows the welcome goes on without a second hello (CONV-1).
- PRDs 1 and 5.

**Fixed**
- The welcome could be silent in Chrome with the device's voice: the browser's voices weren't loaded
  yet. The app now waits up to 3 seconds for them, and tries a refused sentence once more.
- "Not so good" got a happy prepared reply, because "good" is in it.
- Listening that was stopped could start again next to a newer one.

## 2026-12-15: A room for the companion

**Added**
- The robot stands on a windowsill on the start, home and conversation screens. The window shows
  the hills of the Galilee, and the sky follows the real time of day in Israel, like the greeting.
- Drawings for the four states of a call on S-3 (FR-17, US-12). The background turns from pink to
  calm green only after staff answered.
- A door sign with the room number on every staff row, alert and resident list.
- Tests: the view matches the greeting, the colors of S-3, balanced lines, and the longest names.

**Changed**
- The speech bubble always has the same size, so nothing moves between sentences. Larger words,
  and lines of about the same length (FR-8, NFR-7).
- One style for buttons, fields and dialogs on the staff screens.
- S-1: the robot stands in the middle above the greeting and the topics, in front of three or five
  arched windows.
- PRDs 1 and 5: the new home screen, and no volume buttons.

**Removed**
- Volume − and Volume + (FR-32, HOME-6, HOME-7). The companion speaks at full volume, and the
  device's own buttons change it.

## 2026-12-14: New look, and a talking companion

**Added**
- The companion is now a small robot built like an old table radio (FR-8, FR-9). It speaks,
  listens, thinks, sleeps and blinks. Its mouth moves only while the voice can be heard.
- Drawings for the four topics, a speech bubble, the Rubik font (bundled), and app icons.
- README: a picture of the resident's screens, and how to run on Android.

**Changed**
- New colors on every screen, buttons shaped like radio keys (NFR-7), and plainer staff boards.
- Phones get lower buttons, so the sentence still fits. Tablets keep 2.5 cm.
- PRDs 1 to 6: the companion, and that the app opens on Android.

**Fixed**
- The app opens on the Android emulator. The earlier white screen was seen only with the slow
  debug build.

## 2026-12-14: AI replies and a natural voice

**Added**
- Replies from Google Gemini that fit what was said, and a natural AI voice (FR-9 to FR-12). The
  prepared replies and the voice of the device stay as a backup.
- The model also judges every sentence that the word lists let through, and can call a caregiver
  or refer to staff (FR-16, FR-17). It can't cancel what the word lists decided.
- `functions/server.py`: a small local server that holds the AI key (NFR-3), with the first
  versioned prompts in `functions/prompts/`.
- Checks in code on every AI reply, "Thinking" on the conversation screen, and a live check with
  difficult sentences, `test/safety/live_ai_check.dart`.

**Fixed**
- A greeting such as "hey" got an unrelated reply. It now gets a greeting, also without AI.

**Changed**
- PRD 1 and PRD 2: the AI model, what it receives, its limits and the new safety results.

## 2026-12-14: Conversation screen and safety check

**Added**
- Spoken conversations in Hebrew and Arabic, with prepared replies that fit what the resident
  says (FR-6, FR-8 to FR-13, FR-20, FR-21). The topic buttons open them.
- A safety check on every sentence, an output filter on everything said, and a safety test set
  (FR-16, FR-17).
- A setup alert when the microphone is missing or not allowed.
- 60 sentences for the companion, also in Russian for later.

**Fixed**
- In browsers, a sentence that came right after an interrupted one was not spoken.
- S-3 stops speaking when it starts to close, so it can't cut off the conversation.

**Changed**
- All six PRDs match the app. PRD 2 reports what the word lists miss.

## 2026-12-14: A separate board for the coordinator

**Added**
- The coordinator's own board: counts, each resident's consent status with missing consent
  first, and "Add resident" at the top (FR-1, FR-2, FR-23). Alerts still come first.

**Changed**
- The staff board is now only for staff, and no longer has the coordinator's controls.
- PRD 6: BOARD-13, BOARD-14 and BOARD-US-6 were added, with a description of the new board.

## 2026-12-13: First four features

**Added**
- Resident profile and consent, with three made-up residents (FR-1, FR-2).
- Resident home screen in Hebrew and Arabic, with volume and a start screen (FR-5, FR-32).
  The topic buttons wait for the conversation screen (FR-6).
- Call a caregiver, with one alert per event and its real status (FR-17, FR-18).
- Staff board with alerts, residents and handled alerts (FR-19, FR-23).
- A speech test for developers, and microphone permissions on Android and iOS.
- Tests for the user stories of these features.

**Changed**
- PRD 1: the gentle ending after silence is a Should. PRD 2: word matching is simpler, and the
  main scenario was added. PRD 3: edge cases were added. PRD 4: a wireframe was added.

## 2026-12-12: Sprint 01 PRDs

Documents only; no requirement is implemented yet.

**Added**
- Six feature PRDs in `docs/prd/`, with PDF copies: conversation screen, safety check, call a
  caregiver, resident profile and consent, resident home screen, and staff board. They cover
  parts of FR-1, FR-2, FR-5, FR-6, FR-8 to FR-13, FR-16 to FR-23 and FR-32.
- An overview with responsibilities and the decisions all six share.
- `tool/prd_pdf`: exports the PRDs to PDF.

**Changed**
- `HANDOFF.md`: where Sprint 01 differs from the main PRD.

## 2026-12-12: Project setup

Groundwork only; no PRD requirement is complete yet.

**Added**
- Flutter project `good_talk` for Android, web and iOS.
- Localization in Hebrew, Arabic and Russian, with text direction following the language
  (groundwork for FR-22 and NFR-7).
- A placeholder screen showing the app name.
- Tests for text direction and for matching keys in every language file.
- `.gitignore` rules for secrets, Firebase and Cloud Functions files.
- `HANDOFF.md`, `CHANGELOG.md` and `README.md`.

**Changed**
- Development runs on Android and in Chrome as well as iPad, because the team has no Mac.
  The PRD says iPadOS only; see "Differences from the PRD" in `HANDOFF.md`.
- `CLAUDE.md`: placeholders filled in or moved to the open questions in `HANDOFF.md`.
- The planned backend language is Python.
- The PRD moved to `docs/PRD-good-talk-v1.2-EN.pdf`.
