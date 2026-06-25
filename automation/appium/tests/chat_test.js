/**
 * Chat module tests - TC_APP_019, TC_APP_020
 */
const {
  ensureLoggedIn,
  tapElement,
  typeText,
  captureScreenshot,
  assertTextVisible,
  openCreateGroupDialog,
  openGroup,
  switchGroupTab,
  byAccessibilityId,
  byText,
  testData,
} = require('../helpers/driver');
const { waitForElement, pause } = require('../helpers/wait');

describe('Chat Tests', () => {
  beforeEach(async () => {
    await browser.reloadSession();
    await pause(2000);
    await ensureLoggedIn();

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
    await pause(2000);
  });

  // TC_APP_019: Chat screen opens
  it('TC_APP_019: Chat tab opens in group detail', async () => {
    await switchGroupTab('chatTab');
    await pause(2000);
    await waitForElement(byAccessibilityId('chatInputField'));
    await captureScreenshot('TC_APP_019_chat_tab_open', true);

    const chatInput = byAccessibilityId('chatInputField');
    expect(await chatInput.isDisplayed()).toBe(true);
  });

  // TC_APP_020: Send chat message
  it('TC_APP_020: Send chat message', async () => {
    await switchGroupTab('chatTab');
    await waitForElement(byAccessibilityId('chatInputField'));
    await typeText('chatInputField', testData.chat.message);
    await captureScreenshot('TC_APP_020_message_typed', true);
    await tapElement('sendMessageButton');
    await pause(4000);

    const sentMessage = byText(testData.chat.message);
    await waitForElement(sentMessage, 15000);
    await captureScreenshot('TC_APP_020_message_sent', true);
    expect(await sentMessage.isDisplayed()).toBe(true);
  });
});
