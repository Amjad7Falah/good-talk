# PRD 5: Resident home screen

## 1. Project details and team members

| Item | Value |
| --- | --- |
| Project | Good Talk (שיחה טובה), a voice companion for nursing-home residents |
| Feature | 5. Resident home screen |
| **Student responsible** | **Adam Fraira** (specification and development) |
| Team | Amjad Falah, Adam Fraira |
| Course | Developing Smart Mobile Apps with AI, Kinneret College, 2026-27 |
| Lecturer | Khalid Zoabi |
| Sprint | Sprint 01, due 15.12.2026 |
| Version | 1.4, 15.12.2026 |
| Status | Built in Sprint 01 |
| Main PRD items | FR-5, FR-6, FR-32; US-1; screen S-1 |

## 2. Product summary and vision

The one screen the resident always comes back to. The companion greets them by name, asks what
they would like to talk about, and listens. They can say a topic or tap one of four, and a "Call a
caregiver" button is always there.

**Value:** a resident with no digital experience can start talking with one tap, or without any.

**This sprint** the resident is chosen on a start screen. **Vision:** each iPad is paired with
one resident and opens straight on this screen.

## 3. Problem and need

- Crowded screens, small text and menus put off older adults with little digital experience.
- Residents with memory impairment can't be expected to remember steps. The screen must
  explain itself each time.
- Many residents have poor vision or hearing, so text must be large and the voice loud.

## 4. Target audience and user types

| User | Needs | Can | Cannot |
| --- | --- | --- | --- |
| Resident | A familiar, calm, simple screen | Choose a topic, call a caregiver | Open settings, or see other residents |
| Staff, coordinator | To set up the device | Choose the resident on the start screen | Use this screen to manage data |

## 5. Existing solutions and differentiation

This is our own design assessment, not a market study.

| Alternative | What's missing for our residents | What we do |
| --- | --- | --- |
| A regular tablet home screen | Many small icons and hidden gestures | Five large buttons, single tap only |
| Voice assistants | The resident must remember what to say | The companion asks first, and the choices are always visible |

## 6. Goals and success metrics

| Goal | Metric | Target |
| --- | --- | --- |
| Simple | Actions visible on the screen | 7 or fewer |
| Easy to start | Taps to start a conversation | 1 |
| Readable | Text size and contrast | At least 28 pt and 7:1 |
| Easy to press | Button height on the tested screens | At least 2.5 cm |

A test with older adults comes later, after consent and approvals.

## 7. Product scope and prioritization

| This sprint | Priority |
| --- | --- |
| Greeting by name and time of day | Must |
| A spoken welcome, and choosing a topic by voice | Should |
| Four topic buttons | Must |
| "Call a caregiver" button | Must |
| A calm message when there is no consent | Must |
| Hebrew and Arabic | Must |
| Start screen for choosing a resident or staff role | Must |

**Later:** pairing a device, locking the app (kiosk mode), the
"paused" screen, and Russian.

**Out of scope:** settings and menus for the resident.

## 8. Functional requirements

| ID | Requirement | Main PRD | Priority |
| --- | --- | --- | --- |
| HOME-1 | The screen greets the resident by preferred name, according to the time of day in Israel. | FR-5 | Must |
| HOME-2 | It shows four topics: Journey to the past, Topics of interest, Listening ear and Free chat. Each has an icon and words. | FR-5 | Must |
| HOME-3 | One tap on a topic opens the conversation on that topic (feature 1). | FR-6 | Must |
| HOME-4 | More taps while a conversation is opening are ignored. | Section 9 | Must |
| HOME-5 | "Call a caregiver" is always visible and opens S-3 (feature 3). | FR-5, FR-18 | Must |
| HOME-6 | The companion always speaks at full volume. The tablet's own volume buttons change how loud it is. | FR-32 | Must |
| HOME-7 | Removed on 15.12.2026: the app no longer has a volume of its own. | FR-32 | - |
| HOME-8 | Without valid consent, a calm message replaces the topics: "The companion isn't ready yet. A caregiver can help." "Call a caregiver" still works. | FR-2 | Must |
| HOME-9 | Text and layout follow the resident's language, right to left. | FR-22 | Must |
| HOME-10 | Everything works with a single tap and without scrolling. | NFR-7 | Must |
| HOME-11 | A start screen offers Resident's device, Staff and Coordinator. Resident's device leads to a choice of resident. | Sprint need | Must |
| HOME-12 | A small "Demo" control leads back to the start screen. It is clearly separate from the resident's design. | Sprint need | Must |
| HOME-13 | When the screen opens, the companion greets the resident aloud and asks one question: what they would like to talk about. Then it listens for up to 20 seconds. Coming back from a conversation or a call doesn't repeat it. | FR-8 | Should |
| HOME-14 | A spoken topic opens that conversation. A short answer such as "fine, thank you" gets the topics read out. "Not now" is accepted. Any other sentence opens a free chat that answers it. | FR-6, FR-9 | Should |
| HOME-15 | The first conversation within 10 minutes of the welcome goes on without a second hello, whether the topic was said or tapped. | FR-8 | Should |
| HOME-16 | After a silence the companion stays quiet and stops listening. A touch on it starts the welcome again. | FR-20 | Should |
| HOME-17 | A tap on a topic, "Call a caregiver" or "Demo" stops the welcome and the listening at once. | FR-18 | Must |
| HOME-18 | Every sentence heard here goes through the safety check (feature 2) first. Distress raises an alert and opens S-3. Without consent the companion neither speaks nor listens. | FR-2, FR-16, FR-17 | Must |

## 9. User stories and use scenarios

| ID | User story | Acceptance criterion |
| --- | --- | --- |
| HOME-US-1 | As a resident, I want to be greeted by name. | Given it is 09:00 in Israel, when Miriam's home screen opens, then it says "Good morning, Miriam" in Hebrew. |
| HOME-US-2 | As a resident, I want to start talking with one tap. | Given the home screen, when "Free chat" is tapped, then the conversation screen opens on that topic. |
| HOME-US-3 | As a resident who taps several times, I don't want confusion. | Given the home screen, when a topic is tapped 5 times quickly, then exactly one conversation opens. |
| HOME-US-4 | As a resident with poor hearing, I want it louder. | Given the home screen, when the tablet's volume button is pressed, then the companion's next sentence is louder. |
| HOME-US-5 | As an Arabic speaker, I want my language. | Given Samira's profile, when the home screen opens, then all text is in Arabic, right to left. |
| HOME-US-6 | As a resident without consent on file, I still want to be able to call for help. | Given Yosef's home screen, then there are no topic buttons, and "Call a caregiver" works. |
| HOME-US-7 | As a resident who finds buttons difficult, I want to say what I'd like to talk about. | Given the companion asked what to talk about, when Miriam says "I want to talk about the journey to the past", then that conversation opens and goes on without another hello. |
| HOME-US-8 | As a resident who feels unwell, I want to be heard here too. | Given the companion is listening on the home screen, when Miriam says "my chest hurts", then staff get an alert and S-3 opens. |

**Main scenario**

1. On the start screen, the presenter taps "Resident's device" and chooses Miriam.
2. The companion says "Good morning, Miriam" and asks what she would like to talk about.
3. Miriam says a topic, or taps one, and the conversation opens.
4. When it ends, the home screen returns.

**Edge cases**

| Situation | What happens |
| --- | --- |
| No preferred name | The first name is used |
| Nobody answers | The companion stays quiet until it is touched |
| "Not about the past", or two topics in one sentence | No topic is guessed. A free chat answers the sentence |
| The microphone is missing | The companion greets, and the topics can be tapped. The conversation screen reports the problem |
| A very long name | The text wraps to two lines, and the buttons stay in place |
| The tablet's volume is at zero | The sentence is still shown in large text. Staff check the tablet's volume during setup |
| An alert is already open | "Call a caregiver" shows its current status |

**Greeting by time:** 05:00 to 11:59 good morning, 12:00 to 16:59 good afternoon, 17:00 to
20:59 good evening, and 21:00 to 04:59 "Hello".

## 10. Screens and user experience

![S-1 wireframe](img/s1-home.png)

**S-1 Home.** Six actions: four topics, Call a caregiver, and a touch on the companion while it
is quiet. The small
"Demo" control is not counted, because it is only for this sprint and is removed before any real
use.

- Text is at least 28 pt, with contrast of at least 7:1.
- Buttons are at least 2.5 cm, each with a picture and words. They look like the keys of an old
  radio and sink when pressed.
- The companion, a small robot, stands in the middle, above the greeting and the buttons. Behind
  it, a window shows the time of day.
- One word under the companion says "Speaking" or "Listening". While it is quiet, it says "Touch me
  and we'll talk".
- "Call a caregiver" is red, and in the same place on S-1 and S-2.
- It is designed for a tablet, 10.2 to 13 inches, in both orientations.

**Start screen (demo only).** Three large buttons, a "Reset demo data" button, and a notice:
"Demo version. Use made-up details only."

**Goes to:** S-2 Conversation, S-3 Caregiver called, and the start screen through "Demo".

## 11. Data and external interfaces

| Data | Use |
| --- | --- |
| Resident | Read: names, address form, language, consent |

The welcome uses the same speech recognition and voice as the conversation (feature 1). What the
resident says here isn't saved, except as the quote of a distress alert.

## 12. Platforms and device capabilities

Runs in Chrome and on Android (opened on a virtual phone only), and asks for the microphone. Browsers can't know a screen's
exact physical size, so button size is checked by measuring on the test devices. An iPad version
is planned but not tested yet.

Kiosk mode is not included, so in this version the app can be closed.

## 13. Non-functional requirements

| Area | Requirement |
| --- | --- |
| Performance | The home screen opens within 1 second of choosing a resident |
| Accessibility | Text, contrast and button sizes as in section 6; right-to-left layout |
| Reliability | Topics and "Call a caregiver" work by tap without internet, microphone or voice |
| Languages | All text comes from the translation files, with nothing written directly in the code |

## 14. Assumptions, constraints, dependencies and risks

**Depends on:** resident profile (feature 4). **Opens:** conversation (1) and call a caregiver
(3).

| Risk or assumption | Response |
| --- | --- |
| Five large buttons don't fit on a small screen | Designed for tablets. The demo uses a tablet-sized window |
| The "Demo" control confuses a resident | It is removed before any real use |
| A television or another person is heard as the resident | It listens only after the welcome or a touch, and stops after 20 seconds |
| Arabic text contains mistakes | A fluent speaker reviews it |

## 15. Milestones and open questions

| Date | Milestone |
| --- | --- |
| 13.12 | PRD approved; start screen and home screen layout ready |
| 14.12 | Topics and call button connected |
| 15.12 | Tested, fixed and submitted |

**Open questions**

- Are these four topic names clear to residents? To check with staff.
- Should the home screen show the date and time, as some residents may lose track of them?
