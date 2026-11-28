# LOGTEST

Rows 1 to 11 are real runs from my project. Rows 12 onward are for Vibe Coding Task 6 and are filled in as I run it. Replace each [..] with what the terminal or GitHub really showed.

| No | Command | Result | Action |
| --- | --- | --- | --- |
| 1 | flutter pub get | Failed: pubspec needs SDK ^3.13.7 but Dart is 3.13.5 | Changed the sdk line in pubspec.yaml to ^3.13.5 |
| 2 | flutter run -d chrome | Failed to compile: "Not a constant expression" for BookingFormPage | Replaced booking_form_page.dart with the final version |
| 3 | flutter analyze | 1 error: missing_required_argument sortBy in booking_form_page.dart | Replaced room_list_page.dart and room_list_test.dart with the updated versions |
| 4 | flutter analyze | No issues found | None |
| 5 | flutter test --coverage | 54 passed, coverage written | Read the coverage percentage: [fill in]% |
| 6 | CI run on GitHub (Analyze step) | Failed: 6 deprecated_member_use hints on Flutter 3.50.1 | Pinned flutter-version 3.47.6 in ci.yml |
| 7 | CI run #4 "Pin Flutter version in CI" | Failed: workflow file could not be read, no jobs ran | Replaced ci.yml with the corrected file |
| 8 | CI run on GitHub for commit e173a88 (Save AI draft for Vibe Coding Task 6) | Passed (green tick) | None |
| 9 | flutter test test/ai_draft_test.dart (AI draft, before edit) | Failed to load, 0 tests ran: "Couldn't resolve the package 'your_app'", then "Method not found: BookingFormPage" and "Undefined name 'BookingFormPage'" | Changed the import to package:hotel_reservation_app/booking_form_page.dart |
| 10 | CI run on GitHub with ai_draft_test.dart pushed into test/ | Failed: 55 tests passed, 4 failed (draft AC2, AC3, AC4, AC5) | Ran the draft locally to see the real error |
| 11 | flutter test test/ai_draft_test.dart (after the import fix) | 1 passed (AC1), 4 failed (AC2 to AC5): "Found 0 widgets with key checkInField" in fillForm | Replacing the guessed keys with checkInButton, checkOutButton, emailField and the checkbox finder (see LOGAI row 22) |
| 12 | flutter test test/ai_draft_test.dart (after all fixes) | [Fill in: for example "5 passed"] | [Fill in: saved the fixed copy to docs and deleted the temporary test file] |
| 13 | flutter analyze | [Fill in: for example "No issues found"] | [Fill in] |
| 14 | flutter test --coverage | [Fill in: N passed, coverage written] | [Fill in: coverage % and the 60% check] |
| 15 | CI run on GitHub after the final push | [Fill in: green or red] | [Fill in] |