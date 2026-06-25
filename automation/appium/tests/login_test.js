/**
 * Login module tests - TC_APP_001 to TC_APP_004, TC_APP_010
 */
const {
  launchApp,
  tapElement,
  typeText,
  captureScreenshot,
  assertTextVisible,
  loginWithValidUser,
  byAccessibilityId,
  byText,
  testData,
} = require('../helpers/driver');
const { waitForElement, pause } = require('../helpers/wait');

describe('Login Tests', () => {
  beforeEach(async () => {
    await browser.reloadSession();
    await pause(2000);
  });

  // TC_APP_001: App launches successfully
  it('TC_APP_001: App launches successfully', async () => {
    const state = await launchApp();
    await captureScreenshot('TC_APP_001_app_launch', true);

    const onLogin = state === 'login';
    const onHome = state === 'home';
    expect(onLogin || onHome).toBe(true);

    if (onLogin) {
      await waitForElement(byAccessibilityId('loginButton'));
    } else {
      await waitForElement(byAccessibilityId('homeScreen'));
    }
    await captureScreenshot('TC_APP_001_launch_verified', true);
  });

  // TC_APP_002: Login with empty fields
  it('TC_APP_002: Login with empty fields shows validation', async () => {
    await launchApp();
    await tapElement('loginButton');
    await pause(1000);
    await captureScreenshot('TC_APP_002_empty_login', true);

    const validationText = byText('Please enter your email');
    await waitForElement(validationText, 5000);
    expect(await validationText.isDisplayed()).toBe(true);
  });

  // TC_APP_003: Login with invalid email/password
  it('TC_APP_003: Login with invalid credentials fails', async () => {
    await launchApp();
    await typeText('emailField', testData.invalidUser.email);
    await typeText('passwordField', testData.invalidUser.password);
    await tapElement('loginButton');
    await pause(5000);
    await captureScreenshot('TC_APP_003_invalid_login', true);

    const loginButton = byAccessibilityId('loginButton');
    await waitForElement(loginButton);
    expect(await loginButton.isDisplayed()).toBe(true);
  });

  // TC_APP_004: Login with valid test credentials
  it('TC_APP_004: Login with valid credentials reaches home screen', async () => {
    await launchApp();
    await loginWithValidUser();
    await captureScreenshot('TC_APP_004_valid_login_home', true);

    const homeScreen = byAccessibilityId('homeScreen');
    expect(await homeScreen.isDisplayed()).toBe(true);
  });

  // TC_APP_010: Home screen loads after login
  it('TC_APP_010: Home screen loads after login', async () => {
    await launchApp();
    await loginWithValidUser();
    await assertTextVisible('YOUR GROUPS');
    await captureScreenshot('TC_APP_010_home_loaded', true);

    const homeScreen = byAccessibilityId('homeScreen');
    expect(await homeScreen.isDisplayed()).toBe(true);
  });
});
