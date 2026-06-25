/**
 * Expense module tests - TC_APP_014 to TC_APP_018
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

describe('Expense Tests', () => {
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

  // TC_APP_014: Open add expense tab
  it('TC_APP_014: Open add expense tab', async () => {
    await switchGroupTab('addExpenseTab');
    await waitForElement(byAccessibilityId('expenseTitleField'));
    await captureScreenshot('TC_APP_014_add_expense_tab', true);

    const titleField = byAccessibilityId('expenseTitleField');
    expect(await titleField.isDisplayed()).toBe(true);
  });

  // TC_APP_015: Add expense with valid data
  it('TC_APP_015: Add expense with valid data', async () => {
    await switchGroupTab('addExpenseTab');
    await typeText('expenseTitleField', testData.expense.title);
    await typeText('expenseAmountField', testData.expense.amount);
    await typeText('expenseDescriptionField', testData.expense.description);
    await captureScreenshot('TC_APP_015_expense_form_filled', true);
    await tapElement('addExpenseButton');
    await pause(4000);
    await captureScreenshot('TC_APP_015_expense_added', true);
  });

  // TC_APP_016: Expenses tab displays expense
  it('TC_APP_016: Expenses tab displays expense', async () => {
    await switchGroupTab('addExpenseTab');
    await typeText('expenseTitleField', testData.expense.title);
    await typeText('expenseAmountField', testData.expense.amount);
    await tapElement('addExpenseButton');
    await pause(3000);

    await switchGroupTab('expensesTab');
    await pause(2000);
    const expenseItem = byText(testData.expense.title);
    await waitForElement(expenseItem, 10000);
    await captureScreenshot('TC_APP_016_expense_in_list', true);
    expect(await expenseItem.isDisplayed()).toBe(true);
  });

  // TC_APP_017: Summary tab opens
  it('TC_APP_017: Summary tab opens', async () => {
    await switchGroupTab('summaryTab');
    await pause(2000);
    await captureScreenshot('TC_APP_017_summary_tab', true);

    const summaryText = byText('Total Group Expense');
    await waitForElement(summaryText, 10000);
    expect(await summaryText.isDisplayed()).toBe(true);
  });

  // TC_APP_018: Members tab opens
  it('TC_APP_018: Members tab opens', async () => {
    await switchGroupTab('membersTab');
    await pause(2000);
    await captureScreenshot('TC_APP_018_members_tab', true);

    const membersTab = byAccessibilityId('membersTab');
    expect(await membersTab.isDisplayed()).toBe(true);
  });
});
