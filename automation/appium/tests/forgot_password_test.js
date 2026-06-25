/**
 * Forgot password module tests - TC_APP_008, TC_APP_009
 */
const {
  launchApp,
  tapElement,
  typeText,
  captureScreenshot,
  byAccessibilityId,
  byText,
} = require('../helpers/driver');
const { waitForElement, pause } = require('../helpers/wait');

describe('Forgot Password Tests', () => {
  beforeEach(async () => {
    await browser.reloadSession();
    await pause(2000);
    await launchApp();
  });

  // TC_APP_008: Forgot password screen opens
  it('TC_APP_008: Forgot password screen opens', async () => {
    await tapElement('forgotPasswordButton');
    await waitForElement(byAccessibilityId('resetPasswordButton'));
    await captureScreenshot('TC_APP_008_forgot_password_screen', true);

    const resetButton = byAccessibilityId('resetPasswordButton');
    expect(await resetButton.isDisplayed()).toBe(true);
  });

  // TC_APP_009: Forgot password empty email validation
  it('TC_APP_009: Forgot password empty email validation', async () => {
    await tapElement('forgotPasswordButton');
    await waitForElement(byAccessibilityId('resetPasswordButton'));
    await tapElement('resetPasswordButton');
    await pause(1000);
    await captureScreenshot('TC_APP_009_empty_forgot_email', true);

    const validationText = byText('Please enter your email');
    await waitForElement(validationText, 5000);
    expect(await validationText.isDisplayed()).toBe(true);
  });
});
