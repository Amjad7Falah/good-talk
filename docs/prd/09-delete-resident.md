# PRD 9: Deleting a resident's data

## 1. Project details and team members

| Item | Value |
| --- | --- |
| Project | Good Talk (שיחה טובה), a voice companion for nursing-home residents |
| Feature | 9. Deleting a resident's data |
| **Student responsible** | **Amjad Falah** (specification and development) |
| Team | Amjad Falah, Adam Fraira |
| Course | Developing Smart Mobile Apps with AI, Kinneret College, 2026-27 |
| Lecturer | Khalid Zoabi |
| Sprint | Sprint 01 |
| Version | 1.0, 29.12.2026 |
| Status | Built; waiting for code review |
| Main PRD items | FR-27, US-10, NFR-4 (AuditLog), NFR-5, section 4 (user types); screen S-12 |

## 2. Product summary and vision

The coordinator can delete everything the app keeps about a resident: the profile with its
consent, the conversations and the alerts. Only a record of who deleted it and when stays. After
the deletion, nothing saved names the resident.

**Value:** when a resident leaves the home or the family withdraws, their data really goes away,
as privacy rules and the family expect, and the home can show who did it.

**This sprint** the data is on the device, and the deletion runs there. **Vision:** the server
deletes the resident's data and writes the AuditLog record in one operation, and the resident's
iPad is unpaired at the same time.

## 3. Problem and need

- A profile could be edited, and consent withdrawn, but a resident's data could never be removed.
- Alerts keep the sentence that caused a distress alert, so they are personal data too.
- A deletion must leave a trace of who did it, but not of the resident.

## 4. Target audience and user types

| User | Needs | Can | Cannot |
| --- | --- | --- | --- |
| Coordinator | To remove a resident's data completely, and to show who did it | Delete a resident after a question; open the deletion record | Undo a deletion |
| Caregiver | Nothing new | Nothing new | Delete a resident or open the deletion record |
| Resident and family | Their data deleted when they ask | Ask the coordinator | |

## 5. Existing solutions and differentiation

This is our own design assessment, not a market study.

| Alternative | What's missing for us | What we do |
| --- | --- | --- |
| Withdrawing consent (feature 4) | The data stays, only conversations stop | Everything is deleted |
| Deleting by hand in the database | Needs a developer, misses data, leaves no record | One action in the app, with a record |
| Hiding the resident from lists | The data is still kept | The data is deleted, not hidden |

## 6. Goals and success metrics

| Goal | Metric | Target |
| --- | --- | --- |
| Complete | Saved values that name the resident after deletion | 0 |
| Accountable | Deletions without a record of who and when | 0 |
| Only by the coordinator | Ways for a caregiver to delete | 0 |
| No accidents | Deletions without a question first | 0 |
| Checked | Automated tests for the data layer and the screens | All pass |

## 7. Product scope and prioritization

| This sprint | Priority |
| --- | --- |
| "Delete resident" on the coordinator's profile screen, with a question | Must |
| Delete the profile, consent, conversations and alerts | Must |
| A record of who deleted and when, without the resident's details | Must |
| Only a coordinator, checked in the data layer | Must |
| A deletion that fails halfway can be finished by trying again | Must |
| The deletion record, for the coordinator | Should |

**Later:** deletion on the server in one operation, unpairing the resident's iPad, deleting
memory items and summaries once they exist, and keeping the record for 24 months (NFR-5).

**Out of scope:** undoing a deletion, and exporting a resident's data before deleting.

## 8. Functional requirements

| ID | Requirement | Main PRD | Priority |
| --- | --- | --- | --- |
| DEL-1 | The coordinator's profile screen has a red "Delete resident" button below "Save". It asks "Delete all of {name}'s data? The profile, consent, conversations and alerts will be deleted. This can't be undone." with "Cancel" and "Delete". | FR-27 | Must |
| DEL-2 | Only a coordinator can delete. The data layer checks the saved staff user's role, not the screen or the session. | Section 4, NFR-4 | Must |
| DEL-3 | Deleting removes the resident's conversations and then the profile with its consent. | FR-27 | Must |
| DEL-4 | Deleting removes all of the resident's alerts, open and handled, with any sentence they keep. | FR-27, NFR-5 | Must |
| DEL-5 | After deleting, the coordinator board opens with "Resident's data deleted", and the resident is in no list. No saved value names the resident or keeps their words. | FR-27, US-10 | Must |
| DEL-6 | Before anything is deleted, a record is written: the resident's id, who deleted (id and name) and when (UTC). It keeps no name, room or story. | FR-27, NFR-4 | Must |
| DEL-7 | The coordinator board has "Deletion record". It lists each deletion, newest first, as "Resident data deleted by {name}" with the date and time in Israel. | FR-27, NFR-4 | Should |
| DEL-8 | If the record can't be written, nothing is deleted. If a later step fails, "Saving failed" is shown, the resident is still listed, and trying again finishes the deletion with one record. | NFR-9 | Must |
| DEL-9 | A caregiver sees no "Delete resident" and no "Deletion record", and the address `/deletion-record` shows "no access". | Section 4, NFR-4 | Must |
| DEL-10 | "Reset demo data" brings back the sample residents and clears the deletion record. | PROF-10 | Must |
| DEL-11 | All new texts exist in Hebrew, Arabic and Russian. | FR-22 | Must |

## 9. User stories and use scenarios

| ID | User story | Acceptance criterion |
| --- | --- | --- |
| DEL-US-1 | As a coordinator, I want to delete a resident who left, so their data isn't kept. | Given Miriam's profile, when "Delete resident" is tapped and confirmed, then the board opens without her, and her conversations and alerts are gone. |
| DEL-US-2 | As the nursing home, we want to show who deleted a resident and when. | Given a deletion, when "Deletion record" is opened, then it shows "Resident data deleted by Ronit Avraham" with the time, and not the resident's name. |
| DEL-US-3 | As a family, we want nothing kept about our relative. | Given a deletion, then no saved value contains the resident's name or a sentence they said. |
| DEL-US-4 | As a coordinator, I don't want to delete by mistake. | Given the question, when "Cancel" is tapped, then nothing changes and no record is written. |
| DEL-US-5 | As the nursing home, we want only coordinators to delete. | Given a signed-in caregiver, then there is no way to delete, and a caregiver's request is refused by the data layer. |

**Main scenario**

1. A resident leaves the home, and the family asks for the data to be deleted.
2. The coordinator opens the resident's profile and taps "Delete resident".
3. They read the question and tap "Delete".
4. The board opens without the resident; the deletion record shows who deleted and when.

**Edge cases**

| Situation | What happens |
| --- | --- |
| The resident has an open alert | The alert is deleted with everything else |
| Saving fails halfway | "Saving failed"; the resident is still listed; trying again finishes it |
| The record can't be written | Nothing is deleted |
| A coordinator demoted while signed in elsewhere | The data layer goes by the saved role and refuses |
| An id that doesn't exist | Nothing is deleted, and no record is written |

## 10. Screens and user experience

![Delete resident and deletion record wireframe](img/s12-delete-resident.png)

**S-12 Resident profile**, coordinator

| Area | Contents | Actions |
| --- | --- | --- |
| Bottom | Below "Save" | "Delete resident" (red), then the question |

**Deletion record**, coordinator only

| Area | Contents | Actions |
| --- | --- | --- |
| List | "Resident data deleted by {name}", date and time | None |
| Empty | "No deletions yet" | None |

- The button is red and has an icon and a word, so the danger isn't shown by color alone.
- The layout is right to left in Hebrew and Arabic, and fits phones, tablets and computers.

**Goes to:** back to the coordinator board.

## 11. Data and external interfaces

| Data | Change |
| --- | --- |
| Resident (with Consent) | Deleted |
| Conversation | The resident's are deleted |
| Alert | The resident's are deleted, open and handled |
| AuditLog (new) | id, action (`residentDeleted`), residentId, byUserId, byName, at (UTC). Saved under `auditLog` |

The resident's device keeps no pairing and no conversation content this sprint, and the local AI
server keeps nothing per resident, so there is nothing else to delete. No external service is
used.

## 12. Platforms and device capabilities

Runs in Chrome and on Android. It needs local storage and no permissions. An iPad version is
planned but not tested yet.

## 13. Non-functional requirements

| Area | Requirement |
| --- | --- |
| Privacy | After deletion, nothing saved names the resident or keeps their words (NFR-5) |
| Security | **Demo only.** The data is on the device; the server must enforce this later |
| Reliability | The record is written first; every step can be run again |
| Usability | One button and one question; the question says what is deleted and that it's final |
| Testing | Unit tests for the deletion, the record, the role check and failures; widget tests for the screens |

## 14. Assumptions, constraints, dependencies and risks

**Depends on:** resident profiles (feature 4), alerts (feature 3), the coordinator board (feature 6),
staff sign-in (feature 7) and saved staff users (feature 8).

| Risk or assumption | Response |
| --- | --- |
| A deletion by mistake | A question that names the resident and says it's final |
| Partly deleted data after a failure | The resident stays listed until the last step, and trying again finishes |
| The record itself identifies the resident | It keeps only ids and the staff member's name |
| "Reset demo data" clears the record | Acceptable for a demo; the server keeps the AuditLog for 24 months |
| Data on the server isn't deleted | No server yet; it will delete in one operation with the record |

## 15. Milestones and open questions

| Date | Milestone |
| --- | --- |
| 29.12 | Built, with tests |
| Next | Code review and merge |

**Decided:** alerts are deleted with the resident, because they can quote what the resident said.

**Open questions**

- Should the deletion need a second person's approval?
- Should the family receive a confirmation that the data was deleted?
