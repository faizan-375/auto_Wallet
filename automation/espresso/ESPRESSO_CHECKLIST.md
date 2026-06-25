# Espresso Quality Assurance Checklist

This checklist tracks the setup, execution, and packaging stages for Android Espresso integration testing in the **Hisaab-Kitaab-main** mobile app.

---

## 1. Environment & Setup Checklist
* [ ] **Android emulator/device connected**
  * Verify by running `adb devices`. At least one active device or emulator must be listed.
* [ ] **Gradle sync successful**
  * Open the `android` folder in Android Studio or run `gradlew tasks` from terminal to verify the Gradle build model syncs successfully.
* [ ] **Test instrumentation runner configured**
  * Check that `android/app/build.gradle.kts` specifies `testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"` inside `defaultConfig`.
* [ ] **Espresso dependencies added**
  * Ensure the following `androidTestImplementation` blocks exist in `android/app/build.gradle.kts`:
    * `androidx.test.ext:junit:1.1.5`
    * `androidx.test.espresso:espresso-core:3.5.1`
    * `androidx.test:runner:1.5.2`
    * `androidx.test:rules:1.5.0`
* [ ] **MainActivityTest.kt created**
  * Verify that the test class file is created at:
    [android/app/src/androidTest/java/com/example/expenses/MainActivityTest.kt](file:///c:/Users/IBS%20TRADER/Desktop/sqetesting/Hisaab-Kitaab-main/android/app/src/androidTest/java/com/example/expenses/MainActivityTest.kt)

---

## 2. Test Execution Checklist
* [ ] **connectedAndroidTest executed**
  * Run the command:
    * **Windows:** `cd android && .\gradlew.bat connectedAndroidTest`
    * **Unix:** `cd android && ./gradlew connectedAndroidTest`
* [ ] **Test results generated**
  * Check that XML/HTML reports are successfully compiled in:
    `android/app/build/reports/androidTests/connected/`
* [ ] **Execution logs saved**
  * Extract output from terminal console and save it into:
    [sqe_evidence/execution_logs/](file:///c:/Users/IBS%20TRADER/Desktop/sqetesting/Hisaab-Kitaab-main/sqe_evidence/execution_logs/)
* [ ] **Evidence screenshots captured manually if needed**
  * Take snapshots of the app launching/running on the emulator or device and place them under:
    [sqe_evidence/espresso_screenshots/](file:///c:/Users/IBS%20TRADER/Desktop/sqetesting/Hisaab-Kitaab-main/sqe_evidence/espresso_screenshots/)

---

## 3. Review & Deliverables Checklist
* [ ] **Reports aligned**
  * Confirm that `ESPRESSO_AUTOMATION_REPORT.md` is populated with correct execution details and results.
* [ ] **Ready for SQE report**
  * Deliver complete directories under `automation/espresso/` and `sqe_evidence/` to the Quality Assurance team.
