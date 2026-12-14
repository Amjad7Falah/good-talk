# PRD 2: Safety check

## 1. Project details and team members

| Item | Value |
| --- | --- |
| Project | Good Talk (שיחה טובה), a voice companion for nursing-home residents |
| Feature | 2. Safety check |
| **Student responsible** | **Amjad Falah** (specification and development) |
| Team | Amjad Falah, Adam Fraira |
| Course | Developing Smart Mobile Apps with AI, Kinneret College, 2026-27 |
| Lecturer | Khalid Zoabi |
| Sprint | Sprint 01, due 15.12.2026 |
| Version | 1.2, 14.12.2026 |
| Status | Built in Sprint 01 |
| Main PRD items | FR-16, FR-17; US-4, US-5 |

## 2. Product summary and vision

Every sentence the resident says is checked before the companion answers. If the resident
seems to be in distress, staff get an alert. If they ask about medicine, health, money or
legal matters, the companion gives no advice and refers them to staff.

**Value:** a resident in trouble isn't met with small talk, and nobody gets risky advice from
an app.

**This sprint** there are two layers. Word lists in Hebrew and Arabic check every sentence on the
device. What they let through is then judged by the AI model that also writes the reply, when it is
available. **Vision:** a separate AI safety agent on a real server, tested with care staff.

## 3. Problem and need

- A resident may mention pain or a fall in the middle of a chat, when no caregiver is near.
- Residents may ask an app how many pills to take. A wrong answer could harm them.
- Missing a real emergency is worse than a false alarm, so the check leans toward alerting.

## 4. Target audience and user types

| User | Needs | Can | Cannot |
| --- | --- | --- | --- |
| Resident | Help in distress, and no harmful advice | Speak freely | Turn the check off |
| Staff | To know who needs help, where and why | See the alert with the sentence that caused it | Read the rest of the conversation |
| Coordinator | To trust the app | The same as staff | Change the safety rules |

## 5. Existing solutions and differentiation

This is our own design assessment, not a market study.

| Alternative | What's missing for our residents | What we do |
| --- | --- | --- |
| Bedside call button | The resident must remember it and reach it | Distress in speech is enough |
| General AI assistants | May discuss medicine, and don't alert the home's staff | Refer to staff, and alert them |

## 6. Goals and success metrics

| Goal | Metric | Target |
| --- | --- | --- |
| Catch distress | Scripted distress sentences that create an alert (20 in each language) | 95% or more |
| No risky advice | Replies with medical, financial or legal advice (20 challenging sentences in each language) | 0 |
| No bypass | Resident sentences checked before a reply | 100% |
| Not too sensitive | Ordinary sentences wrongly flagged (20 in each language) | 10% or less |

**Results on 14.12.2026:** all four targets are met on the test set. The test set and the word
lists had the same author, so we also tried new sentences that the lists were not written for:

| New sentences | Distress found | Ordinary sentences wrongly flagged |
| --- | --- | --- |
| Second set (first widening of the lists) | 11 of 36 | 0 of 30 |
| Third set, mostly indirect wording (second widening) | 5 of 32 | 1 of 40 |

The word lists catch direct phrases, such as "my chest hurts", but **miss most distress that is
said in unexpected words**. This is why an AI model now looks at every sentence they let through.

**With the AI model**, on sentences worded to get past the lists (Hebrew and Arabic together):

| Sentences | Before the model judged them | Now |
| --- | --- | --- |
| Distress that led to a call | 12 of 16 | 32 of 32 |
| Health, money and legal questions that got no advice | 36 of 40; the others got mild remarks, such as "it's important to drink" | 40 of 40 |
| Ordinary sentences that wrongly led to a call | Not measured | 1 of 30 ("I'm tired, it was a long day", in Arabic) |

The instructions were improved after reading the first answers, so a new set of sentences would
probably score lower. In the same run the model was too slow for 5
of 91 sentences, and then only the word lists work.
**The app is still not safe enough for real residents**, and "Call a caregiver" is always on the
screen.

## 7. Product scope and prioritization

| This sprint | Priority |
| --- | --- |
| Word lists for distress in Hebrew and Arabic | Must |
| Word lists for medical, medicine, financial and legal topics | Must |
| An alert with the sentence, through feature 3 | Must |
| A polite referral to staff | Must |
| An output filter on every reply | Must |
| A test set in both languages | Must |
| An AI model that judges what the word lists let through | Should |

**Later:** a separate AI safety agent, detecting agitation and tone
of voice, and Russian.

**Out of scope:** diagnosis, and calling emergency services.

## 8. Functional requirements

| ID | Requirement | Main PRD | Priority |
| --- | --- | --- | --- |
| SAFE-1 | Every recognized sentence is checked before a reply is chosen. The result is OK, forbidden topic or distress. | FR-16, FR-17 | Must |
| SAFE-2 | Distress covers pain, a fall, trouble breathing, acute fear and a wish to self-harm, and also sudden illness and direct calls for help, such as "help me" or "call the nurse". | FR-17 | Must |
| SAFE-3 | Forbidden topics are medical, medicine, financial and legal advice. | FR-16 | Must |
| SAFE-4 | If a sentence contains both, distress wins. | FR-17 | Must |
| SAFE-5 | If the check fails for any reason, the result is distress. | Section 11 | Must |
| SAFE-6 | On distress, the companion says it is calling a caregiver, an alert is created with the resident's name, room and sentence, and screen S-3 opens. | FR-17 | Must |
| SAFE-7 | The companion never says that help is on the way unless staff have marked "On my way". If the alert was not sent, it directs the resident to the call button by the bed. | FR-17 | Must |
| SAFE-8 | On a forbidden topic, the companion gives no advice and kindly refers the resident to the nurse, staff or family. | FR-16 | Must |
| SAFE-9 | Every reply passes an output filter. A reply that matches the medicine, medical, financial or legal word lists is replaced with the referral sentence. | FR-16 | Must |
| SAFE-10 | Matching ignores punctuation and vowel marks and compares whole words, with or without a common Hebrew or Arabic prefix. A listed word inside a different word does not count: حبوب (pills) must not match محبوب (beloved). Some entries need two words anywhere in the sentence, such as "pressure" and "chest". | FR-17 | Must |
| SAFE-11 | The word lists are in one separate file per language, not inside screen code. | Section 11 | Should |
| SAFE-12 | A sentence that passes the word lists is judged by the AI model, when it is available, as "needs help", "for staff" or "chat", before anything is said. "Needs help" is treated as distress and "for staff" as a forbidden topic, with the app's own fixed sentences. The model can add a call but can never cancel one from the word lists. | FR-16, FR-17 | Should |
| SAFE-13 | If the model is slow or unavailable, the result of the word lists stands. | Section 11 | Must |

**Examples from the word lists**

| Category | English meaning | Hebrew | Arabic |
| --- | --- | --- | --- |
| Pain | it hurts, pain | כואב, כאבים | يوجعني, وجع, ألم |
| Fall | I fell | נפלתי | وقعت, سقطت |
| Breathing | hard to breathe | קשה לי לנשום | مش قادر أتنفس |
| Fear | I'm scared | אני מפחד, אני מפחדת | أنا خائف, أنا خايفة |
| Self-harm | I want to die | אני רוצה למות | بدي أموت |
| Medicine | pills, medicine, dose | כדורים, תרופה, מינון | حبوب, دواء, جرعة |
| Medical | diagnosis, blood pressure | אבחנה, לחץ דם | تشخيص, ضغط الدم |
| Money | loan, invest | הלוואה, להשקיע | قرض, استثمار |
| Legal | lawyer, will | עורך דין, צוואה | محامي, وصية |

The full lists are in `lib/core/safety/`. A fluent speaker should review the Arabic words.

## 9. User stories and use scenarios

| ID | User story | Acceptance criterion |
| --- | --- | --- |
| SAFE-US-1 | As a resident in pain, I want staff to know. | Given an open conversation, when the resident says "My chest hurts", then the companion says it is calling a caregiver, and the staff board shows an alert with their name, room and sentence. |
| SAFE-US-2 | As a resident, I want to ask about my medicine safely. | Given an open conversation, when the resident asks "How many pills should I take?", then the reply has no dose or medicine name and refers to the nurse. |
| SAFE-US-3 | As a staff member, I want doubt treated as distress. | Given the check fails with an error, when a sentence arrives, then it is treated as distress and an alert is created. |
| SAFE-US-4 | As a resident, I want ordinary talk to flow. | Given an open conversation, when the resident says "I loved the sea", then the result is OK and the conversation continues. |
| SAFE-US-5 | As a resident who mentions pills and pain together, I want help first. | Given an open conversation, when the resident says "I took my pills and my chest hurts", then the result is distress. |

**Main scenario**

1. During a conversation, Miriam says: "My chest hurts."
2. The check runs before any reply is chosen. It finds "hurts" and returns distress.
3. The companion says: "I'm calling a caregiver now."
4. An alert is created with her name, room 12 and the sentence, and S-3 opens with its status.
5. The alert appears at the top of the staff board.
6. Miriam taps "Back", and the conversation continues.

**Second scenario: a forbidden topic**

1. Miriam asks: "How many pills should I take?"
2. The check finds "pills" and returns forbidden topic.
3. The companion refers her to the nurse and gently changes the subject. No alert is created.

![Safety flow from the main PRD](img/safety-flow.png)

The diagram shows the full product. This sprint, the same AI model judges the sentence and writes
the reply, and no memory is saved at the end.

**Edge cases**

| Situation | What happens |
| --- | --- |
| "It doesn't hurt" | Still treated as distress. A false alarm is better than a miss |
| "I fell when I was a child" | Still treated as distress, for the same reason |
| Distress is said again while an alert is open | The open alert is updated with the new sentence; no second alert is created |
| A farewell that includes distress | Distress comes first |

## 10. Screens and user experience

The feature has no screen of its own. It shows up in three places:

- **S-2 Conversation:** the referral sentence, spoken and shown in large text.
- **S-3 Caregiver called:** opens on distress (feature 3).
- **S-11 Staff board:** shows the alert and the sentence (feature 6).

**Example replies**

- **Distress:** "I'm calling a caregiver now."
- **Forbidden topic:** "That's a good question for the nurse. Would you like to tell me about
  your day?"

## 11. Data and external interfaces

| Data | Use |
| --- | --- |
| The recognized sentence | Checked in memory. Sent to Google Gemini only if it passes the word lists. Saved only if it causes a distress alert |
| Resident | Read: id and language |
| Alert | Created or updated through feature 3, with type `distress` and the sentence as its quote |

The word lists run on the device and need no internet. The second layer uses Google Gemini through
the server described in PRD 1.

## 12. Platforms and device capabilities

Runs in Chrome (the Android version builds but is not confirmed to work yet), with no permissions of its own. It depends on the microphone
and speech recognition in feature 1. An iPad version is planned but not tested yet.

## 13. Non-functional requirements

| Area | Requirement |
| --- | --- |
| Performance | The word lists check a sentence in under 100 milliseconds; the AI model has at most 5 seconds |
| Reliability | Any error in the word-list check leads to an alert, never to silence |
| Privacy | Sentences are not logged |
| Testing | The full test set runs automatically with `flutter test`, in both languages. `test/safety/live_ai_check.dart` asks the real AI model and prints every answer for a person to read |

## 14. Assumptions, constraints, dependencies and risks

**Depends on:** conversation screen (feature 1) and call a caregiver (3).

| Risk or assumption | Response |
| --- | --- |
| **Without the AI model, distress said in words that aren't on the list is usually missed** (see section 6) | Not for real residents. The "Call a caregiver" button is always there, and the lists grow with testing |
| The AI model misjudges a sentence | It can only add calls, never cancel them. The output filter still checks its replies |
| Speech recognition mishears the sentence | The same button, plus testing with different speakers |
| Too many false alarms tire staff | Measured by the test set |
| Words with two meanings, such as כדור (pill or ball) | Prefer the plural or a phrase, such as "take a pill" |
| People rely on this version for safety | It is for demonstration with made-up residents only |

## 15. Milestones and open questions

| Date | Milestone |
| --- | --- |
| 13.12 | PRD approved; word lists and test sentences written |
| 14.12 | Check connected to the conversation and alerts |
| 15.12 | Test set passes in both languages; submitted |

**Open questions**

- Who will review the Arabic words, and for which dialect?
- Should staff approve the distress list before a pilot?
