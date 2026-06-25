# Appium SQE Execution Checklist

Use this checklist before submitting SQE evidence.

## Pre-execution

- [ ] APK built successfully (`flutter build apk --debug`)
- [ ] APK copied to `sqe_evidence/apk/`
- [ ] Android emulator started **or** real device connected (`adb devices`)
- [ ] Firebase test user created and credentials set (`TEST_EMAIL`, `TEST_PASSWORD`)
- [ ] Appium server started (`appium` on port 4723)
- [ ] Node dependencies installed (`cd automation/appium && npm install`)

## Test execution

- [ ] Login tests executed (`npm run test:login`)
- [ ] Register tests executed (`npm run test:register`)
- [ ] Forgot password tests executed (`npm run test:forgot`)
- [ ] Group tests executed (`npm run test:group`)
- [ ] Expense tests executed (`npm run test:expense`)
- [ ] Chat tests executed (`npm run test:chat`)
- [ ] Profile tests executed (`npm run test:profile`)
- [ ] Logout tests executed (`npm run test:logout`)
- [ ] Full suite executed (`npm run test`) — optional

## Evidence & reporting

- [ ] Screenshots captured in `automation/appium/screenshots/`
- [ ] Screenshots copied to `sqe_evidence/appium_screenshots/`
- [ ] Execution logs present in `sqe_evidence/execution_logs/`
- [ ] Allure report generated (`npm run report`)
- [ ] Report results copied to `sqe_evidence/test_reports/`
- [ ] `APPIUM_AUTOMATION_REPORT.md` test table updated with Actual Result / Status
- [ ] Device details filled in report Section 7

## Submission readiness

- [ ] Evidence copied and verified
- [ ] Known limitations documented
- [ ] Ready for SQE submission

---

**Notes:** Date of execution: _______________  
**Executor:** _______________  
**Device used:** _______________
