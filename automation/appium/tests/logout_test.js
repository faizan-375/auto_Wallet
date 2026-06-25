/**
 * Logout module tests - TC_APP_022
 */
const {
  ensureLoggedIn,
  tapElement,
  captureScreenshot,
  byAccessibilityId,
  byText,
} = require('../helpers/driver');
const { waitForElement, pause } = require('../helpers/wait');

describe('Logout Tests', () => {
  beforeEach(async () => {
    await browser.reloadSession();
    await pause(2000);
    await ensureLoggedIn();
  });

  // TC_APP_022: Logout works
  it('TC_APP_022: Logout returns user to login screen', async () => {
    await tapElement('profileButton');
    await waitForElement(byAccessibilityId('profileScreen'));
    await captureScreenshot('TC_APP_022_before_logout', true);

    await tapElement('logoutButton');
    await pause(1000);

    const confirmButton = byText('Sign Out');
    await waitForElement(confirmButton, 5000);
    await confirmButton.click();
    await pause(4000);
    await captureScreenshot('TC_APP_022_after_logout', true);

    const loginButton = byAccessibilityId('loginButton');
    await waitForElement(loginButton, 15000);
    expect(await loginButton.isDisplayed()).toBe(true);
  });
});
