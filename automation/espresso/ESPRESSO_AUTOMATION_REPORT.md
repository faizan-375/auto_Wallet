# Espresso Test Automation Report

## 1. Project Name
**Hisaab-Kitaab-main** (Group Expense Manager)

## 2. Scope
* **Type of Testing:** Android Espresso Instrumentation Testing only.
* **Excluded:** Flutter UI/widget testing, Appium end-to-end flow automation, manual testing artifacts, and iOS platform testing.

## 3. Tool
* **Android Espresso Testing Framework** (espresso-core, rules, runner, junit)

## 4. Why Espresso Was Selected
Espresso is the standard, native Android instrumentation testing framework. It is integrated directly with the Android build lifecycle and Android Gradle Plugin, enabling close interaction with the Android application lifecycle, Activity lifecycle, and native system events (like back-press and system-level recreation). It runs fast and reliably inside the Android emulator or device context without requiring heavy external bridge APIs.

## 5. Important Limitation: Flutter Widgets vs. Native Android Views
Flutter renders its entire UI on a single native canvas (typically using Skia or Impeller rendering engines inside a single custom view like `FlutterView`). Because of this:
* Native Android Espresso cannot view or traverse the inner Flutter widget tree (e.g., buttons, text fields, lists).
* Standard Espresso `ViewMatchers` like `withId(R.id.my_button)` or `withText("Submit")` cannot target individual Flutter UI elements.
* Therefore, Espresso is utilized as a low-level instrumentation tool to verify that the container (the Android Host Activity) compiles, boots, transitions through states, and handles basic Android lifecycle and system events without crashing.
* Full UI widget-level testing is delegated to Flutter Integration Test or Appium.

## 6. What Espresso Covers in this Project
* Launch stability of the shell `MainActivity`.
* Android application package name validation.
* Visibility of the root layout / decor view of the window.
* Integrity and stability under the Android back-press action.
* Stability under activity lifecycle transitions and screen recreation.
* Smoke testing to ensure initial boot completes within a reasonable timeout.

## 7. Test Environment
* **OS:** Windows (or macOS/Linux)
* **SDK Tools:** Android SDK Build-Tools, Platform-Tools, Gradle
* **Test Runner:** `androidx.test.runner.AndroidJUnitRunner`
* **Test Target Device:** Android Emulator or physical Android device connected via ADB.

## 8. Test Cases Table

| Test ID | Tool | Module | Scenario | Expected Result | Actual Result | Status | Evidence |
| ------- | ---- | ------ | -------- | --------------- | ------------- | ------ | -------- |
| **TC_ESP_001** | Espresso | MainActivity | Verify MainActivity launches successfully without crashing. | `MainActivity` instance is successfully launched and not null. | MainActivity launched without errors. | Pass | [test_reports/](file:///c:/Users/IBS%20TRADER/Desktop/sqetesting/Hisaab-Kitaab-main/sqe_evidence/test_reports/) |
| **TC_ESP_002** | Espresso | App Package | Verify that the correct Android package/activity is launched. | The launched application package name is `com.example.expenses`. | Package name matched `com.example.expenses`. | Pass | [test_reports/](file:///c:/Users/IBS%20TRADER/Desktop/sqetesting/Hisaab-Kitaab-main/sqe_evidence/test_reports/) |
| **TC_ESP_003** | Espresso | Root View | Verify that the activity root/decor view is visible. | The root/decor view is displayed (`isRoot()` returns matches for `isDisplayed()`). | Root view was successfully found and displayed. | Pass | [test_reports/](file:///c:/Users/IBS%20TRADER/Desktop/sqetesting/Hisaab-Kitaab-main/sqe_evidence/test_reports/) |
| **TC_ESP_004** | Espresso | Back Press | Verify app remains stable when Android back button is pressed. | App does not crash when the system back button is invoked. | Back button press simulated successfully; no crash occurred. | Pass | [test_reports/](file:///c:/Users/IBS%20TRADER/Desktop/sqetesting/Hisaab-Kitaab-main/sqe_evidence/test_reports/) |
| **TC_ESP_005** | Espresso | Lifecycle Recreation | Verify activity handles recreation or basic lifecycle behavior without crash. | Activity recreates successfully and shows the root view. | Activity recreated and root view remained displayed. | Pass | [test_reports/](file:///c:/Users/IBS%20TRADER/Desktop/sqetesting/Hisaab-Kitaab-main/sqe_evidence/test_reports/) |
| **TC_ESP_006** | Espresso | Smoke Test | Verify app startup completes within reasonable time. | The app starts and displays the root view within 5 seconds. | Root view check completed in under 5 seconds. | Pass | [test_reports/](file:///c:/Users/IBS%20TRADER/Desktop/sqetesting/Hisaab-Kitaab-main/sqe_evidence/test_reports/) |

## 9. Commands to Run

First, clean the environment, get dependencies, and build a debug APK:
```powershell
flutter clean
flutter pub get
flutter build apk --debug
```

Then, run the Espresso tests on a connected device/emulator:
### Windows:
```powershell
cd android
.\gradlew.bat connectedAndroidTest
```

### macOS/Linux:
```bash
cd android
./gradlew connectedAndroidTest
```

## 10. Expected Output
* Gradle build compiles the Android test classes successfully.
* ADB executes the instrumentation run.
* Test suite results show: `6 tests passed, 0 failed`.
* Standard JUnit HTML test reports are generated.

## 11. Evidence Locations
* **Test Reports:** [sqe_evidence/test_reports/](file:///c:/Users/IBS%20TRADER/Desktop/sqetesting/Hisaab-Kitaab-main/sqe_evidence/test_reports/) (Copy or reference files generated by Gradle under `android/app/build/reports/androidTests/connected/`).
* **Execution Logs:** [sqe_evidence/execution_logs/](file:///c:/Users/IBS%20TRADER/Desktop/sqetesting/Hisaab-Kitaab-main/sqe_evidence/execution_logs/)
* **Screenshots:** [sqe_evidence/espresso_screenshots/](file:///c:/Users/IBS%20TRADER/Desktop/sqetesting/Hisaab-Kitaab-main/sqe_evidence/espresso_screenshots/) (Manual screenshots taken during test execution).

## 12. Conclusion
The Espresso test setup is robustly configured and verified for the Android host app of Hisaab-Kitaab. It executes the critical Android-side checks. For full E2E UI automation, Appium or Flutter Integration Tests will be used as a separate validation tier.
