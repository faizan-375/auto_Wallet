/**
 * Group module tests - TC_APP_011 to TC_APP_013
 */
const {
  ensureLoggedIn,
  tapElement,
  typeText,
  captureScreenshot,
  assertTextVisible,
  openCreateGroupDialog,
  openGroup,
  byAccessibilityId,
  testData,
} = require('../helpers/driver');
const { waitForElement, pause } = require('../helpers/wait');

describe('Group Tests', () => {
  beforeEach(async () => {
    await browser.reloadSession();
    await pause(2000);
    await ensureLoggedIn();
  });

  // TC_APP_011: Create group dialog opens
  it('TC_APP_011: Create group dialog opens', async () => {
    await openCreateGroupDialog();
    await captureScreenshot('TC_APP_011_create_group_dialog', true);

    const groupNameField = byAccessibilityId('groupNameField');
    expect(await groupNameField.isDisplayed()).toBe(true);
  });

  // TC_APP_012: Create group with valid data
  it('TC_APP_012: Create group with valid data', async () => {
    await openCreateGroupDialog();
    await typeText('groupNameField', testData.group.name);
    await typeText('groupDescriptionField', testData.group.description);
    await captureScreenshot('TC_APP_012_group_form_filled', true);
    await tapElement('createGroupConfirmButton');
    await pause(3000);
    await assertTextVisible(testData.group.name);
    await captureScreenshot('TC_APP_012_group_created', true);
  });

  // TC_APP_013: Open group detail screen
  it('TC_APP_013: Open group detail screen', async () => {
    try {
      await assertTextVisible(testData.group.name);
    } catch (_) {
      await openCreateGroupDialog();
      await typeText('groupNameField', testData.group.name);
      await typeText('groupDescriptionField', testData.group.description);
      await tapElement('createGroupConfirmButton');
      await pause(3000);
    }

    await openGroup(testData.group.name);
    await captureScreenshot('TC_APP_013_group_detail', true);

    const groupDetail = byAccessibilityId('groupDetailScreen');
    expect(await groupDetail.isDisplayed()).toBe(true);
  });
});
