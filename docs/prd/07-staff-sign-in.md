# PRD 7: Staff sign-in and roles

## 1. Project details and team members

| Item | Value |
| --- | --- |
| Project | Good Talk (שיחה טובה), a voice companion for nursing-home residents |
| Feature | 7. Staff sign-in and roles |
| **Student responsible** | **Amjad Falah** (specification and development) |
| Team | Amjad Falah, Adam Fraira |
| Course | Developing Smart Mobile Apps with AI, Kinneret College, 2026-27 |
| Lecturer | Khalid Zoabi |
| Sprint | Sprint 01 |
| Jira | GTAI-11 |
| Version | 1.0, 24.12.2026 |
| Status | Built; waiting for code review |
| Main PRD items | FR-34, NFR-4, section 4 (user types); screen S-10 |

## 2. Product summary and vision

Staff and coordinators sign in with an email and a password before they see anything about the
residents. The role of the account decides what they see and what they can do: a caregiver gets
the staff board and reads profiles; a coordinator also gets the coordinator board and edits
profiles and consent. Signing out, or 15 minutes without a touch, ends the session.

**Value:** the staff screens are no longer open to whoever picks up the device, and a caregiver
can't change a resident's profile or consent by mistake.

**This sprint** the sign-in is a demonstration: two fictional accounts are checked on the device.
**Vision:** Firebase Authentication with a verification code, roles checked again on the server,
and staff accounts managed by the coordinator.

## 3. Problem and need

- Before this feature, anyone could tap "Staff" or "Coordinator" on the start screen, so the role was a
  choice, not a fact about the person.
- Profiles hold personal details and consent records. Only the coordinator may change them
  (main PRD, section 4).
- Staff devices are shared and left on the ward. A forgotten open board shows residents' details
  to anyone passing.

## 4. Target audience and user types

| User | Needs | Can | Cannot |
| --- | --- | --- | --- |
| Caregiver | To get to the board quickly, and only see what the job needs | Sign in, see alerts and residents, answer alerts, read a profile, sign out | Open the coordinator board, add or edit residents, record consent |
| Coordinator | To manage profiles and consent | Everything a caregiver can, plus the coordinator board, adding and editing residents and consent | Manage staff users (not this sprint) |
| Resident | To talk without any sign-in | Use their own screens, as before | See any staff screen |

## 5. Existing solutions and differentiation

This is our own design assessment, not a market study.

| Alternative | What's missing for us | What we do |
| --- | --- | --- |
| A role chosen on the start screen (features 5 and 6) | No identity, anyone can be the coordinator | The role comes from the account that signed in |
| One shared password for the ward | No roles, can't tell who did what | One account per person, each with a role |
| A full identity provider now | Needs a backend we don't have yet | A replaceable account check: the screens stay when Firebase arrives |

## 6. Goals and success metrics

| Goal | Metric | Target |
| --- | --- | --- |
| Only signed-in staff see staff screens | Staff screens opened with nobody signed in that show residents' data | 0 |
| Roles hold | Ways a caregiver can reach the coordinator board or the edit form, including opening a screen directly | 0 |
| Quick | Steps from the start screen to the board | Tap, email, password, tap |
| Clear errors | Wrong sign-ins that show a message saying what to fix | 100% |
| Checked | Automated tests for sign-in, roles, direct opening and sign-out | All pass |

## 7. Product scope and prioritization

| This sprint | Priority |
| --- | --- |
| Sign-in screen with email and password | Must |
| Two roles, caregiver and coordinator, from the account | Must |
| Every staff screen checks the role itself, including when opened directly | Must |
| Sign out | Must |
| Clear messages for empty fields, a malformed email and wrong credentials | Must |
| Sign-out after 15 minutes without a touch | Should |

**Later:** Firebase Authentication, the verification code (FR-34), roles checked in the server's
security rules, the coordinator managing staff users (FR-26), a limit on repeated wrong
passwords, and recording who handled each alert.

**Out of scope:** a sign-in for residents (the device opens on their screen, FR-3) and for family.

## 8. Functional requirements

| ID | Requirement | Main PRD | Priority |
| --- | --- | --- | --- |
| AUTH-1 | The start screen offers "Resident's device" and "Staff sign-in". The second replaces the Staff and Coordinator choices of feature 5 (HOME-11). | FR-34 | Must |
| AUTH-2 | The sign-in screen asks for an email and a password. Both fields read left to right in every language, and the password is hidden. | FR-34 | Must |
| AUTH-3 | An empty field is marked "Required field". An email without the shape name@domain is marked as invalid. Nothing is checked until both are correct. | FR-34 | Must |
| AUTH-4 | A wrong email or a wrong password shows the same message, "Email or password is incorrect", so the screen doesn't show which emails have accounts. The password field is cleared. | NFR-4 | Must |
| AUTH-5 | If the account check can't run, the screen says sign-in isn't possible now and to try again. | FR-34 | Must |
| AUTH-6 | Emails are compared without case or surrounding spaces. Passwords are compared exactly. | FR-34 | Must |
| AUTH-7 | After sign-in, a caregiver sees the staff board and a coordinator sees the coordinator board. | Section 4 | Must |
| AUTH-8 | Every staff screen checks the signed-in role itself: the staff board and handled alerts (both roles), a profile (both roles; only a coordinator gets the edit form), the coordinator board and the new resident form (coordinator only). | Section 4, NFR-4 | Must |
| AUTH-9 | A staff screen opened with nobody signed in shows the sign-in screen. After sign-in, the screen that was asked for appears. | NFR-4 | Must |
| AUTH-10 | A staff screen opened with the wrong role shows "You don't have access to this screen" and a sign-out button. | Section 4 | Must |
| AUTH-11 | The browser addresses `/staff` and `/coordinator` follow AUTH-8 to AUTH-10. An unknown address shows the start screen. | NFR-4 | Must |
| AUTH-12 | "Sign out" on the staff boards returns to the start screen and ends the session. The boards then ask for a new sign-in. | FR-34 | Must |
| AUTH-13 | 15 minutes without a touch end the session; the staff screens then show the sign-in screen in place of their data. | NFR-4 | Should |
| AUTH-14 | The session is kept in memory only. Closing or reloading the app signs out. | NFR-4 | Must |
| AUTH-15 | The resident's screens need no sign-in, and "Call a caregiver" works as before. | FR-3, FR-18 | Must |
| AUTH-16 | All new texts exist in Hebrew, Arabic and Russian. | FR-22 | Must |

## 9. User stories and use scenarios

| ID | User story | Acceptance criterion |
| --- | --- | --- |
| AUTH-US-1 | As a caregiver, I want to sign in and get straight to my board. | Given the caregiver account, when they sign in, then the staff board opens and "Add resident" is not shown. |
| AUTH-US-2 | As a coordinator, I want to sign in and manage profiles. | Given the coordinator account, when they sign in, then the coordinator board opens with "Add resident". |
| AUTH-US-3 | As a staff member, I want to know why sign-in failed. | Given a wrong password, when "Sign in" is tapped, then "Email or password is incorrect" is shown, no board opens and the password field is empty. |
| AUTH-US-4 | As the nursing home, we want a caregiver unable to reach the coordinator's tools. | Given a signed-in caregiver, when the coordinator board or the new resident form is opened directly, then "You don't have access to this screen" is shown and no resident is added. |
| AUTH-US-5 | As the nursing home, we want no resident details shown without sign-in. | Given nobody is signed in, when a profile or `/coordinator` is opened directly, then the sign-in screen is shown and no details appear. |
| AUTH-US-6 | As a caregiver, I want to sign out when my shift ends. | Given a signed-in coordinator, when "Sign out" is tapped, then the start screen is shown, the session is empty, and opening a board asks for sign-in again. |
| AUTH-US-7 | As the nursing home, we want a forgotten board to close itself. | Given a signed-in caregiver, when 15 minutes pass without a touch, then the sign-in screen replaces the board. A touch before that starts the 15 minutes again. |

**Main scenario**

1. A caregiver taps "Staff sign-in", types the email and password and taps "Sign in".
2. The staff board opens. They answer an alert and read Miriam's profile.
3. At the end of the shift they tap "Sign out" and the start screen appears.
4. The coordinator signs in on the same device, gets the coordinator board and records a consent.

**Edge cases**

| Situation | What happens |
| --- | --- |
| "Sign in" tapped with empty fields | Both fields are marked "Required field"; nothing is checked |
| Email typed in capitals or with spaces | It still signs in (AUTH-6) |
| Password typed in the wrong case | "Email or password is incorrect" |
| `localhost:5000/#/coordinator` typed by a caregiver | "No access" |
| The session ends while a profile form is half filled | The sign-in screen replaces it; what was typed is lost (a follow-up) |
| The app is reloaded | Signed out; the boards ask for sign-in |

## 10. Screens and user experience

![S-10 wireframe](img/s10-sign-in.png)

**S-10 Staff sign-in**

| Area | Contents | Actions |
| --- | --- | --- |
| Title bar | "Staff sign-in" | Back to the start screen |
| Notice | That this is a demo sign-in with fictional accounts, not secure | |
| Form | Email, password, a message when sign-in fails | "Sign in", or Enter in the password field |

**No access.** A lock icon, "You don't have access to this screen", and "Sign out" in the title bar.

**Staff boards (S-11).** "Sign out" replaces "Demo" in the title bar.

- The layout is right to left in Hebrew and Arabic; the email and password stay left to right.
- The error message is on white, at a contrast of 8.3:1, and is marked for screen readers to
  announce (not yet tried with a screen reader).
- The form fits phones, tablets and computers.

**Goes to:** S-11 Staff board or Coordinator's board, and the start screen through "Sign out".

## 11. Data and external interfaces

| Data | Use |
| --- | --- |
| StaffAccount | id, email, role. Held in memory while signed in; no password is kept in it |
| Demo accounts | Two fictional accounts in the app's code, with one public demo password |

Nothing is stored on the device for the session. No external service is used this sprint. The
account check is one replaceable part (`StaffAccounts`), so Firebase Authentication can take
its place without changing the screens.

**Demo accounts** (fictional; password `GoodTalk-Demo-2026` for both):

| Role | Email |
| --- | --- |
| Caregiver | `caregiver@goodtalk.example` |
| Coordinator | `coordinator@goodtalk.example` |

## 12. Platforms and device capabilities

Runs in Chrome and on Android. It needs no permissions and no storage. An iPad version is planned
but not tested yet. Typing on a screen keyboard doesn't yet count as a touch for the 15-minute
limit.

## 13. Non-functional requirements

| Area | Requirement |
| --- | --- |
| Security | **Demo only.** The accounts and password are public, and the check runs on the device. Not to be used with real staff or residents' data |
| Privacy | Nothing that was typed is logged or stored |
| Usability | Messages say what to fix; one form, one button |
| Accessibility | Labels on both fields, the error marked for screen readers to announce, text contrast of at least 7:1 |
| Testing | Unit and widget tests for sign-in, roles, opening screens directly, sign-out and the idle limit |

## 14. Assumptions, constraints, dependencies and risks

**Depends on:** the staff board (feature 6), the resident profile (feature 4) and the start
screen (feature 5).

| Risk or assumption | Response |
| --- | --- |
| **The demo sign-in looks secure but isn't** | Stated on the sign-in screen, in the README, `HANDOFF.md`, `CHANGELOG.md` and the GTAI-11 report |
| Anyone with the code can get around a check on the device | Firebase Authentication and server rules before any real use |
| PRDs 4 to 6 describe the old start screen | Recorded in `HANDOFF.md` under "Differences from the PRD"; those PRDs stay as submitted |
| An idle sign-out loses a half-filled form | A follow-up in `HANDOFF.md` |
| "Reset demo data" on the start screen is open to anyone | A follow-up in `HANDOFF.md` |

## 15. Milestones and open questions

| Date | Milestone |
| --- | --- |
| 24.12 | Built, with 23 new tests; all 221 tests pass |
| Next | Code review and merge (GTAI-11 pull request) |

**Open questions**

- Should "Reset demo data" need a coordinator?
- Should a coordinator see the caregivers' board as well as their own?
- Which verification code method will the nursing home use: SMS, email or an app?
