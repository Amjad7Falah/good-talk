# PRD 3: Call a caregiver

## 1. Project details and team members

| Item | Value |
| --- | --- |
| Project | Good Talk (שיחה טובה), a voice companion for nursing-home residents |
| Feature | 3. Call a caregiver |
| **Student responsible** | **Amjad Falah** (specification and development) |
| Team | Amjad Falah, Adam Fraira |
| Course | Developing Smart Mobile Apps with AI, Kinneret College, 2026-27 |
| Lecturer | Khalid Zoabi |
| Sprint | Sprint 01, due 15.12.2026 |
| Version | 1.1, 14.12.2026 |
| Status | Built in Sprint 01 |
| Main PRD items | FR-17, FR-18; US-12; screen S-3 |

## 2. Product summary and vision

A large "Call a caregiver" button is always in the same place. One tap creates one alert for
staff, and the resident sees and hears what is really happening with it.

**Value:** asking for help takes one tap, and the app never promises help that isn't coming.

**This sprint** the alert appears on the staff board of the same device. **Vision:** it reaches
every staff phone within 60 seconds, and goes to the whole shift if no one opens it.

## 3. Problem and need

- A resident may need help when no one is in the room.
- Someone with memory impairment may tap again and again. Staff shouldn't get ten alerts.
- A false "help is coming" is dangerous, because the resident stops looking for other help.

## 4. Target audience and user types

| User | Needs | Can | Cannot |
| --- | --- | --- | --- |
| Resident | Simple, certain help | Call from the home and conversation screens, and see the status | Cancel or delete an alert |
| Staff, coordinator | One clear alert for each event | Answer it on the staff board (feature 6) | Delete an alert |

## 5. Existing solutions and differentiation

This is our own design assessment, not a market study.

| Alternative | What's missing for our residents | What we do |
| --- | --- | --- |
| Bedside call button | Often gives no sign that someone has answered | Shows the real status |
| Phone call | Needs a number and several steps | One tap |

The feature does not replace the home's own call system.

## 6. Goals and success metrics

| Goal | Metric | Target |
| --- | --- | --- |
| Simple | Taps needed to call | 1 |
| No duplicates | Alerts created by 10 quick taps | 1 |
| Honest | Tested cases where the screen matches the saved status | 100% |
| Fast | Time from the tap to the alert being on the staff board | 2 seconds or less |

## 7. Product scope and prioritization

| This sprint | Priority |
| --- | --- |
| The button on the home and conversation screens | Must |
| One open help alert per resident | Must |
| Screen S-3 with the real status | Must |
| Directing the resident to the bedside button if the alert isn't saved | Must |
| Retrying until the alert is saved | Must |
| A separate setup alert when the microphone is off | Should |

**Later:** push notifications to other devices, sending again to the whole shift after 3
minutes, and a queue for calls made without a connection to the server.

**Out of scope:** calling emergency services or family.

## 8. Functional requirements

| ID | Requirement | Main PRD | Priority |
| --- | --- | --- | --- |
| CALL-1 | "Call a caregiver" appears in the same place on S-1 and S-2. | FR-18 | Must |
| CALL-2 | One tap creates an alert with the resident and the time, and opens S-3. | FR-18 | Must |
| CALL-3 | An alert starts as `Pending` and becomes `Sent` only after it is confirmed as saved. | FR-17 | Must |
| CALL-4 | While the alert is `Pending`, S-3 says the call hasn't gone through and asks the resident to press the call button by the bed. | FR-17, NFR-11 | Must |
| CALL-5 | If saving fails, the app retries every 15 seconds without creating another alert. | NFR-11 | Must |
| CALL-6 | S-3 says a caregiver is on the way only when the status is `Acknowledged`. | FR-17 | Must |
| CALL-7 | A resident has at most one open help alert. Tapping again opens S-3 with the current status. After the alert is `Handled`, a new tap creates a new one. | Section 9 | Must |
| CALL-8 | A distress alert from feature 2 uses the same path. If a help alert is already open, it becomes a distress alert with the newest sentence. | FR-17 | Must |
| CALL-9 | The status is shown in large text and read aloud. | FR-17 | Must |
| CALL-10 | "Back" returns to the previous screen. After 60 seconds without a tap, S-3 returns home and any open conversation ends; the alert stays open. | Section 10 | Must |
| CALL-11 | The button works when speech recognition and the voice don't. | NFR-8 | Must |
| CALL-12 | If the microphone is unavailable, one setup alert is created for staff. It never blocks or replaces a help alert. | Section 9 | Should |

## 9. User stories and use scenarios

| ID | User story | Acceptance criterion |
| --- | --- | --- |
| CALL-US-1 | As a resident, I want help with one tap. | Given the home screen, when "Call a caregiver" is tapped, then S-3 opens, and the staff board shows one alert with the resident's name and room. |
| CALL-US-2 | As a staff member, I want one alert for each event. | Given no open alert, when the button is tapped 10 times quickly, then exactly one alert exists. |
| CALL-US-3 | As a resident, I want the truth about my call. | Given the alert can't be saved, when the button is tapped, then S-3 says the call hasn't gone through, directs the resident to the bedside button and doesn't say help is coming. |
| CALL-US-4 | As a resident, I want to know when someone is coming. | Given a `Sent` alert, when staff mark "On my way" and the resident's S-3 is opened, then it says a caregiver is on the way. |
| CALL-US-5 | As a resident in the middle of a chat, I want to call and then go on. | Given a conversation, when the button is tapped and then "Back", then the conversation continues. |
| CALL-US-6 | As a resident, I want to call again later. | Given a `Handled` alert, when the button is tapped, then a new alert is created. |

**Main scenario**

1. Miriam taps "Call a caregiver".
2. The alert is saved, and S-3 says: "Your call is on the staff's list."
3. On the staff board, a caregiver taps "On my way".
4. Back on Miriam's home screen, tapping "Call a caregiver" again opens S-3, which says: "A
   caregiver is on the way to you."
5. After the visit, the caregiver taps "Handled".

This sprint, both sides run on one device, so the demo switches between them from the start
screen.

**Edge cases**

| Situation | What happens |
| --- | --- |
| Many quick taps | One alert, and S-3 opens once |
| The alert can't be saved | It stays `Pending`, S-3 points to the bedside button, and the app keeps trying |
| A call while a help alert is open | No new alert. S-3 shows the current status |
| Distress is said after the button was tapped | The same alert becomes a distress alert with the sentence |
| The resident has no consent | The button works as usual. Only conversations need consent |
| The app is closed while an alert is open | A saved alert is still open when the app returns |
| The device has no sound | The status is still shown in large text |

## 10. Screens and user experience

![Resident screens](img/resident-flow.png)

The diagram shows the full product. S-4 and S-5 are not part of this sprint.

**S-3 Caregiver called**

| Status | What the resident sees and hears |
| --- | --- |
| `Pending` | "The call hasn't gone through yet. Please press the call button next to your bed." |
| `Sent` | "Your call is on the staff's list." |
| `Acknowledged` | "A caregiver is on the way to you." |

- One action: Back.
- Each status has its own icon and words, so color is never the only sign.
- Text is at least 28 pt, and the button is at least 2.5 cm.

## 11. Data and external interfaces

| Alert field | Content |
| --- | --- |
| id | Created once for each event. Retries reuse it, which prevents duplicates |
| residentId | Who called. The name and room are read from the profile |
| type | `button`, `distress` or `setup` |
| quote | The sentence, for distress only |
| status | `Pending`, `Sent`, `Acknowledged` or `Handled` |
| createdAt, acknowledgedAt, handledAt | Saved in UTC, shown in Israel time |

No external service is used this sprint.

## 12. Platforms and device capabilities

Runs in Chrome. The Android version builds but is not confirmed to work yet. It needs local storage, and no permissions. The speaker is used
if it is available. An iPad version is planned but not tested yet.

## 13. Non-functional requirements

| Area | Requirement |
| --- | --- |
| Reliability | Works with no internet, microphone or voice. A saved alert survives restarting the app |
| Performance | S-3 opens in under 1 second |
| Accessibility | Contrast at least 7:1, single tap only |
| Privacy | The resident's screen doesn't repeat the sentence that caused the alert |

## 14. Assumptions, constraints, dependencies and risks

**Depends on:** resident profile and storage (feature 4). **Used by:** features 1, 2, 5 and 6.

| Risk or assumption | Response |
| --- | --- |
| **This sprint, "Sent" doesn't reach another device** | Stated in the README and the demo; not for real residents; a server is added in a later sprint |
| **[Assumption]** Each bed has a physical call button | To be confirmed with the home before a pilot |
| Staff don't notice the alert | Alerts come first on the staff board; notifications are added later |

## 15. Milestones and open questions

| Date | Milestone |
| --- | --- |
| 13.12 | PRD approved; alert logic and its tests written |
| 14.12 | Button and S-3 working, and connected to the staff board |
| 15.12 | Tested, fixed and submitted |

**Open questions**

- What physical call system does the home use?
- Who should get the alert first: one caregiver or the whole shift?
