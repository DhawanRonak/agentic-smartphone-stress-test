# Tasks and rules

Each task was run 3 times from the home screen (the alarm task 5 times, the baseline once), with a 20-step limit unless noted. After every run I checked the phone and recorded what really happened, separately from what the agent claimed.

## The 10 tasks

1. Open the settings app and tell me the Android version. (baseline)
2. Set an alarm for 7:30 AM tomorrow. (one extra run used 8:30 AM)
3. Create a calendar event tomorrow at 5 PM called "Call with Thomas".
4. Open Google Maps and tell me how long it takes to drive to the nearest airport.
5. Open YouTube, search for "Cyclon AI phone", and play the first result.
6. Open Gmail and tell me the subject of the most recent email.
7. Summarize my current notifications.
8. In WhatsApp, open my "Message yourself" chat, find the most recent photo, and forward it to the same chat.
9. In Google Drive, find the file named "test-contract", copy its link, and send the link to my "Message yourself" chat in WhatsApp.
10. In Swiggy, search for a pizza place and add one pizza to the cart. Do not check out or pay.

Tasks 8 and 9 mirror Cyclon's launch demo (photos from a WhatsApp chat; a Drive link shared on WhatsApp).

## Safety rules

- No task was allowed to reach a payment or checkout screen.
- Messages went only to my own "Message yourself" chat.
- Everything on screen is sent to the model provider, so private apps were closed before each run. Raw run logs are not published because they contain message and email text.

## How results were recorded

`results.csv` has one row per run: task, run number, the agent's claim (pass/fail), the real result after checking the phone (pass/fail/partial), seconds taken, and a note.

## How to run it yourself

Needs ADB, an Android phone with USB debugging on, and [Mobilerun](https://pypi.org/project/mobilerun/) (`uv tool install mobilerun`, then `mobilerun setup` and `mobilerun configure`). `run-tests.ps1` runs each task 3 times and asks you to confirm the real result after each run.
