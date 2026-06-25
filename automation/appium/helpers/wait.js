/**
 * Wait utilities for Appium / WebdriverIO tests.
 */

const DEFAULT_TIMEOUT = 15000;

/**
 * Wait for an element to be displayed.
 * @param {import('webdriverio').ChainablePromiseElement} element
 * @param {number} timeoutMs
 */
async function waitForElement(element, timeoutMs = DEFAULT_TIMEOUT) {
  await element.waitForDisplayed({ timeout: timeoutMs });
  return element;
}

/**
 * Wait for an element to exist in the DOM tree.
 * @param {import('webdriverio').ChainablePromiseElement} element
 * @param {number} timeoutMs
 */
async function waitForExist(element, timeoutMs = DEFAULT_TIMEOUT) {
  await element.waitForExist({ timeout: timeoutMs });
  return element;
}

/**
 * Pause execution for a fixed duration (use sparingly).
 * @param {number} ms
 */
async function pause(ms) {
  await driver.pause(ms);
}

module.exports = {
  DEFAULT_TIMEOUT,
  waitForElement,
  waitForExist,
  pause,
};
