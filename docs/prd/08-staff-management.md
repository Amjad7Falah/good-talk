# PRD 8: Staff management

## 1. Project details and team members

| Item | Value |
| --- | --- |
| Project | Good Talk (שיחה טובה), a voice companion for nursing-home residents |
| Feature | 8. Staff management |
| **Student responsible** | **Amjad Falah** (specification and development) |
| Team | Amjad Falah, Adam Fraira |
| Course | Developing Smart Mobile Apps with AI, Kinneret College, 2026-27 |
| Lecturer | Khalid Zoabi |
| Sprint | Sprint 01 |
| Version | 1.0, 24.12.2026 |
| Status | Built; waiting for code review |
| Main PRD items | FR-26, FR-34, section 4 (user types), StaffUser (section 11); screen S-15 |

## 2. Product summary and vision

The coordinator manages who can sign in to the staff screens: they add a staff member with a
name, an email, a role and a first password, change a member's role, and remove a member who
has left. A removed member can no longer sign in; a new role applies at the next sign-in.

**Value:** the nursing home decides who sees residents' details, without a developer, and a
caregiver who leaves loses access the same day.

**This sprint** staff users are saved on the device, and the two demo accounts of feature 7 are
the first two. **Vision:** staff users live in Firebase Authentication, an invitation email
replaces the first password, and every change is written to the AuditLog.

## 3. Problem and need

- Feature 7 signs staff in, but only two fixed demo accounts existed, so a real team couldn't
  be represented.
- Staff change: new caregivers join, others leave or become coordinators. Access has to follow.
- A coordinator must never lock everyone out, for example by removing the last coordinator.

## 4. Target audience and user types

| User | Needs | Can | Cannot |
| --- | --- | --- | --- |
| Coordinator | To control who can sign in, and with which role | Open S-15, add a staff user, change another user's role, remove another user | Change or remove their own account; remove the last coordinator |
| Caregiver | Nothing new | Sign in with the account the coordinator made | Open S-15 or change any account |

## 5. Existing solutions and differentiation

This is our own design assessment, not a market study.

| Alternative | What's missing for us | What we do |
| --- | --- | --- |
| Accounts written in the code (feature 7) | A change needs a developer and a new version | The coordinator manages accounts in the app |
| One shared ward account | No roles, and a leaver keeps the password | One account per person; removing it ends access |
| A full admin console (Firebase) | Needs the backend and technical skills | A simple screen in the staff interface, ready to move to Firebase |

## 6. Goals and success metrics

| Goal | Metric | Target |
| --- | --- | --- |
| Self-service | Steps to add a staff user | Open S-15, fill 4 fields, save |
| Access follows changes | A removed user who can still sign in | 0 |
| No lock-out | Ways to remove or demote the last coordinator, or one's own account | 0 |
| Passwords protected | Passwords saved as typed | 0 |
| Checked | Automated tests for the rules and the screen | All pass |

## 7. Product scope and prioritization

| This sprint | Priority |
| --- | --- |
| S-15: a list of staff users with name, email and role | Must |
| Add a staff user with name, email, role and a first password | Must |
| Change another user's role | Must |
| Remove another user, after a question | Must |
| The rules checked in the data layer, not only on the screen | Must |
| Saved on the device, and back to the demo accounts with "Reset demo data" | Must |

**Later:** Firebase Authentication with invitation emails, staff changing their own password,
resetting a forgotten password, and an AuditLog record for every change.

**Out of scope:** family accounts, and developers' accounts.

## 8. Functional requirements

| ID | Requirement | Main PRD | Priority |
| --- | --- | --- | --- |
| STAFF-1 | The coordinator board has a "Staff users" button that opens S-15. On a phone it is an icon with the same name for screen readers. Caregivers don't see it. | FR-26 | Must |
| STAFF-2 | S-15 lists every staff user with name, email and role, coordinators first, then by name. | FR-26 | Must |
| STAFF-3 | "Add staff user" asks for a name (up to 60 characters), an email, a role (caregiver or coordinator) and a first password of at least 8 characters. Empty fields are marked "Required field". | FR-26 | Must |
| STAFF-4 | An email that another user has, in any case, is refused with "There is already a user with this email". | FR-26 | Must |
| STAFF-5 | A new user can sign in at once with their email and first password, and gets the board for their role. | FR-26, FR-34 | Must |
| STAFF-6 | The coordinator changes another user's role with one tap. The new role applies at that user's next sign-in. | FR-26 | Must |
| STAFF-7 | The coordinator removes another user after confirming "Remove {name}? This account will no longer be able to sign in." The removed user can't sign in. | FR-26 | Must |
| STAFF-8 | The coordinator's own account shows "Your account" and has no role or remove controls. | Section 4 | Must |
| STAFF-9 | The data layer refuses any change by a user who isn't a saved coordinator, any change to one's own account, and any change that would leave no coordinator. | Section 4, NFR-4 | Must |
| STAFF-10 | Passwords are saved as a salted SHA-256 hash, never as typed. | NFR-4 | Must |
| STAFF-11 | Staff users are saved on the device and survive restarting the app. A failed save changes nothing and says that saving failed. | NFR-9 | Must |
| STAFF-12 | "Reset demo data" brings back the two demo accounts only. | PROF-10 | Must |
| STAFF-13 | S-15 and the add form are guarded like every staff screen: nobody signed in sees the sign-in screen, and a caregiver sees "no access", also at the address `/staff-users`. | NFR-4 | Must |
| STAFF-14 | All new texts exist in Hebrew, Arabic and Russian; emails read left to right. | FR-22 | Must |

## 9. User stories and use scenarios

| ID | User story | Acceptance criterion |
| --- | --- | --- |
| STAFF-US-1 | As a coordinator, I want to add a new caregiver. | Given S-15, when Noa is added with her email, the caregiver role and a first password, then she appears in the list, and signing in as her opens the staff board. |
| STAFF-US-2 | As a coordinator, I want to promote a caregiver. | Given a caregiver, when "Coordinator" is tapped on their card, then "Role changed" is shown, and their next sign-in opens the coordinator board. |
| STAFF-US-3 | As a coordinator, I want to remove someone who left. | Given a caregiver, when "Remove" is tapped and confirmed, then they leave the list and signing in with their account fails. |
| STAFF-US-4 | As the nursing home, we never want to be locked out. | Given S-15, then the coordinator's own card has no controls, and the data layer refuses to remove or demote the last coordinator. |
| STAFF-US-5 | As the nursing home, we want caregivers kept out of account management. | Given a signed-in caregiver, then the board has no "Staff users" button, and `/staff-users` shows "no access". |
| STAFF-US-6 | As a coordinator, I want to know why a new user wasn't saved. | Given an email that already exists or a password shorter than 8 characters, when "Save" is tapped, then the field says what to fix and no user is added. |

**Main scenario**

1. The coordinator signs in and taps "Staff users".
2. They add Noa as a caregiver with a first password, and tell her the password.
3. Noa signs in on the ward device and gets the staff board.
4. A month later, a caregiver who left is removed; their account no longer signs in.

**Edge cases**

| Situation | What happens |
| --- | --- |
| Email typed in capitals or with spaces | Saved in lower case without spaces; counted as taken if it exists |
| Name of only spaces | "Required field" |
| Saving fails | A message says saving failed; the list doesn't change |
| A coordinator demoted while signed in elsewhere | The data layer goes by the saved role, so their changes are refused |
| "Reset demo data" | Added users are gone; the two demo accounts are back |

## 10. Screens and user experience

![S-15 wireframe](img/s15-staff-management.png)

**S-15 Staff management**, coordinator only

| Area | Contents | Actions |
| --- | --- | --- |
| Top | | "Add staff user" |
| User cards | Name, email (left to right), role | Caregiver or Coordinator, "Remove" |
| Own card | Name, email, role and "Your account" | None |

**Add staff user**

| Area | Contents | Actions |
| --- | --- | --- |
| Form | Name, email, role, first password with the rule "At least 8 characters" | "Save" |

- The layout is right to left in Hebrew and Arabic, and fits phones, tablets and computers.
- Roles are shown in words, not only by color.

**Goes to:** back to the coordinator board.

## 11. Data and external interfaces

| Data | Use |
| --- | --- |
| StaffUser | id, name, email, role, salt, passwordHash. Saved on the device under `staffUsers` |
| StaffAccount | id, email, role of the signed-in user (feature 7); never holds a password |

No external service is used this sprint. Sign-in (feature 7) checks passwords against the saved
staff users. The password hash uses the `crypto` package from the Dart team.

## 12. Platforms and device capabilities

Runs in Chrome and on Android. It needs local storage and no permissions. An iPad version is
planned but not tested yet.

## 13. Non-functional requirements

| Area | Requirement |
| --- | --- |
| Security | **Demo only.** Accounts are saved on the device; anyone with the device or the code can get around it. Not for real staff accounts |
| Privacy | Staff names and emails are fictional in development; passwords are never saved as typed or logged |
| Reliability | A failed save changes nothing |
| Usability | One screen for all changes; a question before removing |
| Testing | Unit tests for every rule in the data layer, widget tests for S-15 and the add form |

## 14. Assumptions, constraints, dependencies and risks

**Depends on:** staff sign-in and roles (feature 7) and the coordinator board (feature 6).

| Risk or assumption | Response |
| --- | --- |
| **Local accounts look like real security** | Stated in this PRD, the README and `HANDOFF.md` |
| A coordinator locks everyone out | Own account can't be changed; the last coordinator can't be removed |
| A salted SHA-256 hash is weak against guessing | Acceptable for a demo; Firebase Authentication keeps passwords later |
| The first password is passed on by word of mouth | Invitation emails with Firebase later |
| Changes leave no record of who made them | AuditLog with the backend |

## 15. Milestones and open questions

| Date | Milestone |
| --- | --- |
| 24.12 | Built, with tests |
| Next | Code review and merge |

**Open questions**

- Should staff be able to change their own password?
- Should removing a user also be written somewhere staff can see, before the AuditLog exists?
