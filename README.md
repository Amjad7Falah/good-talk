# Good Talk (שיחה טובה)

A voice companion for nursing-home residents, built with Flutter and Dart. A resident has a
large, simple screen and talks aloud with the companion in Hebrew or Arabic; staff have a board
with calls for help and a list of residents.

![The home screen, and the companion speaking](docs/screenshots/resident.png)

Course project by Amjad Falah and Adam Fraira. Developing Smart Mobile Apps with AI,
Kinneret College, 2026-27.

> **Demo version.** Use made-up details only. Everything is saved on one device, so a call for
> help does **not** reach any other device yet. Its safety check can miss distress, so it is not
> for real residents.

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.47 or newer, and Google
Chrome.

```bash
flutter pub get
flutter run -d chrome --web-port=5000
```

Keep the same port each time, because the browser saves data separately for each address. Use
Chrome for the AI replies and the natural voice.

The app also runs on Android, with prepared replies and the voice of the device. It was tried on a
virtual phone only. The release version is much faster there than the debug one:

```bash
flutter run --release -d <device-id>   # ids: flutter devices
```

Talking needs a microphone, internet, and a Hebrew or Arabic voice on the device. Without a
voice, the sentences still appear in large text. Speech recognition may send audio to Google.

Run the tests with `flutter test`.

### AI replies and a natural voice (optional)

The app works without this step, with prepared replies and the voice of the device. For real AI
conversations you also need [Python](https://www.python.org/downloads/) 3.10 or newer (nothing to
install with it) and a free key from [Google AI Studio](https://aistudio.google.com/apikey):

1. Copy `functions/.env.example` to `functions/.env`, and put your key in it. Git ignores that
   file. Never put a key anywhere else in the project.
2. In a second terminal, start the server, and leave it running:

   ```bash
   python functions/server.py
   ```
3. Run the app in Chrome on the same computer, with `--web-port=5000` as above.

On Google's free plan, the natural voice is limited to about 30 sentences a day. After that the app
uses the voice of the device. Google may also use what it receives on that plan to improve its
products, so use made-up details only.

## Try it

1. Choose **המכשיר של הדייר** (Resident's device), then **מרים לוי**.
2. Allow the microphone. The companion greets Miriam and asks what she would like to talk about.
   Say **מסע אל העבר** (Journey to the past), or tap it. Answer
   aloud when the companion puts its hand to its ear. Try "אהבתי את הים" (I loved the sea), then "כואב לי בחזה"
   (my chest hurts), which calls a caregiver.
3. Go home and tap **קריאה למטפל** (Call a caregiver). The screen shows the real status.
4. Tap **הדגמה** (Demo), choose **כניסת צוות** (Staff sign-in) and sign in as the caregiver. Answer the
   call with **בדרך** (On my way), then tap **יציאה** (Sign out).
5. Sign in as the coordinator for a separate board, where you can see whose consent is missing, add a
   resident, or edit a profile and consent. **Staff users** there adds and removes staff accounts and
   sets their role.

Demo staff accounts (fictional; password `GoodTalk-Demo-2026` for both):

| Role | Email |
| --- | --- |
| Caregiver | `caregiver@goodtalk.example` |
| Coordinator | `coordinator@goodtalk.example` |

**The sign-in is a demo, not security.** The accounts are checked on the device and are public here.
Real staff accounts need Firebase Authentication and server checks (see `HANDOFF.md`).

## Features in Sprint 01

| Feature | State |
| --- | --- |
| Resident profile and consent | Working |
| Resident home screen | Working |
| Call a caregiver | Working |
| Staff board | Working |
| Staff sign-in and roles (GTAI-11) | Demo only: fictional accounts checked on the device |
| Staff management (FR-26) | Demo only: staff users saved on the device |
| Deleting a resident's data (FR-27) | The coordinator deletes everything about a resident; a record of who and when is kept |
| Conversation screen | Working in Chrome, with AI replies and voice, or prepared ones without the AI server |
| Safety check | Working, with word lists and an AI model as a second layer |

Each feature has its own PRD in [docs/prd/](docs/prd/README.md).

## Development Workflow and Git Conventions

### Branch Naming
- The main branch contains the shared project code.
- Create a separate branch for each Jira work item.
- Use the naming format: GTAI-<issue-number>-<short-description>.
- Example: GTAI-29-github-actions.

### Commit Conventions
- Include the Jira issue key in every commit message.
- Write a clear description of the change.
- Mark AI-assisted contributions with [ai-assisted].

### Pull Request Process
1. Create a dedicated branch from main.
2. Implement and test the changes.
3. Push the branch to GitHub.
4. Open a pull request referencing the Jira issue.
5. Request a code review from the other team member.
6. Verify that all required CI checks pass.
7. Merge only after human approval.

### Quality Checks
Run the following commands before submitting changes:

- flutter pub get
- flutter analyze
- flutter test --coverage

### Security Guidelines
- Never commit API keys, passwords or access tokens.
- Store sensitive configuration in ignored environment files.
- Use fictional resident information during development.
- Review staged files before committing.
