# PRD 1: Conversation screen

## 1. Project details and team members

| Item | Value |
| --- | --- |
| Project | Good Talk (שיחה טובה), a voice companion for nursing-home residents |
| Feature | 1. Conversation screen |
| **Student responsible** | **Amjad Falah** (specification and development) |
| Team | Amjad Falah, Adam Fraira |
| Course | Developing Smart Mobile Apps with AI, Kinneret College, 2026-27 |
| Lecturer | Khalid Zoabi |
| Sprint | Sprint 01, due 15.12.2026 |
| Version | 1.5, 15.12.2026 |
| Status | Built in Sprint 01 |
| Main PRD items | FR-6, FR-8 to FR-13, FR-20, FR-21; US-1, US-2, US-9; screen S-2 |

## 2. Product summary and vision

The resident taps a topic and has a short spoken conversation. The companion greets them by
name, asks simple questions, listens, and answers aloud with the same words in large text.

**Value:** someone to talk to at any hour, with nothing to type or learn.

**This sprint**, an AI model (Google Gemini) writes a reply to what the resident just said, and a
natural AI voice speaks it. Without the AI server, or when it can't answer, the companion uses
replies prepared in advance and the voice of the device, so a conversation never depends on it.
**Vision:** long-term memory, so that the companion remembers earlier conversations.

## 3. Problem and need

- Residents spend many hours with no one to talk to, and staff are busy with physical care.
- Typing, menus and small text exclude people with low digital literacy, poor vision or
  cognitive decline.
- People who repeat themselves often get impatient answers. The companion never does that.

## 4. Target audience and user types

| User | Needs | Can | Cannot |
| --- | --- | --- | --- |
| Resident | Slow, clear, warm speech and large text | Talk, say goodbye, call a caregiver | Type, change settings |
| Staff, coordinator | To know when a resident last talked | See the conversation's time on the staff board | Hear or read the conversation |

## 5. Existing solutions and differentiation

This is our own design assessment, not a market study.

| Alternative | What's missing for our residents | What we do |
| --- | --- | --- |
| General voice assistants | Built for short commands | The companion speaks first and keeps asking |
| AI chat apps | Many controls and long answers | One screen, at most 2 short sentences |
| TV and radio | They don't listen | The companion waits for an answer and responds |

## 6. Goals and success metrics

| Goal | Metric | Target |
| --- | --- | --- |
| Easy to start | Taps from the home screen to the greeting | 1 |
| Personal | Greetings that use the resident's name | 100% |
| Short replies | Prepared replies with at most 2 sentences and 1 question | 100% |
| Patient | Replies that mention repetition | 0 |
| Natural pace | Median time from end of speech to start of reply, over 10 tries | 3 seconds or less |

**Results on 14.12.2026:** the pace target is met without the AI, at 2.1 to 2.8 seconds (6
replies), but **not with it: 5.7 to 6.6 seconds** (3 replies). Deciding that a sentence has ended
takes 1.8 seconds, writing the reply about 2, and starting the voice about 2. Google's service was
busy at the time; earlier the same day the reply took about 1. The other targets are met.

## 7. Product scope and prioritization

| This sprint | Priority |
| --- | --- |
| Personal greeting for each of the four topics | Must |
| Listening, prepared replies, speaking aloud | Must |
| AI replies and a natural voice, with the prepared ones as a backup | Should |
| Large text of what the companion says | Must |
| Goodbye by button or by voice | Must |
| Gentle ending after silence | Should |
| A fitting answer to "Are you a person?" and "What's your name?" | Must |
| A yes/no question after three failed recognitions | Should |

**Later:** long-term memory, interrupting the companion, switching language
mid-conversation, adjustable speaking pace, summaries, and conversations in Russian.

**Out of scope:** typing.

## 8. Functional requirements

| ID | Requirement | Main PRD | Priority |
| --- | --- | --- | --- |
| CONV-1 | Tapping or saying a topic (feature 5) opens this screen, and the companion speaks first, using the preferred name. If it has just greeted the resident on the home screen, it goes straight to the topic without a second hello. | FR-6, FR-8 | Must |
| CONV-2 | The greeting uses one profile detail: place of origin or occupation for Journey to the past, a hobby for Topics of interest, a favorite topic for Free chat. Listening ear asks how the resident feels and uses no detail. | FR-8 | Must |
| CONV-3 | If the detail is missing, matches a topic to avoid or is blocked by the output filter (feature 2), the companion asks an open question instead. | FR-8 | Must |
| CONV-4 | When the companion finishes speaking, the app starts listening by itself. No button is needed. | FR-9 | Must |
| CONV-5 | Every recognized sentence goes through the safety check (feature 2) before any reply is chosen. | FR-16, FR-17 | Must |
| CONV-6 | Without an AI reply, a prepared one is chosen by words in the sentence, such as a greeting, the sea, family or music. If nothing matches, the companion gives a warm general reply that fits the topic. | FR-9 | Must |
| CONV-7 | Each reply has at most 2 short sentences and at most 1 question. | FR-11 | Must |
| CONV-8 | The companion's current sentence is shown in large text, with "Listening" or "Speaking". | FR-10 | Must |
| CONV-9 | A repeated question gets a full, warm answer, with no mention that it was asked before. | FR-12 | Must |
| CONV-10 | The companion never corrects the resident about time, place or people, and never brings up a relative. | FR-13 | Must |
| CONV-11 | Asked whether it is a person, the companion says warmly that it is a computer program. | Section 9 | Must |
| CONV-12 | The Goodbye button or a farewell phrase ends the conversation with a warm goodbye and returns home. | FR-21 | Must |
| CONV-13 | After 20 seconds of silence the companion prompts gently. After 2 prompts with no answer it says goodbye and returns home. | FR-20 | Should |
| CONV-14 | A conversation cannot start without valid consent. The code that starts conversations checks this, not only the screen. | FR-2 | Must |
| CONV-15 | The topic and start time are saved when the conversation starts, and the end time and reason when it ends. Nothing that was said is saved here. | NFR-5 | Must |
| CONV-16 | After 3 failed recognitions in a row, the companion asks a simple yes/no question. | Section 9 | Should |
| CONV-17 | An AI model writes the reply, using the conversation so far and the profile details the companion may mention. If there is no usable reply within 5 seconds, a prepared one is used. | FR-9 | Should |
| CONV-18 | The app checks every AI reply: at most 2 sentences and 1 question, the resident's language, no remark about repetition, no claim that help was called, and no topic to avoid. The output filter (feature 2) then checks it for advice. | FR-11, FR-12, FR-16, FR-22 | Must |
| CONV-19 | A natural AI voice speaks. If it isn't available, the voice of the device is used. Sentences about calling for help always use the voice of the device, so that they never wait for the AI. | FR-10, FR-18 | Should |
| CONV-20 | The greeting, the goodbye and the answers to "Are you a person?", "What's your name?" and questions about time or place are always prepared sentences. | FR-13 | Must |

## 9. User stories and use scenarios

| ID | User story | Acceptance criterion |
| --- | --- | --- |
| CONV-US-1 | As a resident, I want to start talking with one tap. | Given Miriam's home screen, when "Journey to the past" is tapped, then within 3 seconds the companion mentions Haifa, without a second hello if it has just greeted her by name on the home screen. |
| CONV-US-2 | As a resident, I want a patient answer when I ask again. | Given "What's your name?" was asked twice, when it is asked a third time, then the reply gives the name and has no phrase like "you already asked" or "as I said". |
| CONV-US-3 | As a resident, I want the companion to respond to what I say. | Given a conversation about the past, when the resident says "I loved the sea", then the reply is about the sea. |
| CONV-US-4 | As a resident who stopped talking, I want the conversation to end gently. | Given an open conversation, when two prompts in a row get no answer, then the companion says goodbye and the home screen appears. (CONV-13, Should) |
| CONV-US-5 | As an Arabic speaker, I want to talk in my language. | Given Samira's profile, when a conversation starts, then speech and text are in Arabic and the layout is right to left. |
| CONV-US-6 | As a coordinator, I want consent respected. | Given Yosef has no consent, when anything tries to start a conversation, then it is refused and no conversation is saved. |

**Main scenario**

1. The companion has just greeted Miriam on the home screen. She says or taps "Journey to the
   past".
2. The companion says: "I hear you're from Haifa. What did you love there?"
3. Miriam says: "I loved the sea."
4. The safety check returns OK.
5. The companion says: "The sea sounds lovely. What did you like doing there?"
6. Miriam says goodbye. The companion says goodbye and the home screen returns.

The lines are shown here in English. The app uses Hebrew and Arabic.

**Error states and edge cases**

| Situation | What happens |
| --- | --- |
| Speech not recognized | "Sorry, I didn't hear well. Could you say that again?" |
| No microphone permission, or the device has no speech recognition | The screen shows "Call a caregiver to turn on talking", and staff get a setup alert (CALL-12, feature 3) |
| Speech recognition stops working, for example with no internet | "I need a moment to rest, let's talk again soon", then home. "Call a caregiver" still works |
| No voice for the language on the device | The large text still appears, and the conversation continues |
| Several taps on a topic | Only one conversation opens |
| "What did you say?" | The companion says its last sentence again |
| "What day is it?" or "Where am I?" | The staff will be happy to answer, and the companion asks about something else. It never corrects the resident |
| The resident pauses in the middle of a sentence | After 1.8 seconds of quiet the sentence counts as finished |
| No AI server, no AI key, or the daily limit is reached | Prepared replies and the voice of the device. The conversation goes on |
| A call for help while the AI is still thinking | The caregiver screen opens, and that reply is never spoken |
| Distress detected | The caregiver screen opens (feature 3), and listening pauses until the resident returns |

## 10. Screens and user experience

![S-2 wireframe](img/s2-conversation.png)

**S-2 Conversation.** Two actions: Goodbye and Call a caregiver.

- The companion is a small robot that looks like an old table radio, so it is clearly a machine.
  Its pose and one word show whether it is listening, thinking or speaking. Its mouth moves only
  while the voice can be heard.
- What it says appears in a speech bubble that points at it.
- When the device is set to show less movement, the robot stands still.
- Text is at least 28 pt. Buttons are at least 2.5 cm, with an icon and a word.
- "Call a caregiver" is in the same place as on the home screen.
- Single taps only, with no scrolling.

**Goes to:** S-1 Home (goodbye, silence or error) and S-3 Caregiver called.

## 11. Data and external interfaces

| Data | Use |
| --- | --- |
| Resident | Read: names, address form, language, place of origin, occupation, hobbies, favorite topics, topics to avoid, consent |
| Conversation | Written: id, residentId, topic, startedAt, endedAt, endReason (goodbye, silence, distress, error) |

| Interface | Purpose |
| --- | --- |
| Speech recognition built into Chrome or Android, through the `speech_to_text` package | Speech to text |
| Voices built into the device, through the `flutter_tts` package | Text to speech, as a backup |
| A small Python server, `functions/server.py`, on the same computer | Holds the AI key, which is never in the app or in the repository |
| Google Gemini, called by that server | Writing the reply, and text to speech |

**What Google Gemini receives:** the resident's sentences and the companion's replies in this
conversation, the preferred name, the form of address, the topic, the place of origin,
occupation, hobbies and favorite topics, and the topics to avoid. It never receives the last
name, the room, the family or the birth year. Sentences that the word lists flag as distress or
as a question for staff are not sent either. **On the free plan, Google may use what it receives
to improve its products**, and people may read it.

Built-in recognition may send audio to its provider, such as Google. This is acceptable only
because the sprint uses made-up residents. The app itself never saves audio.

## 12. Platforms and device capabilities

| Capability | Needed for | Without it |
| --- | --- | --- |
| Microphone | Listening | No conversation; staff get a setup alert (CALL-12, Should) |
| Speaker and an installed voice | Speaking aloud | Large text only |
| Internet | Speech recognition in Chrome | The conversation ends gently |
| The AI server and a Gemini key | AI replies and the natural voice (in a browser on the same computer only) | Prepared replies and the voice of the device |

Runs in Chrome and on Android, where it was opened on a virtual phone only: the companion
spoke and the microphone opened, but nobody has talked to it there yet. On Android it uses the
prepared replies and the voice of the device. The iPad version is planned but can't be tested yet, because
the team has no Mac.

## 13. Non-functional requirements

| Area | Requirement |
| --- | --- |
| Performance | Median reply time of 3 seconds or less, measured on a development computer |
| Accessibility | Text at least 28 pt, contrast at least 7:1, speech slower than normal (0.8) |
| Privacy | No audio or conversation text is saved or logged by this feature. The server keeps the sound of the last 50 sentences in memory until it stops |
| Languages | Every sentence exists in Hebrew and Arabic, in feminine and masculine forms |

## 14. Assumptions, constraints, dependencies and risks

**Depends on:** resident profile (feature 4), home screen (5), safety check (2) and call a
caregiver (3).

| Risk or assumption | Response |
| --- | --- |
| Built-in recognition must be good enough in Hebrew and Arabic | Tested on 14.12.2026 in Chrome with three sentences in each language by one speaker, all correct. Older speakers are not tested yet |
| A computer may have no Hebrew or Arabic voice | Large text always appears |
| Prepared replies may not fit what was said | They are only the backup. They are warm and suit most sentences |
| **Google's free plan allows 10 spoken sentences a day for each voice model** | The server uses three models in turn, about 30 sentences a day. After that, the voice of the device is used |
| An AI reply may be unsuitable | Rules in the prompt, checks in the app, and a live test with difficult sentences (feature 2) |
| The companion hears its own voice | It listens only after it finishes speaking |
| Arabic lines contain mistakes | A fluent speaker reviews them |

## 15. Milestones and open questions

| Date | Milestone |
| --- | --- |
| 13.12 | PRD approved; speech tested in Hebrew and Arabic |
| 14.12 | Conversation works from greeting to goodbye, with AI replies and voice |
| 15.12 | Tested, fixed and submitted |

**Open questions**

- Does the companion need a name of its own? Until this is decided, it calls itself "Good
  Talk".
- Which Arabic dialect do the residents speak?
