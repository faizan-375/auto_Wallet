# Changes Made: Android Espresso Test Automation

This document logs all the additions and modifications made for setting up Android Espresso automated testing for the **Hisaab-Kitaab-main** application.

---

## 1. Files Created
The following files were created in the repository:
1. `android/app/src/androidTest/java/com/example/expenses/MainActivityTest.kt`
   * **Purpose:** The main instrumented Kotlin test class defining the 6 automated Espresso test cases.
2. `automation/espresso/ESPRESSO_AUTOMATION_REPORT.md`
   * **Purpose:** The Software Quality Engineering (SQE) test report documenting the test table, limitations, results, and locations of test evidence.
3. `automation/espresso/ESPRESSO_README.md`
   * **Purpose:** The documentation detailing setup prerequisites, device connection commands, and execution instructions.
4. `automation/espresso/ESPRESSO_CHECKLIST.md`
   * **Purpose:** A checklist verifying that environment config, dependencies, test execution, and evidence storage are complete.
5. `automation/espresso/CHANGES_MADE_ESPRESSO.md`
   * **Purpose:** This file, capturing changes made, dependency additions, commands, limitations, and the viva explanation.

---

## 2. Files Modified
* No existing production files were modified. 
* The `android/app/build.gradle.kts` configuration was inspected and verified to already contain:
  * `testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"`
  * Required dependencies for Espresso, Rules, Runner, and JUnit (see list below).

---

## 3. Dependencies Added / Verified
The following testing dependencies are configured and active in the project's build setup:
* **JUnit Android Extension:** `androidx.test.ext:junit:1.1.5`
  * Integrates JUnit4 runner syntax with the Android instrumentation environment.
* **Espresso Core:** `androidx.test.espresso:espresso-core:3.5.1`
  * Used to search, verify, and interact with native Android views (such as the window decor/root view).
* **Android Test Runner:** `androidx.test:runner:1.5.2`
  * Provides the Android test execution environment on physical devices or emulators.
* **Android Test Rules:** `androidx.test:rules:1.5.0`
  * Enables rule-based hooks (like `ActivityScenarioRule`) to manage activity setup, launch, and tear down per test case.

---

## 4. Why Each Change Was Needed
* **MainActivityTest.kt:** Espresso requires a source code file defining the test logic. Writing this in Kotlin ensures seamless integration with Android's platform tooling.
* **Reports, Readme, & Checklists:** In professional Software Quality Engineering, clear, report-ready documentation is necessary to detail execution instructions, limitations (especially Flutter-specific quirks), checklists, and structural changes so peer engineers can easily reproduce and sign off on quality deliverables.

---

## 5. Commands to Run
To run these instrumented tests locally, run the following commands:
```powershell
# 1. Clean Flutter build products
flutter clean

# 2. Get Flutter packages
flutter pub get

# 3. Compile debug build
flutter build apk --debug

# 4. Check device connection
adb devices

# 5. Run Espresso tests (Windows)
cd android
.\gradlew.bat connectedAndroidTest

# 6. Run Espresso tests (macOS/Linux)
cd android
./gradlew connectedAndroidTest
```

---

## 6. Expected Output
When `connectedAndroidTest` runs, Gradle compiles the app and test code, installs both the debug APK and the test instrumentation APK on the target device, and then runs the runner.
The expected CLI output is:
```text
> Task :app:connectedDebugAndroidTest
Starting 6 tests on emulator-5554

com.example.expenses.MainActivityTest > testMainActivityLaunchesSuccessfully[emulator-5554] SUCCESS
com.example.expenses.MainActivityTest > testAppPackageOpensCorrectly[emulator-5554] SUCCESS
com.example.expenses.MainActivityTest > testRootViewIsDisplayed[emulator-5554] SUCCESS
com.example.expenses.MainActivityTest > testPressBackBehaviorDoesNotCrashApp[emulator-5554] SUCCESS
com.example.expenses.MainActivityTest > testAppSurvivesLifecycleRecreation[emulator-5554] SUCCESS
com.example.expenses.MainActivityTest > testSmokeTestForAppStartup[emulator-5554] SUCCESS

Finished 6 tests on emulator-5554
SUCCESS: All tests passed.
```

An HTML test report will also be compiled and stored at `android/app/build/reports/androidTests/connected/index.html`.

---

## 7. Limitations
* **Widget Level View Matchers:** Standard Espresso `onView(withId(R.id.element))` matcher calls do not work on Flutter screens since Flutter draws its UI onto a single `FlutterView` canvas component.
* **UI Interaction limitations:** Simulating click, typing, and swipe actions inside the Flutter widget tree from native Espresso requires extra integrations (like Flutter Driver or Appium). Espresso is strictly utilized here for host-level stability checks.

---

## 8. Viva Explanation
When explaining this setup during an oral evaluation or review:
1. **Explain the Architecture:** Clarify that Flutter applications running on Android are hosted inside a single native container (`FlutterActivity`/`MainActivity`).
2. **Explain the Testing Strategy:** Because of the canvas drawing model, native Android Espresso cannot inspect Flutter's internal widgets. Our SQE strategy separates concerns: Espresso acts as the **stability gate** verifying that the container activity initializes correctly, matches package specs, handles system back button triggers, handles activity recreation, and boots up within time thresholds. Full user-flow functional testing is handled separately via Appium or Flutter Integration Tests.
3. **Explain the Lifecycle Test:** Underlining why we test recreation (`activityRule.scenario.recreate()`) is key. This ensures that if the system kills the host activity due to resource constraints or screen rotation, the app doesn't crash upon restoring its state.
