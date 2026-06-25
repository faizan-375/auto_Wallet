# Hisaab-Kitaab Appium Automation

Mobile UI automation for the **Hisaab-Kitaab** Flutter Android app using Appium, WebdriverIO, and Mocha.

## 1. Purpose

This suite validates core user flows (auth, groups, expenses, chat, profile, logout) on Android emulators or real devices. It is designed for **Software Quality Engineering (SQE)** evaluation with screenshots, logs, and Allure reports.

## 2. Tools Used

| Tool | Role |
|------|------|
| Node.js | Test runtime |
| Appium 2.x | Mobile automation server |
| WebdriverIO 9 | Test framework / WebDriver client |
| Mocha | Test runner (via `@wdio/mocha-framework`) |
| Allure | HTML test reporting |
| UiAutomator2 | Android driver |

## 3. Prerequisites

- Node.js 18+ and npm
- Java JDK 11+
- Android SDK (platform-tools, emulator)
- Flutter SDK
- Appium 2 installed globally: `npm install -g appium`
- UiAutomator2 driver: `appium driver install uiautomator2`
- Android emulator running **or** USB-connected device with USB debugging enabled
- Firebase project configured (same as app) with a **test user** account

### Environment variables (optional)

```bash
set TEST_EMAIL=your-test-user@example.com
set TEST_PASSWORD=YourTestPassword123
set ANDROID_DEVICE_NAME=Pixel_6_API_33
set ANDROID_PLATFORM_VERSION=13.0
```

## 4. Build APK

From the project root:

```bash
flutter clean
flutter pub get
flutter build apk --debug
```

Expected APK path:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

Copy the APK to evidence folder (optional):

```bash
copy build\app\outputs\flutter-apk\app-debug.apk sqe_evidence\apk\
```

## 5. Start Emulator

```bash
emulator -list-avds
emulator -avd Pixel_6_API_33
```

Verify device:

```bash
adb devices
```

## 6. Start Appium Server

In a separate terminal:

```bash
appium
```

Default URL: `http://127.0.0.1:4723`

## 7. Run Tests

```bash
cd automation/appium
npm install
npm run test
```

## 8. Run Individual Test Modules

```bash
npm run test:login
npm run test:register
npm run test:forgot
npm run test:group
npm run test:expense
npm run test:chat
npm run test:profile
npm run test:logout
```

## 9. Generate Reports

After test execution:

```bash
npm run report
```

Open: `automation/appium/reports/allure-report/index.html`

Allure raw results are auto-copied to `sqe_evidence/test_reports/` on session complete.

## 10. Screenshot Locations

| Location | Purpose |
|----------|---------|
| `automation/appium/screenshots/` | Primary test screenshots |
| `sqe_evidence/appium_screenshots/` | SQE submission evidence copies |

## 11. Evidence Locations

| Path | Content |
|------|---------|
| `sqe_evidence/appium_screenshots/` | Screenshot evidence |
| `sqe_evidence/test_reports/` | Allure result snapshots |
| `sqe_evidence/apk/` | Debug APK copy |
| `sqe_evidence/execution_logs/` | Test execution logs |
| `automation/appium/logs/` | Local execution logs |

## 12. Known Limitations

- Requires **Firebase backend** and a registered test user for login/expense/chat tests.
- Flutter semantics labels map to Android `content-desc`; timing may require waits on slower emulators.
- Toast messages (Fluttertoast) are not always assertable via UiAutomator2.
- Group description and expense notes fields are UI-only for automation (not persisted to Firestore).
- Chat list screen is accessed via group detail **Chat** tab (no global chat button on home).
- Tests use `browser.reloadSession()` for isolation; full suite runtime depends on network/Firebase latency.

## 13. Troubleshooting

| Issue | Solution |
|-------|----------|
| APK not found | Run `flutter build apk --debug` from project root |
| Cannot connect to Appium | Ensure `appium` is running on port 4723 |
| No devices | Run `adb devices`; start emulator or connect phone |
| Element not found | Rebuild APK after Flutter semantics changes |
| Login tests fail | Set `TEST_EMAIL` / `TEST_PASSWORD` to valid Firebase user |
| Session timeout | Increase `mochaOpts.timeout` in `wdio.conf.js` |

## Test Case Coverage

| Test ID | Module | File |
|---------|--------|------|
| TC_APP_001–004, TC_APP_010 | Login | `tests/login_test.js` |
| TC_APP_005–007 | Register | `tests/register_test.js` |
| TC_APP_008–009 | Forgot Password | `tests/forgot_password_test.js` |
| TC_APP_011–013 | Group | `tests/group_test.js` |
| TC_APP_014–018 | Expense | `tests/expense_test.js` |
| TC_APP_019–020 | Chat | `tests/chat_test.js` |
| TC_APP_021 | Profile | `tests/profile_test.js` |
| TC_APP_022 | Logout | `tests/logout_test.js` |

See also: `APPIUM_AUTOMATION_REPORT.md`, `APPIUM_CHECKLIST.md`, `CHANGES_MADE_APPIUM.md`.
