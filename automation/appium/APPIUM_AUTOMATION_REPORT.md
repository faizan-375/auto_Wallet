# Appium Automation Report — Hisaab-Kitaab

## 1. Project Name

**Hisaab-Kitaab** (Group Expense Manager) — Flutter mobile application

## 2. Testing Scope

Mobile **Appium automation only** (Android). No Espresso, no manual test scripts in this deliverable.

## 3. Tool

**Appium 2** with **WebdriverIO 9**, **Mocha**, and **Allure** reporting.

## 4. Why Appium Was Selected

- Cross-platform readiness (Android now, iOS extensible later)
- Works with real devices and emulators
- Integrates with industry-standard CI/SQE reporting (Allure)
- Supports Flutter apps via Android accessibility / semantics labels
- JavaScript stack aligns with common QA tooling

## 5. Environment

| Item | Value |
|------|-------|
| OS | Windows 10/11 (host), Android (target) |
| Flutter | SDK ^3.9.2 |
| App package | `com.example.expenses` |
| Automation driver | UiAutomator2 |
| Appium port | 4723 |

## 6. APK Path

```text
build/app/outputs/flutter-apk/app-debug.apk
```

## 7. Device / Emulator Details (Placeholder)

| Field | Value |
|-------|-------|
| Device name | _e.g. Pixel 6 API 33_ |
| Platform version | _e.g. Android 13_ |
| Screen resolution | _e.g. 1080 x 2400_ |
| Connection | Emulator / USB |
| `adb devices` output | _paste during execution_ |

## 8. Test Cases Table

| Test ID | Module | Scenario | Test Data | Expected Result | Actual Result | Status | Evidence |
| ------- | ------ | -------- | --------- | --------------- | ------------- | ------ | -------- |
| TC_APP_001 | Launch | App launches successfully | N/A | Login or home screen appears | _Fill after run_ | _Pass/Fail_ | `sqe_evidence/appium_screenshots/TC_APP_001_*` |
| TC_APP_002 | Login | Empty fields validation | Empty email/password | Validation shown, login blocked | _Fill after run_ | _Pass/Fail_ | `TC_APP_002_*` |
| TC_APP_003 | Login | Invalid credentials | wrong@example.com | Error / remain on login | _Fill after run_ | _Pass/Fail_ | `TC_APP_003_*` |
| TC_APP_004 | Login | Valid login | TEST_EMAIL / TEST_PASSWORD | Home screen appears | _Fill after run_ | _Pass/Fail_ | `TC_APP_004_*` |
| TC_APP_005 | Register | Navigate to register | N/A | Register screen opens | _Fill after run_ | _Pass/Fail_ | `TC_APP_005_*` |
| TC_APP_006 | Register | Empty register | Empty fields | Validation shown | _Fill after run_ | _Pass/Fail_ | `TC_APP_006_*` |
| TC_APP_007 | Register | Password mismatch | Mismatch passwords | Mismatch validation | _Fill after run_ | _Pass/Fail_ | `TC_APP_007_*` |
| TC_APP_008 | Forgot Password | Open screen | N/A | Forgot password screen | _Fill after run_ | _Pass/Fail_ | `TC_APP_008_*` |
| TC_APP_009 | Forgot Password | Empty email | Empty email | Validation shown | _Fill after run_ | _Pass/Fail_ | `TC_APP_009_*` |
| TC_APP_010 | Home | Home after login | Valid credentials | Home visible | _Fill after run_ | _Pass/Fail_ | `TC_APP_010_*` |
| TC_APP_011 | Group | Dialog opens | N/A | Create group dialog | _Fill after run_ | _Pass/Fail_ | `TC_APP_011_*` |
| TC_APP_012 | Group | Create group | SQE Test Group | Group in list | _Fill after run_ | _Pass/Fail_ | `TC_APP_012_*` |
| TC_APP_013 | Group | Open detail | Existing group | Group detail screen | _Fill after run_ | _Pass/Fail_ | `TC_APP_013_*` |
| TC_APP_014 | Expense | Add tab | N/A | Add expense tab visible | _Fill after run_ | _Pass/Fail_ | `TC_APP_014_*` |
| TC_APP_015 | Expense | Add expense | Dinner / 1500 | Expense added | _Fill after run_ | _Pass/Fail_ | `TC_APP_015_*` |
| TC_APP_016 | Expense | List expense | Prior expense | Expense in list | _Fill after run_ | _Pass/Fail_ | `TC_APP_016_*` |
| TC_APP_017 | Summary | Summary tab | N/A | Summary info visible | _Fill after run_ | _Pass/Fail_ | `TC_APP_017_*` |
| TC_APP_018 | Members | Members tab | N/A | Members list visible | _Fill after run_ | _Pass/Fail_ | `TC_APP_018_*` |
| TC_APP_019 | Chat | Chat tab | N/A | Chat UI opens | _Fill after run_ | _Pass/Fail_ | `TC_APP_019_*` |
| TC_APP_020 | Chat | Send message | Appium message | Message in list | _Fill after run_ | _Pass/Fail_ | `TC_APP_020_*` |
| TC_APP_021 | Profile | Open profile | N/A | Profile info visible | _Fill after run_ | _Pass/Fail_ | `TC_APP_021_*` |
| TC_APP_022 | Logout | Sign out | N/A | Returns to login | _Fill after run_ | _Pass/Fail_ | `TC_APP_022_*` |

## 9. Test Execution Steps

1. Build APK: `flutter clean && flutter pub get && flutter build apk --debug`
2. Start Android emulator or connect device
3. Set test credentials: `TEST_EMAIL`, `TEST_PASSWORD`
4. Start Appium: `appium`
5. Install dependencies: `cd automation/appium && npm install`
6. Run tests: `npm run test`
7. Generate report: `npm run report`
8. Copy APK to `sqe_evidence/apk/`

## 10. Test Evidence Locations

- Screenshots: `sqe_evidence/appium_screenshots/`
- Reports: `sqe_evidence/test_reports/`
- Logs: `sqe_evidence/execution_logs/`
- APK: `sqe_evidence/apk/`

## 11. Report Generation Steps

```bash
cd automation/appium
npm run test
npm run report
```

Open `reports/allure-report/index.html` in a browser.

## 12. Limitations

- Firebase network dependency for authenticated flows
- Flutter toast notifications difficult to assert
- Optional UI fields (group description, expense notes) not stored in backend
- Emulator performance affects wait times
- Requires pre-created Firebase test account

## 13. Conclusion

The Appium automation framework provides **22 structured test cases** covering authentication, group management, expenses, chat, profile, and logout. With a valid Firebase test user, debug APK, and running Appium server, the suite produces **screenshots, logs, and Allure reports** suitable for SQE submission.
