# PRD 6: Staff board

## 1. Project details and team members

| Item | Value |
| --- | --- |
| Project | Good Talk (שיחה טובה), a voice companion for nursing-home residents |
| Feature | 6. Staff board |
| **Student responsible** | **Adam Fraira** (specification and development) |
| Team | Amjad Falah, Adam Fraira |
| Course | Developing Smart Mobile Apps with AI, Kinneret College, 2026-27 |
| Lecturer | Khalid Zoabi |
| Sprint | Sprint 01, due 15.12.2026 |
| Version | 1.1, 14.12.2026 |
| Status | Built in Sprint 01 |
| Main PRD items | FR-19, FR-23; US-4, US-7; screens S-11 and S-14 |

## 2. Product summary and vision

One screen that shows staff who needs help now and who hasn't talked for a while. Open alerts
are at the top, with two steps to answer them. Below is a list of all residents with the time
of their last conversation. The coordinator has their own version, built for managing profiles
and consent.

**Value:** a busy caregiver understands the situation at a glance.

**This sprint** the board shows what happened on the same device. **Vision:** it runs on every
staff phone, with live updates and notifications.

## 3. Problem and need

- Staff carry a heavy load and don't have time to read through screens.
- An alert nobody answers is worth nothing. Staff need a clear way to take it and close it.
- Residents who stop talking are easy to miss, because nothing draws attention to them.

## 4. Target audience and user types

| User | Needs | Can | Cannot |
| --- | --- | --- | --- |
| Staff | To see what's urgent, quickly | See alerts and residents, answer alerts, view a profile | Add or edit residents, read conversations |
| Coordinator | To manage profiles and see whose consent is missing | See and answer alerts, add and edit residents | Read conversations |

There is no login this sprint. The role is chosen on the start screen for demonstration, and
this is not a security measure.

## 5. Existing solutions and differentiation

This is our own design assessment, not a market study.

| Alternative | What's missing for our staff | What we do |
| --- | --- | --- |
| Corridor call light | Shows where, but not why | Name, room, time and reason |
| Verbal handover between shifts | Depends on memory | A list that is always up to date |

## 6. Goals and success metrics

| Goal | Metric | Target |
| --- | --- | --- |
| Quick to handle | Taps to take and close an alert | 2 |
| Urgent first | Open alerts shown above the resident list | 100% |
| Correct | Residents whose last conversation time matches the saved data | 100% |
| Up to date | Time for a change in the data to appear on an open board | 2 seconds or less |

## 7. Product scope and prioritization

| This sprint | Priority |
| --- | --- |
| Open alerts at the top | Must |
| "On my way" and "Handled" | Must |
| Resident list with room and last conversation | Must |
| Sorting by last conversation | Must |
| Opening a profile, and adding a resident (coordinator) | Must |
| A separate coordinator board for profiles and consent | Must |
| A list of handled alerts | Should |

**Later:** secure login, notifications, sending an unanswered alert again after 3 minutes,
device status (connected or not), conversation summaries, and who handled each alert.

**Out of scope:** reading or listening to conversations.

## 8. Functional requirements

| ID | Requirement | Main PRD | Priority |
| --- | --- | --- | --- |
| BOARD-1 | Open alerts appear at the top: distress first, then button calls, then setup alerts. Within each type, the oldest is first. | FR-23 | Must |
| BOARD-2 | An alert shows the resident's name, room, type, time and status. A distress alert also shows the sentence that caused it. | FR-17 | Must |
| BOARD-3 | "On my way" changes a `Sent` alert to `Acknowledged` and saves the time. | FR-19 | Must |
| BOARD-4 | "Handled" changes an `Acknowledged` alert to `Handled`, saves the time and removes it from the open alerts. | FR-19 | Must |
| BOARD-5 | The list shows every resident's name, room and last conversation. With none, it says "Hasn't talked yet". | FR-23 | Must |
| BOARD-6 | On the staff board, the list can be sorted from the longest time without a conversation to the most recent, and by name. Residents who haven't talked yet come first in the first sort. | US-7 | Must |
| BOARD-7 | On the staff board, residents with no conversation since yesterday are marked in words and with an icon. | US-7 | Must |
| BOARD-8 | Residents without valid consent are marked "No consent". | FR-2 | Must |
| BOARD-9 | Tapping a resident opens their profile. | Section 10 | Must |
| BOARD-10 | "Add resident" appears only in the Coordinator role. | Section 4 | Must |
| BOARD-11 | Times are shown in Israel time. | Section 11 | Must |
| BOARD-12 | Handled alerts can be viewed in a separate list, newest first. | Section 10 | Should |
| BOARD-13 | The coordinator's board shows three counts: all residents, residents without consent, and residents who haven't talked today. | Section 4 | Must |
| BOARD-14 | The coordinator's board shows every resident's consent status, with those without consent first. | FR-2 | Must |

## 9. User stories and use scenarios

| ID | User story | Acceptance criterion |
| --- | --- | --- |
| BOARD-US-1 | As a staff member, I want to see who needs help. | Given Miriam said "My chest hurts", when the board opens, then her alert is at the top with her name, room 12 and the sentence. |
| BOARD-US-2 | As a staff member, I want to show that I'm on it. | Given a `Sent` alert, when "On my way" is tapped, then its status is `Acknowledged`, and the resident's screen S-3 says a caregiver is on the way. |
| BOARD-US-3 | As a staff member, I want to close an alert. | Given an `Acknowledged` alert, when "Handled" is tapped, then it leaves the open alerts and appears among the handled ones. |
| BOARD-US-4 | As a staff member, I want to see who hasn't talked today. | Given a resident with no conversation since yesterday, when the board opens, then the date of their last conversation is shown, and the list can be sorted from oldest to newest. |
| BOARD-US-5 | As a coordinator, I want to add a resident from the board. | Given the Coordinator role, then "Add resident" is shown. Given the Staff role, then it is not. |
| BOARD-US-6 | As a coordinator, I want to see whose consent is missing. | Given Yosef has no consent, when the coordinator's board opens, then he is first, marked "No consent", and the count of residents without consent is 1. |

**Main scenario**

1. A caregiver opens the Staff role and sees Miriam's alert at the top.
2. They tap "On my way" and go to room 12.
3. After helping her, they tap "Handled".
4. They sort the list and see that another resident hasn't talked since yesterday.

**Edge cases**

| Situation | What happens |
| --- | --- |
| No open alerts | "No open alerts" is shown |
| No residents | A message is shown, and the coordinator sees "Add resident" |
| A button is tapped twice | The status changes only once |
| Distress is said again while an alert is open | The same alert shows the newest sentence |
| A conversation is still open | It counts as the last conversation, using its start time |

## 10. Screens and user experience

![S-11 wireframe](img/s11-board.png)

The wireframe shows the full product. Device status ("device offline") is not part of this
sprint.

**S-11 Staff board**, for staff

| Area | Contents | Actions |
| --- | --- | --- |
| Open alerts | Alert cards, most urgent first | "On my way", "Handled" |
| Residents | Name, room, last conversation, marks | Open a profile, change the sort |
| Below the alerts | | "Handled alerts" |

**S-11 Coordinator's board.** It has a dark blue title bar, so the two are easy to tell apart.

| Area | Contents | Actions |
| --- | --- | --- |
| Open alerts | The same cards as on the staff board, shown only when there are any | "On my way", "Handled" |
| Counts | Residents, without consent, haven't talked today | |
| Profiles and consent | A card for each resident: name, room, consent, last conversation | "Add resident", edit a profile |
| Bottom | | "Handled alerts" |

**S-14 Alerts.** This sprint it shows handled alerts only. Open alerts are answered on S-11.

- The layout is right to left, in Hebrew. It fits phones, tablets and computers.
- Alert type and status are shown in words and icons, not only in color.

**Goes to:** S-12 Resident profile, S-14, and the start screen through "Demo".

## 11. Data and external interfaces

| Data | Use |
| --- | --- |
| Alert | Read: all fields. Written: status, acknowledgedAt, handledAt |
| Conversation | Read: residentId, startedAt |
| Resident | Read: id, names, room, consent |

Times are saved in UTC. No external service is used.

## 12. Platforms and device capabilities

Runs in Chrome. The Android version builds but is not confirmed to work yet. It needs local storage, and no permissions. An iPad version is
planned but not tested yet.

## 13. Non-functional requirements

| Area | Requirement |
| --- | --- |
| Performance | The board opens in under 1 second with 10 residents |
| Usability | An alert is taken and closed in 2 taps |
| Privacy | Conversation content is never shown, except the sentence in a distress alert |
| Reliability | Alerts and their statuses survive restarting the app |

## 14. Assumptions, constraints, dependencies and risks

**Depends on:** resident profile (feature 4), call a caregiver (3) and conversation (1).

| Risk or assumption | Response |
| --- | --- |
| **The board sees only its own device this sprint** | Stated in the README and the demo; a server is added in a later sprint |
| It is built last and depends on the others | Sample alerts and conversations in the tests, so work can start earlier |
| Anyone can choose the Staff role | Login and server checks are added before any real use |
| Staff don't look at the board | Notifications are added later |

## 15. Milestones and open questions

| Date | Milestone |
| --- | --- |
| 13.12 | PRD approved; resident list working |
| 14.12 | Alerts and their statuses connected |
| 15.12 | Tested, fixed and submitted |

**Open questions**

- Which devices do staff use?
- Should a conversation count as "talked today" if the resident said nothing?
