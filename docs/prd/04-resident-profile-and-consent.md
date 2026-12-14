# PRD 4: Resident profile and consent

## 1. Project details and team members

| Item | Value |
| --- | --- |
| Project | Good Talk (שיחה טובה), a voice companion for nursing-home residents |
| Feature | 4. Resident profile and consent |
| **Student responsible** | **Adam Fraira** (specification and development) |
| Team | Amjad Falah, Adam Fraira |
| Course | Developing Smart Mobile Apps with AI, Kinneret College, 2026-27 |
| Lecturer | Khalid Zoabi |
| Sprint | Sprint 01, due 15.12.2026 |
| Version | 1.1, 14.12.2026 |
| Status | Built in Sprint 01 |
| Main PRD items | FR-1, FR-2; US-8; screen S-12 |

## 2. Product summary and vision

The coordinator creates a profile for each resident: name, language, room, life story, and
documented consent. The companion uses it to make conversations personal.

**Value:** the first conversation already feels personal, and nobody talks to the companion
without consent.

**This sprint** profiles are saved on the device. **Vision:** they are kept on a secure server,
where families can add memories and photos with the coordinator's approval.

## 3. Problem and need

- A companion that knows nothing about a person can only make small talk.
- Residents may not be able to enter their own details, so someone who knows them must do it.
- This is a vulnerable population. Consent from the resident or their legal guardian must be
  recorded first.

## 4. Target audience and user types

| User | Needs | Can | Cannot |
| --- | --- | --- | --- |
| Coordinator | A short, clear form | Create and edit profiles, record and withdraw consent | Start conversations for a resident without consent |
| Staff | Basic details of a resident | View a profile | Edit a profile or consent |
| Resident | To be addressed correctly | Benefit from the profile | See or edit it |

There is no login this sprint. The role is chosen on the start screen for demonstration, and
this is not a security measure.

## 5. Existing solutions and differentiation

This is our own design assessment, not a market study.

| Alternative | What's missing for our residents | What we do |
| --- | --- | --- |
| Paper files | The companion can't use them | A digital profile that shapes the conversation |
| General AI assistants | The user has to tell them everything | Staff enter the life story in advance |

## 6. Goals and success metrics

| Goal | Metric | Target |
| --- | --- | --- |
| Quick to fill in | Time to create a basic profile | 15 minutes or less |
| Consent respected | Conversations started without valid consent | 0 |
| Reliable | Saved fields that are unchanged after restarting the app | 100% |

## 7. Product scope and prioritization

| This sprint | Priority |
| --- | --- |
| Create, view and edit a profile | Must |
| Check required fields | Must |
| Record and withdraw consent | Must |
| Block conversations without valid consent | Must |
| Local storage with three made-up residents, and a reset | Must |
| Family members | Should |

**Later:** secure login and roles, pairing a device, attaching the signed form, photos,
deleting a resident's data with an audit record, and Russian.

**Out of scope:** medical information and ID numbers.

## 8. Functional requirements

| ID | Requirement | Main PRD | Priority |
| --- | --- | --- | --- |
| PROF-1 | The coordinator creates a profile with the fields listed below. | FR-1 | Must |
| PROF-2 | First name, last name, form of address, language and room are required. The form says clearly what is missing. | FR-1 | Must |
| PROF-3 | The coordinator edits an existing profile. Changes apply from the next conversation. | FR-1 | Must |
| PROF-4 | With no preferred name, the companion uses the first name. | Section 9 | Must |
| PROF-5 | The coordinator records consent: who signed, their relationship to the resident, the date and who recorded it. | FR-2 | Must |
| PROF-6 | A profile can be saved without consent, but no conversation can start. The code that starts conversations checks this, not only the screen. | FR-2 | Must |
| PROF-7 | The coordinator can withdraw consent. From then on, no new conversation can start. | FR-2 | Must |
| PROF-8 | In the Staff role, a profile opens for viewing only. | Section 4 | Must |
| PROF-9 | Profiles stay on the device after a restart. | FR-1 | Must |
| PROF-10 | The app starts with three made-up residents, and the start screen can reset the data. | Sprint need | Must |
| PROF-11 | Leaving a form with unsaved changes asks for confirmation. | Usability | Should |

**Profile fields**

| Field | Required | Rules | Used for |
| --- | --- | --- | --- |
| First name, last name | Yes | Up to 40 characters each | Staff screens and alerts |
| Preferred name | No | Up to 40 characters | Everything the companion says |
| Form of address | Yes | Feminine or masculine | Hebrew and Arabic sentences, which differ by gender |
| Language | Yes | Hebrew or Arabic | Speech, text and layout |
| Room | Yes | Up to 10 characters | Alerts |
| Birth year | No | A year from 1900 to the current year | Background for staff |
| Place of origin, occupation | No | Up to 60 characters each | Journey to the past |
| Hobbies | No | Up to 10 | Topics of interest |
| Favorite topics | No | Up to 10 | Free chat |
| Topics to avoid | No | Up to 10 | Details the companion must not mention |
| Family members | No | Name, relationship, living or not | Staff only this sprint |

"Form of address" is not in the main PRD. We added it because Hebrew and Arabic need it.

## 9. User stories and use scenarios

| ID | User story | Acceptance criterion |
| --- | --- | --- |
| PROF-US-1 | As a coordinator, I want to add a resident so that they can start talking. | Given all required fields and consent are filled in, when the profile is saved, then the resident appears on the staff board and can start a conversation. |
| PROF-US-2 | As a coordinator, I want to know what's missing. | Given the room is empty, when Save is tapped, then nothing is saved and the room field shows what is needed. |
| PROF-US-3 | As a coordinator, I want to save now and get consent later. | Given a profile without consent, when it is saved, then it is marked "No consent" and no conversation can start. |
| PROF-US-4 | As a resident, I want my decision respected. | Given a resident with consent, when the coordinator withdraws it, then the next attempt to start a conversation is refused. |
| PROF-US-5 | As a staff member, I want to see details without changing them by mistake. | Given the Staff role, when a profile is opened, then there are no edit or consent controls. |
| PROF-US-6 | As a coordinator, I want nothing to get lost. | Given a saved profile, when the app is closed and reopened, then all its fields are unchanged. |

**Main scenario**

1. The coordinator opens their board and taps "Add resident".
2. They fill in the required fields and the life story.
3. They record the signed consent.
4. They tap Save, and the resident appears on the board.
5. On the resident's device, the resident is chosen and their home screen opens.

**Edge cases**

| Situation | What happens |
| --- | --- |
| Two residents have the same name | Allowed. The room number tells them apart |
| Consent date in the future | Not accepted |
| Saving fails | The form stays open with its contents and shows an error |
| Consent is withdrawn during a conversation | The current conversation can end normally, and no new one can start |

## 10. Screens and user experience

![S-12 wireframe](img/s12-profile.png)

**S-12 Resident profile**, for the coordinator and staff. One scrolling page in four parts:

| Part | Contents |
| --- | --- |
| Basic details | Names, form of address, language, room, birth year |
| Life story | Place of origin, occupation, hobbies, favorite topics, topics to avoid |
| Family | Name, relationship, living or not |
| Consent | Status, who signed, relationship, date, recorded by, Withdraw |

- The layout is right to left, in Hebrew.
- Required fields are marked, and errors appear next to the field.
- The consent status is always written in words, not only in color.

**Goes to:** S-11 Staff board.

## 11. Data and external interfaces

| Entity | Fields |
| --- | --- |
| Resident | id, firstName, lastName, preferredName, addressForm, language, room, birthYear, placeOfOrigin, occupation, hobbies, favoriteTopics, topicsToAvoid, family, consent |
| Consent | signedBy, relationship, signedOn, recordedBy, withdrawnAt |

Data is saved on the device with the `shared_preferences` package. No external service is used.
This feature also builds the storage that the other features share.

**Privacy:** local storage is not encrypted or protected by a login. That is why this sprint
uses made-up residents only.

## 12. Platforms and device capabilities

Runs in Chrome (the Android version builds but is not confirmed to work yet), on a phone, tablet or computer screen. It needs local storage,
and no permissions. Browser data is kept for each browser separately. An iPad version is planned
but not tested yet.

## 13. Non-functional requirements

| Area | Requirement |
| --- | --- |
| Usability | A basic profile can be created in 15 minutes or less |
| Reliability | Data survives closing and reopening the app |
| Privacy | No ID numbers or medical information. Profile details are not logged |
| Maintainability | Screens use the storage through one interface, so a server can replace it later |

## 14. Assumptions, constraints, dependencies and risks

**Depends on:** nothing. **Used by:** every other feature, so it is built first.

| Risk or assumption | Response |
| --- | --- |
| Other features wait for this one | Agree on the data fields first; others start with the sample residents |
| Someone enters real personal details | A notice on the start screen says to use made-up data only |
| **[Assumption]** The coordinator has the signed form | Attaching the form is added later |
| Roles can be chosen by anyone | Login and server checks are added before any real use |

## 15. Milestones and open questions

| Date | Milestone |
| --- | --- |
| 13.12 | PRD approved; data model, storage and sample residents ready |
| 14.12 | Form and consent working |
| 15.12 | Tested, fixed and submitted |

**Open questions**

- Who is the coordinator at the home, and is this the right set of fields?
- What must the consent form include? To check with the lecturer or a legal advisor.
