# LOGAI

AI tool used: Claude (Anthropic), chat on claude.ai. Rows 1 to 16 are taken from my real chat history with Claude. Rows 17 to 20 are for Vibe Coding Task 6. Text in [brackets] must be replaced with what really happened before I submit.

| No | Prompt | What the AI gave | What I changed |
| --- | --- | --- | --- |
| 1 | What does this slide mean? (Lab 6.1, create the project and add the files) | An explanation of the project setup and the folder structure | Used it to understand the steps, then created the project |
| 2 | How do I put the folder structure into my project? | VS Code and PowerShell steps to add the missing files and delete the default widget_test.dart | Created the lib and test files by hand and removed test/widget_test.dart |
| 3 | Help me redesign my lecturer's booking_form_page to my sketch | A reading of the sketch and a question about keeping name, phone, and policy | Answered that name, phone, and the policy checkbox must stay |
| 4 | Add the name, phone, and policy fields to the code | A first booking_form_page.dart and validators.dart (Overnight and Day use tabs) | Later replaced, because my sketch changed |
| 5 | Here are my lecturer's slides and my new sketches. Generate the code for lib and test | All lib files, the three test files, and ci.yml | Copied them in. At first I pasted the older booking_form_page, so I replaced it with the final one |
| 6 | Can you show me how the interface will look? | An approximate mockup of the two screens | No code change. Used it to check the layout |
| 7 | Where do I paste the ci.yml code? ci.yml did not open | Found that ci.yml had been created as a folder and gave a PowerShell command to recreate it | Ran the command, then pasted the workflow into the real ci.yml file |
| 8 | flutter pub get shows an SDK version error | The pubspec asked for Dart 3.13.7 but I have 3.13.5, so lower the sdk line | Changed the sdk line in pubspec.yaml to ^3.13.5 |
| 9 | flutter run shows "Not a constant expression" on BookingFormPage | Pointed out that my booking_form_page.dart was the early draft and not the final one | Replaced the file with the final version |
| 10 | How do I push my project to my GitHub repo? | Git commands, and a warning that my home folder was already a Git repo | Ran git init inside hotel_reservation_app and pushed to GitHub |
| 11 | Add a Reserve button on the Choose Your Room page | A Reserve button in each room with a confirm dialog and a snack bar, plus tests | Copied the files and ran the tests |
| 12 | Move Sort by to the Choose Your Room page so the rooms re-sort | Updated room_list_page, booking_form_page, and the tests | flutter analyze showed a missing sortBy error until I replaced room_list_page.dart too |
| 13 | Make Age a number the user types, with no calendar | A typed Age field and a new validateAge, with tests | Copied the files and ran the tests |
| 14 | Show an error pop-up with my own messages, then remove the small red messages under the fields | A pop-up listing every error, the new messages, and updated tests | Copied the files and ran the tests |
| 15 | Why is the CI run red on Analyze? (log pasted) | GitHub used Flutter 3.50.1 with deprecation hints, so pin the Flutter version | Added flutter-version: 3.47.6 to ci.yml |
| 16 | Why does the CI run still show red? (screenshot) | The workflow file could not be read, so I should replace the whole ci.yml | Replaced ci.yml with the corrected file and pushed |
| 17 | Part 4, Vibe Coding Task 6: guide me through REQ-112 with AC1 to AC5 | requirement.md (REQ-112 with AC1 to AC5) and ai_prompt.txt in the lecturer's format, adapted to my app (Search button, error pop-up) | Saved both in docs/vibe-task-6 and pushed them. [Say if you changed any AC wording] |
| 18 | The exact prompt in ai_prompt.txt, sent to Claude.ai | Test code with five tests named AC1 to AC5, helper functions for the date picker and form filling, and an "ASSUMPTIONS" block with guessed widget keys. It kept the placeholder import `package:your_app/...`, used `findsWidgets` in several checks, and tapped a policy key `policyCheckbox` | Saved the reply unedited as ai_draft_booking_form_test.txt before any change, then pasted the code into test/ai_draft_test.dart |
| 19 | I pasted the failed flutter test output and asked what it means | The compile errors came from the placeholder package name `your_app`; the other two errors followed from it | [Changed the import to package:hotel_reservation_app/booking_form_page.dart. Confirm, then add the next fixes] |
| 20 | [Any other prompt you send while fixing the draft] | [Fill in] | [Fill in] |