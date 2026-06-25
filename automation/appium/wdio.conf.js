const path = require('path');
const fs = require('fs');
const { captureScreenshot, saveLog } = require('./helpers/screenshot');

const projectRoot = path.resolve(__dirname, '../..');
const apkPath = path.resolve(projectRoot, 'build/app/outputs/flutter-apk/app-debug.apk');
const reportsDir = path.resolve(__dirname, 'reports');
const allureResultsDir = path.resolve(reportsDir, 'allure-results');
const evidenceReportsDir = path.resolve(projectRoot, 'sqe_evidence/test_reports');

[reportsDir, allureResultsDir, path.resolve(__dirname, 'screenshots'), path.resolve(__dirname, 'logs')].forEach(
  (dir) => {
    if (!fs.existsSync(dir)) {
      fs.mkdirSync(dir, { recursive: true });
    }
  }
);

exports.config = {
  runner: 'local',
  hostname: '127.0.0.1',
  port: 4723,
  path: '/',
  specs: ['./tests/**/*.js'],
  exclude: [],
  maxInstances: 1,
  capabilities: [
    {
      platformName: 'Android',
      'appium:automationName': 'UiAutomator2',
      'appium:deviceName': process.env.ANDROID_DEVICE_NAME || 'Infinix X6885',
      'appium:app': apkPath,
      'appium:appPackage': 'com.example.expenses',
      'appium:appActivity': 'com.example.expenses.MainActivity',
      'appium:autoGrantPermissions': true,
      'appium:noReset': false,
      'appium:newCommandTimeout': 240,
      'appium:adbExecTimeout': 60000,
    },
  ],
  logLevel: 'info',
  bail: 0,
  baseUrl: '',
  waitforTimeout: 15000,
  connectionRetryTimeout: 120000,
  connectionRetryCount: 3,
  services: [],
  framework: 'mocha',
  reporters: [
    'spec',
    [
      'allure',
      {
        outputDir: allureResultsDir,
        disableWebdriverStepsReporting: false,
        disableWebdriverScreenshotsReporting: false,
      },
    ],
  ],
  mochaOpts: {
    ui: 'bdd',
    timeout: 180000,
  },

  onPrepare() {
    saveLog('=== Appium test session starting ===');
    if (!fs.existsSync(apkPath)) {
      throw new Error(
        `APK not found at ${apkPath}. Run: flutter clean && flutter pub get && flutter build apk --debug`
      );
    }
  },

  beforeTest(test) {
    saveLog(`Starting test: ${test.title}`);
  },

  afterTest: async function (test, context, { error }) {
    const testName = test.title.replace(/\s+/g, '_');
    if (error) {
      saveLog(`Test FAILED: ${test.title} - ${error.message}`);
      await captureScreenshot(`FAIL_${testName}`, true);
    }
  },

  onComplete() {
    saveLog('=== Appium test session complete ===');

    if (fs.existsSync(allureResultsDir)) {
      if (!fs.existsSync(evidenceReportsDir)) {
        fs.mkdirSync(evidenceReportsDir, { recursive: true });
      }
      const timestamp = new Date().toISOString().replace(/[:.]/g, '-');
      const dest = path.join(evidenceReportsDir, `allure-results_${timestamp}`);
      fs.cpSync(allureResultsDir, dest, { recursive: true });
      saveLog(`Allure results copied to ${dest}`);
    }
  },
};
