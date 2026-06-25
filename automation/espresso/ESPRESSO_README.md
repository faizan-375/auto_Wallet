# Espresso Automated Testing README

This document describes how to configure, build, and run the Android Espresso instrumentation tests for the **Hisaab-Kitaab-main** application.

---

## 1. Purpose
The purpose of the Espresso suite is to run Android-side instrumentation tests to verify:
1. Stability of the shell application container (`MainActivity`).
2. Verification of Android-specific packaging structure (`com.example.expenses`).
3. App boot validation (app does not crash during launch).
4. Window root/decor view visibility check.
5. Back press behavior stability.
6. Android screen/activity lifecycle recreation behavior.
7. Verification that startup completes in under 5 seconds.

---

## 2. Prerequisites
Before executing these tests, make sure you have the following installed and configured:
* **Flutter SDK** (compatible with version 3.9.2 or higher, as defined in `pubspec.yaml`).
* **Android SDK** (with Build-Tools and Platform-Tools configured in your system `PATH`).
* **Java Development Kit (JDK)** (version 11 or higher, matching the Gradle build configuration).
* **Android Emulator** or a physical Android device with **USB Debugging** enabled.

---

## 3. How to Connect Emulator/Device
1. Start your Android Emulator via Android Studio or command-line (`emulator -avd <avd_name>`).
2. Alternatively, connect a physical Android device with USB debugging enabled.
3. Open a terminal and run the following command to verify the connection:
   ```bash
   adb devices
   ```
   *Example Output:*
   ```text
   List of devices attached
   emulator-5554   device
   ```

---

## 4. How to Run Espresso Tests
Follow these steps in order to clean the project, acquire Flutter dependencies, compile the debug APK, and launch the tests.

### Step A: Clean and Fetch Flutter Dependencies
```bash
flutter clean
flutter pub get
```

### Step B: Build Debug APK
Build the debug version of the Flutter app to ensure all native wrappers are updated:
```bash
flutter build apk --debug
```

### Step C: Execute Android Instrumented Tests
Run the test runner command depending on your operating system.

#### Windows (PowerShell/CMD):
```powershell
cd android
.\gradlew.bat connectedAndroidTest
```

#### macOS/Linux (Bash/Zsh):
```bash
cd android
./gradlew connectedAndroidTest
```

---

## 5. Where Test Results Appear
* **HTML & XML Reports:**
  Once execution completes, Gradle generates standard Android JUnit test reports. They are stored at:
  [android/app/build/reports/androidTests/connected/index.html](file:///c:/Users/IBS%20TRADER/Desktop/sqetesting/Hisaab-Kitaab-main/android/app/build/reports/androidTests/connected/)
* **Local SQE Report Location:**
  Please copy the contents of the report folder or link the generated test results to:
  [sqe_evidence/test_reports/](file:///c:/Users/IBS%20TRADER/Desktop/sqetesting/Hisaab-Kitaab-main/sqe_evidence/test_reports/)

---

## 6. Where Screenshots & Evidence Should Be Saved
* **Screenshots:**
  Because Flutter renders onto a single canvas widget, automatic screenshot capturing of inner widgets using native Espresso APIs (like `screengrab` or `takeScreenshot`) only captures the outer layout canvas wrapper.
  * Capturing actual state changes should be done **manually** from the Android emulator or physical device.
  * Save manual screenshots in:
    [sqe_evidence/espresso_screenshots/](file:///c:/Users/IBS%20TRADER/Desktop/sqetesting/Hisaab-Kitaab-main/sqe_evidence/espresso_screenshots/)
* **Execution Logs:**
  Console output/logs should be saved to:
  [sqe_evidence/execution_logs/](file:///c:/Users/IBS%20TRADER/Desktop/sqetesting/Hisaab-Kitaab-main/sqe_evidence/execution_logs/)

---

## 7. Troubleshooting
* **Issue: "No devices connected"**
  * Run `adb kill-server` followed by `adb start-server`, then check `adb devices`. Make sure USB debugging is authorized on the target device.
* **Issue: Gradle Build Fails (Kotlin DSL Error / Classpath issues)**
  * Ensure your JDK version is compatible (JDK 11 is specified in `build.gradle.kts`). Run `java -version` to verify.
  * Run `cd android` and then `.\gradlew clean` to reset the Gradle build cache.
* **Issue: App Crashes Due to Firebase Initialization**
  * The Flutter app uses Firebase. Ensure that a valid `google-services.json` exists in `android/app/google-services.json` (do not commit production keys).
  * The debug/testing environment should mock or ignore database fetches, or use the Firebase Emulator Suite if full operations are being validated.
