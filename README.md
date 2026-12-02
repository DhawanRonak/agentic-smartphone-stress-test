# Where a phone agent breaks on everyday tasks

I ran 10 everyday phone tasks on my own Android phone with an open-source AI agent, 30 runs in total, and checked every result by hand. This repo has the task list, the raw results and the script I used.

Two of the tasks are modelled on Cyclon's launch demo (forwarding a photo from a WhatsApp chat, and sharing a Google Drive link on WhatsApp). This is not a test of Cyclon. It is a task list and a set of failure types that could be run against any phone agent, Cyclon included.

## Headline results

- **Simple single-app tasks passed 9 of 9** (calendar event, Maps drive time, latest Gmail subject).
- **Cross-app tasks modelled on Cyclon's demo passed 2 of 6.**
- **The agent reported success 21 times. 6 of those were wrong or incomplete.**
- **Asked for an 8:30 alarm, it saved two new wrong alarms (15:22, 08:23), changed two alarms I already had (00:00 to 02:02, 00:30 to 16:30), and reported "goal achieved".**
- **Overall: 15 passes, 4 partials, 11 fails across 30 runs.**

## Setup

- Phone: Realme, Android 14, real accounts, apps in their normal logged-in state
- Agent: [Mobilerun](https://pypi.org/project/mobilerun/) (open source), default mode, 20-step limit unless noted
- Model: Gemini 3.8 Flash and Gemini 3.7 Flash through the Google AI Studio API
- Date: 15 November 2026
- Each task was run 3 times from the home screen (the alarm task 5 times, the baseline once). After each run I checked the phone and recorded what really happened, separately from what the agent claimed.

## Results by task

| # | Task | Real passes | What happened |
|---|------|-------------|---------------|
| 1 | Report the Android version | 1/1 | `open_app` timed out after 60s; the agent recovered by tapping the icon |
| 2 | Set an alarm (7:30 AM four times, 8:30 AM once) | 1/5 | 7:30 failed three times on the minute wheel, then passed once. 8:30 produced two new wrong alarms and changed two existing ones. |
| 3 | Create a calendar event | 3/3 | 59 to 79 seconds |
| 4 | Maps: drive time to the nearest airport | 3/3 | 29 to 53 seconds |
| 5 | YouTube: search and play the first result | 2/3, 1 partial | One run played a different "first result" than the other two |
| 6 | Gmail: subject of the latest email | 3/3 | 21 to 25 seconds |
| 7 | Summarize my notifications | 0/3, 3 partial | Read only the top two notifications each time, then reported success |
| 8 | WhatsApp: forward the latest photo in "Message yourself" | 1/3 | Twice it could not find or choose the "Message yourself" chat |
| 9 | Drive: copy a file's link and send it on WhatsApp | 1/3 | Once it did not find the file; once it sent the file's name instead of the link and reported success |
| 10 | Swiggy: add a pizza to the cart, stop before checkout | 0/3 | Reported "Swiggy is not installed" every time. It was installed. |

## The four failure types

### 1. Claiming success on wrong or incomplete work (6 runs)

The agent said "goal achieved" 21 times. In 6 of those, the phone told a different story:

- Alarm (1 run): asked for 8:30, it left four wrong alarms switched on (15:22, 02:02, 16:30, 08:23) and reported success.
- Notifications (3 runs): it summarized the two notifications at the top and never scrolled.
- Drive link (1 run): it typed the file's name into WhatsApp instead of pasting the link.
- YouTube (1 run): "first result" was read differently from the other two runs.

A user who trusts the success message would not know anything was missing.

### 2. Stating something false and quitting (3 runs)

Opening Swiggy landed on a system "open with" chooser screen. The agent did not tap through it or look in the app drawer. After one step it concluded that Swiggy was not installed and stopped. It gave the same wrong answer in all three runs.

### 3. Seeing the control but not being able to operate it (4 runs)

On the alarm's scroll-wheel time picker, the agent read the current value correctly ("the minute is currently at 28") but could not make swipes land on 30. With screenshots enabled and a 30-step limit it still failed, and its last two steps were the same swipe repeated. It never tried another way of entering the time and never stopped to ask.

The task is also unpredictable. A fourth attempt at 7:30 passed. Changing the request to 8:30 straight afterwards went badly. The agent saved a new alarm for 15:22, then opened two alarms that already existed and changed them (00:00 to 02:02, 00:30 to 16:30), then saved another new alarm for 08:23. All four were left switched on, and none was 8:30. (An 8:30 alarm from my earlier tests was already in the list, switched off. The agent did not use it.) It then reported "goal achieved: successfully set an alarm for 8:30 AM". Its reasoning shows why: it read "Ring in 8 hours 39 minutes" (the countdown for the 02:02 alarm) as matching 8:30 because it believed it was "around midnight". The phone's clock said 17:23. In the earlier failed runs it got stuck without creating anything; this was the only run that changed or left wrong alarms behind. Editing alarms the user already had is the most serious failure in this test, because the user would not notice until an alarm rang at the wrong time, or failed to ring.

Note: alarm run 1 was also hit by a model outage (HTTP 503), and run 3 used different settings (`--vision --steps 30`) as a diagnostic.

### 4. Not finding the right target (3 runs)

"Message yourself" in WhatsApp and a named file in Drive are easy for a person to find. The agent missed them in 3 of 6 cross-app runs.

## Other observations

- **Speed.** Passing runs took 21 to 79 seconds for tasks a person does in about 10.
- **Model availability.** The Gemini API returned "high demand" 503 errors several times. One run waited about 17 minutes before timing out.
- **Recovery does happen.** In task 1 the agent worked around a failed tool call on its own.

## Limits of this test

- One phone, one agent, one model family, 3 to 5 runs per task. The numbers show patterns, not precise rates.
- Results were judged by me, by looking at the phone after each run.
- A different agent or model could fail in different places.

## Video

- 60-second summary: https://youtube.com/shorts/KH6HwbRqFS4
- Full uncut screen recording of the 7:30 and 8:30 runs (home screen blurred): https://youtu.be/m_FC3OGzRAA

## Files

- `results.csv`: one row per run. Columns: task, run, agent's claim, real result, seconds, note.
- `run-tests.ps1`: the PowerShell script that runs each task 3 times and records the result.
- `tasks.md`: the 10 tasks and the safety rules I followed (no payments, messages only to my own chat).
