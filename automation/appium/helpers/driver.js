const path = require('path');
const testData = require('./testData');
const { waitForElement, pause, DEFAULT_TIMEOUT } = require('./wait');
const { captureScreenshot, saveLog } = require('./screenshot');

const APK_PATH = path.resolve(
  __dirname,
  '../../../build/app/outputs/flutter-apk/app-debug.apk'
);

/**
 * Select element by Flutter semantics / accessibility id.
 * @param {string} accessibilityId
 */
function byAccessibilityId(accessibilityId) {
  return $(`~${accessibilityId}`);
}

/**
 * Select element by visible text (Android UiSelector fallback).
 * @param {string} text
 */
function byText(text) {
  return $(`android=new UiSelector().textContains("${text}")`);
}

/**
 * Launch app is handled by WDIO capabilities; this waits for app readiness.
 */
async function launchApp() {
  saveLog('Launching app and waiting for login or home screen');
  await pause(3000);

  const loginButton = byAccessibilityId('loginButton');
  const homeScreen = byAccessibilityId('homeScreen');

  try {
    await loginButton.waitForDisplayed({ timeout: DEFAULT_TIMEOUT });
    saveLog('Login screen detected');
    return 'login';
  } catch (_) {
    await homeScreen.waitForDisplayed({ timeout: DEFAULT_TIMEOUT });
    saveLog('Home screen detected (already authenticated)');
    return 'home';
  }
}

/**
 * Tap an element after waiting for it to be displayed.
 * @param {string|import('webdriverio').ChainablePromiseElement} selector
 */
async function tapElement(selector) {
  const element = typeof selector === 'string' ? byAccessibilityId(selector) : selector;
  await waitForElement(element);
  await element.click();
  saveLog(`Tapped element: ${typeof selector === 'string' ? selector : 'custom'}`);
}

/**
 * Clear and type text into a field.
 * @param {string} accessibilityId
 * @param {string} text
 */
async function typeText(accessibilityId, text) {
  const element = byAccessibilityId(accessibilityId);
  await waitForElement(element);
  await element.click();
  await element.clearValue();
  await element.setValue(text);
  saveLog(`Typed into ${accessibilityId}`);
}

/**
 * Assert that text is visible on screen.
 * @param {string} text
 */
async function assertTextVisible(text) {
  const element = byText(text);
  await waitForElement(element);
  const displayed = await element.isDisplayed();
  if (!displayed) {
    throw new Error(`Expected text not visible: ${text}`);
  }
  saveLog(`Verified text visible: ${text}`);
  return element;
}

/**
 * Login with valid test credentials from testData / env vars.
 */
async function loginWithValidUser() {
  saveLog('Attempting login with valid credentials');
  await typeText('emailField', testData.validUser.email);
  await typeText('passwordField', testData.validUser.password);
  await tapElement('loginButton');
  await pause(4000);

  const homeScreen = byAccessibilityId('homeScreen');
  await waitForElement(homeScreen, 20000);
  saveLog('Login successful - home screen visible');
}

/**
 * Ensure user is on home screen (login if needed).
 */
async function ensureLoggedIn() {
  const state = await launchApp();
  if (state === 'login') {
    await loginWithValidUser();
  }
  await waitForElement(byAccessibilityId('homeScreen'));
}

/**
 * Open create group dialog from home screen.
 */
async function openCreateGroupDialog() {
  await tapElement('createGroupButton');
  await waitForElement(byAccessibilityId('groupNameField'));
}

/**
 * Create a group with test data.
 */
async function createTestGroup() {
  await openCreateGroupDialog();
  await typeText('groupNameField', testData.group.name);
  await typeText('groupDescriptionField', testData.group.description);
  await tapElement('createGroupConfirmButton');
  await pause(3000);
  await assertTextVisible(testData.group.name);
}

/**
 * Open first group or group by name from home list.
 * @param {string} groupName
 */
async function openGroup(groupName = testData.group.name) {
  const groupItem = byText(groupName);
  await waitForElement(groupItem);
  await groupItem.click();
  await waitForElement(byAccessibilityId('groupDetailScreen'));
}

/**
 * Switch to a tab on group detail screen.
 * @param {string} tabAccessibilityId
 */
async function switchGroupTab(tabAccessibilityId) {
  await tapElement(tabAccessibilityId);
  await pause(1500);
}

module.exports = {
  APK_PATH,
  byAccessibilityId,
  byText,
  launchApp,
  tapElement,
  typeText,
  captureScreenshot,
  assertTextVisible,
  saveLog,
  loginWithValidUser,
  ensureLoggedIn,
  openCreateGroupDialog,
  createTestGroup,
  openGroup,
  switchGroupTab,
  testData,
};
