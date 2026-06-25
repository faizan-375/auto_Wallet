/**
 * Register module tests - TC_APP_005 to TC_APP_007
 */
const {
  launchApp,
  tapElement,
  typeText,
  captureScreenshot,
  byAccessibilityId,
  byText,
  testData,
} = require('../helpers/driver');
const { waitForElement, pause } = require('../helpers/wait');

describe('Register Tests', () => {
  beforeEach(async () => {
    await browser.reloadSession();
    await pause(2000);
    await launchApp();
  });

  async function navigateToRegister() {
    await tapElement('goToRegisterButton');
    await waitForElement(byAccessibilityId('registerButton'));
    await captureScreenshot('register_screen_open', true);
  }

  // TC_APP_005: Navigate to register screen
  it('TC_APP_005: Navigate to register screen', async () => {
    await navigateToRegister();
    const registerButton = byAccessibilityId('registerButton');
    expect(await registerButton.isDisplayed()).toBe(true);
    await captureScreenshot('TC_APP_005_register_screen', true);
  });

  // TC_APP_006: Register with empty fields
  it('TC_APP_006: Register with empty fields shows validation', async () => {
    await navigateToRegister();
    await tapElement('registerButton');
    await pause(1000);
    await captureScreenshot('TC_APP_006_empty_register', true);

    const validationText = byText('Please enter your name');
    await waitForElement(validationText, 5000);
    expect(await validationText.isDisplayed()).toBe(true);
  });

  // TC_APP_007: Register with password mismatch
  it('TC_APP_007: Register with password mismatch shows validation', async () => {
    await navigateToRegister();
    await typeText('registerNameField', 'SQE Test User');
    await typeText('registerEmailField', 'sqe-register@example.com');
    await typeText('registerPasswordField', 'Test@123');
    await typeText('confirmPasswordField', 'Mismatch@123');
    await tapElement('registerButton');
    await pause(1000);
    await captureScreenshot('TC_APP_007_password_mismatch', true);

    const mismatchText = byText('Passwords do not match');
    await waitForElement(mismatchText, 5000);
    expect(await mismatchText.isDisplayed()).toBe(true);
  });
});
