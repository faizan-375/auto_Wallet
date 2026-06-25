# CHANGES_MADE_APPIUM.md

Documentation of Appium automation setup for **Hisaab-Kitaab**.

## 1. Files Created

### Automation framework

| Path | Purpose |
|------|---------|
| `automation/appium/package.json` | Node dependencies and npm scripts |
| `automation/appium/wdio.conf.js` | WebdriverIO / Appium configuration |
| `automation/appium/helpers/driver.js` | Reusable test actions (launch, tap, type, login, etc.) |
| `automation/appium/helpers/wait.js` | Element wait utilities |
| `automation/appium/helpers/screenshot.js` | Screenshot capture and evidence copy |
| `automation/appium/helpers/testData.js` | Placeholder / env-based test data |
| `automation/appium/tests/login_test.js` | TC_APP_001–004, TC_APP_010 |
| `automation/appium/tests/register_test.js` | TC_APP_005–007 |
| `automation/appium/tests/forgot_password_test.js` | TC_APP_008–009 |
| `automation/appium/tests/group_test.js` | TC_APP_011–013 |
| `automation/appium/tests/expense_test.js` | TC_APP_014–018 |
| `automation/appium/tests/chat_test.js` | TC_APP_019–020 |
| `automation/appium/tests/profile_test.js` | TC_APP_021 |
| `automation/appium/tests/logout_test.js` | TC_APP_022 |
| `automation/appium/README.md` | Setup and execution guide |
| `automation/appium/APPIUM_AUTOMATION_REPORT.md` | SQE report template |
| `automation/appium/APPIUM_CHECKLIST.md` | Pre-submission checklist |
| `automation/appium/.gitignore` | Ignore node_modules, reports, screenshots |

### Evidence folders

| Path | Purpose |
|------|---------|
| `sqe_evidence/appium_screenshots/` | Screenshot evidence |
| `sqe_evidence/test_reports/` | Allure / report copies |
| `sqe_evidence/apk/` | Debug APK storage |
| `sqe_evidence/execution_logs/` | Test log copies |
| `automation/appium/screenshots/` | Local screenshots |
| `automation/appium/reports/` | Allure output |
| `automation/appium/logs/` | Local logs |

## 2. Files Modified

| File | Changes |
|------|---------|
| `lib/main.dart` | Enabled `SemanticsBinding.instance.ensureSemantics()` for Appium accessibility |
| `lib/screens/auth/login_screen.dart` | Added `Semantics` labels and `ValueKey` on login fields/buttons |
| `lib/screens/auth/register_screen.dart` | Added test keys for register form and back button |
| `lib/screens/auth/forgot_password_screen.dart` | Added test keys for forgot password flow |
| `lib/screens/home/home_screen.dart` | Added `homeScreen`, `createGroupButton`, `groupList`, `profileButton` keys |
| `lib/widgets/create_group_dialog.dart` | Added group dialog keys; optional description field (UI-only) |
| `lib/screens/group/group_detail_screen.dart` | Added `groupDetailScreen` and tab semantics |
| `lib/screens/group/tabs/add_expense_tab.dart` | Added expense form keys; optional notes field (UI-only) |
| `lib/screens/group/tabs/chat_tab.dart` | Added chat input, send, message list keys |
| `lib/screens/profile/profile_screen.dart` | Added profile, edit, logout keys |
| `lib/screens/chat/chat_list_screen.dart` | Added `chatListScreen` semantics |

## 3. Why Each Change Was Made

- **Semantics / ValueKey**: Stable selectors for Appium (`~accessibilityId`) without changing business logic flows.
- **ensureSemantics()**: Exposes Flutter widget labels to Android UiAutomator2.
- **Optional description/notes fields**: Satisfy automation test data entry requirements; not persisted to avoid Firestore schema changes.
- **Appium framework**: Professional, report-ready SQE automation with 22 test cases, screenshots, and Allure reports.

## 4. Dependencies Added

Installed via `automation/appium/package.json`:

- `@wdio/cli`, `@wdio/local-runner`, `@wdio/mocha-framework`, `@wdio/spec-reporter`
- `@wdio/allure-reporter`, `allure-commandline`
- `appium`, `appium-uiautomator2-driver`

Global (recommended):

- `npm install -g appium`
- `appium driver install uiautomator2`

## 5. Commands to Run

```bash
# Build app
flutter clean
flutter pub get
flutter build apk --debug

# Start emulator (example)
emulator -avd Pixel_6_API_33

# Start Appium (separate terminal)
appium

# Run tests
cd automation/appium
npm install
set TEST_EMAIL=your-test@example.com
set TEST_PASSWORD=YourPassword123
npm run test

# Generate Allure report
npm run report
```

## 6. Expected Output

- 22 Mocha tests across 8 spec files
- Screenshots in `automation/appium/screenshots/` and `sqe_evidence/appium_screenshots/`
- Logs in `automation/appium/logs/` and `sqe_evidence/execution_logs/`
- Allure results in `automation/appium/reports/allure-results/`
- HTML report after `npm run report` in `reports/allure-report/`

## 7. Evidence Locations

| Evidence | Path |
|----------|------|
| Screenshots | `sqe_evidence/appium_screenshots/` |
| Reports | `sqe_evidence/test_reports/` |
| Logs | `sqe_evidence/execution_logs/` |
| APK | `sqe_evidence/apk/` |

## 8. Notes for Viva

1. **Why Appium?** Industry-standard mobile automation; works on emulators and real devices; supports Flutter via semantics.
2. **Selector strategy:** Flutter `Semantics(label: '...')` → Android `content-desc` → Appium `~label`.
3. **Test isolation:** Each test reloads the Appium session via `browser.reloadSession()`.
4. **Firebase dependency:** Login/expense/chat tests need a real test account (env vars, not hardcoded secrets).
5. **No business logic changes:** Only testability keys and optional non-persisted UI fields for automation data entry.
6. **22 test cases** map 1:1 to SQE requirements TC_APP_001 through TC_APP_022.
