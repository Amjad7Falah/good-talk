# GTAI-10 | Create and edit resident profiles

[View the Jira story](https://adamfraira16.atlassian.net/browse/GTAI-10) · Sprint 1 · 21 December 2026

**Result** — Five manual checks passed in the tested Chrome session and same-profile restart. This report documents existing behavior. No application code changed.

## Test setup

A team member tested the Flutter web prototype on Windows using Chrome and fictional resident data. The coordinator dashboard initially showed three residents. Screenshot numbers refer to the team's separate evidence set.

| Check | Action and expected outcome | Observed result | Evidence |
|---|---|---|---|
| Required fields | Try to save a blank form. Expect validation feedback and no save. | Pass. The form prompted the tester to correct the highlighted fields. | 45–46 |
| Create | Enter a fictional resident named דוד כהן in room 15. Expect one new card. | Pass. The dashboard showed four residents, including the new card in room 15. | 47 |
| Edit | Change room 15 to 18 and save. Expect the same resident to show the new room. | Pass. The dashboard showed room 18 and four cards. | 48 |
| Persistence | Reload, then restart the web server and reopen the same origin in the same Chrome profile. Expect the saved profile to remain. | Pass on retest. The recreated profile remained in room 18 without consent. | 49 |
| Consent | Select the room 18 resident without consent. Expect conversation access to be blocked. | Pass. The screen greeted דודו and showed that conversations were unavailable. The caregiver call button remained visible. | 49–50 |

## Persistence retest

The first record was absent after switching from Flutter-launched Chrome to regular Chrome. The browser storage context may have changed. The evidence does not establish a cause.

1. Start the app with `flutter run -d web-server --web-port=5000` and open `http://localhost:5000` in regular Chrome.
2. Create the fictional resident again in room 18 without documented consent. Save and reload with Ctrl+F5.
3. Confirm the card remains. Close the tab, stop Flutter with q, then repeat step 1 using the same Chrome profile.
4. Reopen the coordinator dashboard and verify the room and consent status. Switch to the resident view to check conversation access.

The original record showed documented consent. The retest used a separate record without consent. The greeting confirmed the preferred name on the recreated record. No cross-profile synchronization, microphone activity, backend authorization or caregiver alert delivery was verified.

## Documentation

ChatGPT assisted with organizing the tester's observations and screenshots into this report. The manual checks are separate from the automated CI test count.
