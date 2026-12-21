# GTAI-32 | Speech recognition for Good Talk AI

Research spike • 20–21 December 2026 • Two working days allocated

## Decision proposed for review

Keep the current speech input for the prototype. Prioritize letting residents finish a sentence before the app replies. Both Arabic and Hebrew speakers were cut off during deliberate pauses. A slower synthetic Russian voice did not reproduce that test because slowing speech and inserting pauses are different conditions.

## Live application observations

A team tester spoke fictional phrases in Chrome on Windows with the local Python backend running. No residents participated. A relevant answer suggests the app captured the intent. Without a transcript, it cannot establish word accuracy.

| Condition | Arabic | Hebrew |
|---|---|---|
| Normal speech | Relevant spoken response | Relevant spoken response |
| Slow speech with pauses | Replied before the tester finished | Replied before the tester finished |
| Background music | Water request inconclusive. Conversation about music worked. | Relevant follow-up about music |
| Slightly mumbled speech in quiet | Understood the music phrase and waited for completion | Understood the music phrase and waited for completion |

The tester estimated about 1–2 seconds to a reply during normal conversation in both languages. The server logged 2.5 seconds for the latest Arabic text reply during the unclear speech test. These intervals include reply processing and cannot be compared directly with transcription timing.

The server previously logged a voice generation quota error. Arabic text still appeared without audio. Track voice output failures separately from recognition errors. Earlier generic replies with the backend offline were excluded from accuracy assessment.

## Russian browser experiment

The standalone browser test compared synthetic speech with a reference phrase. This does not verify Russian conversation in the application. Word error rate (WER) equals the number of word substitutions, insertions and deletions divided by the reference word count.

| Source and condition | Exact matches | WER | Speech end to final transcript |
|---|---:|---:|---|
| Phone playback, normal, water, garden and music | 3/3 | 0% | Music 85 ms. Other two unavailable |
| Computer playback, normal, music | 1/1 | 0% | Unavailable |
| Computer playback, slow setting, music | 1/1 | 0% | Unavailable |
| Computer playback, background music, music | 1/1 | 0% | Unavailable |

The final export GTAI-32_results.json contains only the background music repeat. The reference and transcript both read “Я люблю слушать старую музыку” (five words, zero edits). Earlier results come from screenshots. Missing timings were left unknown. Excluded one trial with a water reference and music playback, plus two phone trials where slow playback could not be verified. Russian unclear pronunciation was not tested.

## Options

| Option | Integration and trade-offs | Evidence |
|---|---|---|
| Browser Web Speech API | Low effort for the Chrome experiment. Browser support varies and processing may use a remote service. Check the Android tablet separately. | Tested with synthetic Russian speech. |
| Azure Speech to Text | Supports ar-IL, he-IL and ru-RU. Adjustable silence timeout may help with pauses. Requires service setup, authentication and audio integration. Longer waits may delay replies. | Documentation review only. Accuracy, latency and cost for this workload remain unmeasured. |

The current approach minimizes changes while the team investigates whether the app or recognizer ends the turn. There is no measured accuracy advantage for either provider.

## Next experiment

On the target Android tablet, log speech end, final transcript and reply start separately. Repeat the same phrases with one-, two- and three-second pauses. Record premature cutoffs, WER and reply delay. Compare Azure on identical consented or simulated samples if interruptions persist. Include unclear Russian speech and obtain consent before testing with residents.

## Technical references

- [MDN – SpeechRecognition](https://developer.mozilla.org/en-US/docs/Web/API/SpeechRecognition)
- [Microsoft – Speech language support](https://learn.microsoft.com/en-us/azure/ai-services/speech-service/language-support)
- [Microsoft – Speech recognition and silence timeouts](https://learn.microsoft.com/en-us/azure/ai-services/speech-service/how-to-recognize-speech)
