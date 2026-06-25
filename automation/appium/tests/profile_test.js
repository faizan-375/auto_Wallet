/**
 * Profile module tests - TC_APP_021
 */
const {
  ensureLoggedIn,
  tapElement,
  captureScreenshot,
  byAccessibilityId,
  byText,
} = require('../helpers/driver');
const { waitForElement, pause } = require('../helpers/wait');

describe('Profile Tests', () => {
  beforeEach(async () => {
    await browser.reloadSession();
    await pause(2000);
    await ensureLoggedIn();
  });

  // TC_APP_021: Profile screen opens
  it('TC_APP_021: Profile screen opens', async () => {
    await tapElement('profileButton');
    await waitForElement(byAccessibilityId('profileScreen'));
    await captureScreenshot('TC_APP_021_profile_screen', true);

    const profileScreen = byAccessibilityId('profileScreen');
    expect(await profileScreen.isDisplayed()).toBe(true);

    const personalSettings = byText('PERSONAL SETTINGS');
    await waitForElement(personalSettings, 10000);
    expect(await personalSettings.isDisplayed()).toBe(true);
  });
});
