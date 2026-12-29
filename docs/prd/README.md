# Sprint 01: feature PRDs

**Project:** Good Talk (שיחה טובה) · **Team:** Amjad Falah, Adam Fraira · **Due:** 15.12.2026

## Features and responsibilities

| # | Feature | Responsible for specification and development | Main PRD items |
| --- | --- | --- | --- |
| 1 | [Conversation screen](01-conversation-screen.md) | Amjad Falah | FR-6, FR-8 to FR-13, FR-20, FR-21 |
| 2 | [Safety check](02-safety-check.md) | Amjad Falah | FR-16, FR-17 |
| 3 | [Call a caregiver](03-call-a-caregiver.md) | Amjad Falah | FR-17, FR-18 |
| 4 | [Resident profile and consent](04-resident-profile-and-consent.md) | Adam Fraira | FR-1, FR-2 |
| 5 | [Resident home screen](05-resident-home-screen.md) | Adam Fraira | FR-5, FR-6, FR-32 |
| 6 | [Staff board](06-staff-board.md) | Adam Fraira | FR-19, FR-23 |
| 7 | [Staff sign-in and roles](07-staff-sign-in.md) | Amjad Falah | FR-34, NFR-4 (Jira GTAI-11) |
| 8 | [Staff management](08-staff-management.md) | Amjad Falah | FR-26 |
| 9 | [Deleting a resident's data](09-delete-resident.md) | Amjad Falah | FR-27 |

## Decisions all six share

**Getting around.** The app opens on a start screen with three choices: **Resident's
device** (then pick a resident), **Staff** and **Coordinator**. It replaces device pairing
and login for this sprint. It is not a security measure. A small "Demo" control on each
screen leads back to it. Feature 5 builds it.

**Storage.** One local store on the device (`shared_preferences`) that works on Android and
in the browser. It starts with three made-up residents, and the start screen can reset it.
Feature 4 builds it.

**Data.** All features use these names:

| Entity | Fields |
| --- | --- |
| Resident | id, firstName, lastName, preferredName, addressForm, language, room, birthYear, placeOfOrigin, occupation, hobbies, favoriteTopics, topicsToAvoid, family, consent |
| Consent | signedBy, relationship, signedOn, recordedBy, withdrawnAt |
| Conversation | id, residentId, topic, startedAt, endedAt, endReason |
| Alert | id, residentId, type, quote, status, createdAt, acknowledgedAt, handledAt |

What the resident and companion say is never saved. The one exception is the sentence
that caused a distress alert.

**Alert status.** `Pending` (not saved yet) → `Sent` (saved, and visible on the staff
board) → `Acknowledged` ("On my way") → `Handled`. This sprint, "Sent" means the alert is on
the staff board **of the same device**. Nothing reaches another device yet.

**Order of a conversation turn.** Speech to text → safety check → reply, from the AI model or
prepared in advance → output filter → speech. Nothing skips the safety check.

**Languages.** Conversations work in Hebrew and Arabic. Resident screens follow the
resident's language; staff screens are in Hebrew.

**Made-up residents only.** This version must not be used with real residents.

| Sample resident | Language | Room | Consent | Used to show |
| --- | --- | --- | --- | --- |
| Miriam Levi | Hebrew | 12 | Yes | The main story |
| Samira Khoury | Arabic | 9 | Yes | Arabic |
| Yosef Dahan | Hebrew | 7 | No | No consent, no conversation |

**Build order.** 4 → 5 → 3 → 6 → 2 → 1. Speech recognition in Hebrew and Arabic was tested
before feature 1 was built.

## Features 7, 8 and 9: staff sign-in and data deletion

Feature 7 changes "Getting around" above: the start screen offers **Resident's device** and
**Staff sign-in**, and the role of the account decides which board opens. The sign-in is a demo
with fictional accounts checked on the device, not security.

Feature 8 lets the coordinator add and remove staff users and set their role (S-15). Staff users
are saved on the device, and the two demo accounts are the first two.

Feature 9 lets the coordinator delete everything about a resident: profile, consent, conversations
and alerts. Only a record of who deleted it and when is kept.
