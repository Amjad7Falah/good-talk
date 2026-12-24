# GTAI-11 | Staff authentication and role-based access

[View the Jira story](https://adamfraira16.atlassian.net/browse/GTAI-11) · 24 December 2026

**Result:** staff sign in with email and password, and the role of the account decides what they can
see and do. All 221 automated tests pass.

> **Demo authentication only. This is not security.** The two accounts are fictional and checked on
> the device, and their password is public in this file and in the code. No authentication provider
> is connected. Before any real staff member signs in, this must be replaced with Firebase
> Authentication (email, password and a verification code, FR-34) and checks on the server (NFR-4).

## Demo accounts

| Role | Email | Password |
| --- | --- | --- |
| Caregiver | `caregiver@goodtalk.example` | `GoodTalk-Demo-2026` |
| Coordinator | `coordinator@goodtalk.example` | `GoodTalk-Demo-2026` |

## What each role can do

| Screen or action | Nobody signed in | Caregiver | Coordinator |
| --- | --- | --- | --- |
| Resident's device (home, conversation, call a caregiver) | Yes, no sign-in (FR-3) | Yes | Yes |
| Staff board, alerts, handled alerts | Sign-in screen | Yes | Yes |
| Read a resident's profile | Sign-in screen | Yes, read only | Yes |
| Coordinator board, add or edit a resident, consent | Sign-in screen | "No access" | Yes |

Every staff screen checks the role itself (`StaffOnly`), so opening it directly (a pushed route, or
`/#/coordinator` typed in the browser) is checked the same way as a button.

## Behavior

- **Wrong email or password:** one message for both, so the screen doesn't show which emails have
  accounts. The password field is cleared.
- **Empty field or an email without its shape:** marked under the field, nothing is checked.
- **Session:** kept in memory only. Reloading or closing the app signs out.
- **Sign out:** returns to the start screen and clears the session; the boards need a new sign-in.
- **Idle:** 15 minutes without a touch signs out (FR-34, NFR-4).

## Automated tests

`test/staff_auth_test.dart` covers sign-in for both roles, wrong and empty credentials, opening each
staff screen directly while signed out or with the wrong role, sign-out and the idle limit. The
existing tests in `test/staff_screens_test.dart` now sign in first.

## Not done in this story

- The verification code in FR-34, and a limit on repeated wrong passwords.
- Managing staff users (FR-26).
- Checks on a server. Today the device decides, which anyone with the code can get around.
- "Reset demo data" on the start screen is still open to anyone.

## Documentation

An AI assistant helped with the implementation and this report.
