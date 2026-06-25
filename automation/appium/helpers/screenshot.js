const fs = require('fs');
const path = require('path');

const SCREENSHOTS_DIR = path.resolve(__dirname, '../screenshots');
const EVIDENCE_DIR = path.resolve(__dirname, '../../../sqe_evidence/appium_screenshots');
const LOGS_DIR = path.resolve(__dirname, '../logs');
const EVIDENCE_LOGS_DIR = path.resolve(__dirname, '../../../sqe_evidence/execution_logs');

function ensureDir(dirPath) {
  if (!fs.existsSync(dirPath)) {
    fs.mkdirSync(dirPath, { recursive: true });
  }
}

/**
 * Capture screenshot and optionally copy to SQE evidence folder.
 * @param {string} name Base filename without extension
 * @param {boolean} copyToEvidence
 */
async function captureScreenshot(name, copyToEvidence = true) {
  ensureDir(SCREENSHOTS_DIR);
  const timestamp = new Date().toISOString().replace(/[:.]/g, '-');
  const safeName = name.replace(/[^a-zA-Z0-9_-]/g, '_');
  const filename = `${safeName}_${timestamp}.png`;
  const filePath = path.join(SCREENSHOTS_DIR, filename);

  await browser.saveScreenshot(filePath);

  if (copyToEvidence) {
    copyScreenshotToEvidence(filePath, filename);
  }

  return filePath;
}

/**
 * Copy a screenshot file to sqe_evidence/appium_screenshots.
 * @param {string} sourcePath
 * @param {string} filename
 */
function copyScreenshotToEvidence(sourcePath, filename) {
  ensureDir(EVIDENCE_DIR);
  const destPath = path.join(EVIDENCE_DIR, filename);
  fs.copyFileSync(sourcePath, destPath);
  return destPath;
}

/**
 * Append a log line to automation and evidence log files.
 * @param {string} message
 */
function saveLog(message) {
  ensureDir(LOGS_DIR);
  ensureDir(EVIDENCE_LOGS_DIR);

  const timestamp = new Date().toISOString();
  const line = `[${timestamp}] ${message}\n`;
  const logFile = path.join(LOGS_DIR, 'appium-test.log');
  const evidenceLogFile = path.join(EVIDENCE_LOGS_DIR, 'appium-test.log');

  fs.appendFileSync(logFile, line);
  fs.appendFileSync(evidenceLogFile, line);
}

module.exports = {
  captureScreenshot,
  copyScreenshotToEvidence,
  saveLog,
  SCREENSHOTS_DIR,
  EVIDENCE_DIR,
};
