import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/group_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../models/balance_model.dart';
import '../../../models/expense_model.dart';
import '../../../models/user_model.dart';
import '../../../theme/auto_wallet_theme.dart';
import '../../../utils/currency_formatter.dart';
import '../../../widgets/auto_wallet_brand.dart';
import '../payment_history_screen.dart';

class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key});

  @override
  Widget build(BuildContext context) {
    final groupProvider = Provider.of<GroupProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUser = authProvider.currentUser;
    final balance = groupProvider.groupBalance;
    final expenses = groupProvider.expenses;

    if (balance == null || currentUser == null) {
      return const AutoWalletEmptyState(
        icon: Icons.account_balance_wallet_rounded,
        title: 'No summary yet',
        message: 'Add expenses to see who paid extra and who needs to settle.',
      );
    }

    // Calculate Cycle Data for the group
    final groupCycleData = _getGroupCycleData(groupProvider);

    // Filter Pending Settlements
    final pendingSettlements = expenses
        .where(
          (e) =>
              e.category == ExpenseCategory.settlement &&
              e.status == ExpenseStatus.pending,
        )
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTotalExpenseCard(context, groupCycleData.totalVolume),

          if (pendingSettlements.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              'Pending Verifications',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...pendingSettlements.map(
              (e) => _buildPendingSettlementCard(
                context,
                e,
                currentUser.userId,
                groupProvider,
              ),
            ),
          ],

          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Settlements',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.history, color: Colors.blue),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PaymentHistoryScreen(),
                    ),
                  );
                },
                tooltip: 'Payment History',
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (balance.settlements.isEmpty)
            const Text('All settled up!', style: TextStyle(color: Colors.grey))
          else
            ...balance.settlements.map(
              (s) => _buildSettlementCard(
                context,
                s,
                currentUser.userId,
                groupProvider,
              ),
            ),

          const SizedBox(height: 24),
          Text(
            'Member Balances',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...balance.memberBalances.map(
            (m) => _buildMemberBalanceCard(context, m, groupProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalExpenseCard(BuildContext context, double total) {
    return AutoWalletPanel(
      gradient: AutoWalletTheme.primaryGradient,
      border: Border.all(color: Colors.white12),
      padding: const EdgeInsets.all(22),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              gradient: AutoWalletTheme.actionGradient,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.calculate_rounded,
              color: AutoWalletTheme.ink,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total group expense',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  CurrencyFormatter.format(total),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingSettlementCard(
    BuildContext context,
    ExpenseModel expense,
    String currentUserId,
    GroupProvider provider,
  ) {
    final isReceiver = expense.involvedUsers.contains(currentUserId);
    final isSender = expense.paidBy == currentUserId;
    final senderName = provider.members
        .firstWhere(
          (m) => m.userId == expense.paidBy,
          orElse: () => UserModel(userId: '', name: 'Unknown', email: ''),
        )
        .name;

    if (!isReceiver && !isSender) return const SizedBox.shrink();

    return Card(
      color: Colors.amber.shade50.withValues(alpha: 0.5),
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.amber.shade200, width: 1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.history_edu_outlined,
                    color: Colors.amber,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isReceiver
                            ? '$senderName sent a payment'
                            : 'Sent to verification',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        'Awaiting your confirmation',
                        style: TextStyle(
                          color: Colors.amber.shade900,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  CurrencyFormatter.format(expense.amount),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
            if (isReceiver) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _handleSettlementAction(
                        context,
                        expense,
                        ExpenseStatus.rejected,
                        provider,
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Decline'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _handleSettlementAction(
                        context,
                        expense,
                        ExpenseStatus.completed,
                        provider,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Accept'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSettlementCard(
    BuildContext context,
    Settlement settlement,
    String currentUserId,
    GroupProvider provider,
  ) {
    final isDebtor = settlement.fromUserId == currentUserId;

    // Link to the specific logic for this pair
    final cycleData = _getPairCycleData(
      provider,
      settlement.fromUserId,
      settlement.toUserId,
    );

    // Check for pending settlements sent from this debtor to this creditor
    final pendingExpense = provider.expenses
        .where(
          (e) =>
              e.category == ExpenseCategory.settlement &&
              e.status == ExpenseStatus.pending &&
              e.paidBy == settlement.fromUserId &&
              e.involvedUsers.contains(settlement.toUserId),
        )
        .fold<ExpenseModel?>(
          null,
          (prev, curr) =>
              (prev == null || curr.date.isAfter(prev.date)) ? curr : prev,
        );

    final hasPending = pendingExpense != null;
    final pendingAmount = hasPending ? pendingExpense.amount : 0.0;

    // Remaining balance for the UI = Current completed balance - any pending payment.
    final remainingAmount = settlement.amount - pendingAmount;

    // Total cut/progress = completed settlements + pending payment.
    final totalCut = cycleData.totalSettled + pendingAmount;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: const Color(0xFFF1F5F9).withValues(alpha: 0.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: InkWell(
        onTap: () =>
            _showSettlementDetailsDialog(context, settlement, provider),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.sync_alt, color: Colors.blue, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${settlement.fromUserName} → ${settlement.toUserName}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const Text(
                      'Tap to view details',
                      style: TextStyle(color: Colors.grey, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (totalCut > 0.01) ...[
                    Text(
                      'Paid: ${CurrencyFormatter.format(totalCut)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        decoration: TextDecoration.lineThrough,
                        decorationThickness: 2,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    'Remaining: ${CurrencyFormatter.format(remainingAmount)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: hasPending ? Colors.orange[800] : Colors.blue,
                    ),
                  ),
                  if (hasPending)
                    Text(
                      'Pending confirm',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.orange[800],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  if (isDebtor) ...[
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: hasPending
                          ? null
                          : () => _showPayDialog(context, settlement, provider),
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        backgroundColor: hasPending
                            ? Colors.grey[100]
                            : const Color(0xFF0F172A),
                        foregroundColor: hasPending
                            ? Colors.grey[500]
                            : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        hasPending ? 'Pending' : 'Pay',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSettlementDetailsDialog(
    BuildContext context,
    Settlement settlement,
    GroupProvider provider,
  ) {
    // 1. Find the date of the LAST completed settlement between these two users
    final lastSettlementDate = provider.expenses
        .where(
          (e) =>
              e.category == ExpenseCategory.settlement &&
              e.status == ExpenseStatus.completed &&
              ((e.paidBy == settlement.fromUserId &&
                      e.involvedUsers.contains(settlement.toUserId)) ||
                  (e.paidBy == settlement.toUserId &&
                      e.involvedUsers.contains(settlement.fromUserId))),
        )
        .map((e) => e.date)
        .fold<DateTime?>(
          null,
          (max, current) => max == null || current.isAfter(max) ? current : max,
        );

    // 2. Only show expenses after that legacy settlement (Current Balance items)
    final sharedExpenses = provider.expenses.where((e) {
      if (e.category == ExpenseCategory.settlement) return false;
      if (e.status != ExpenseStatus.completed) return false;

      // Recipient paid, sender was involved
      final isDirectInteraction =
          (e.paidBy == settlement.toUserId &&
          e.involvedUsers.contains(settlement.fromUserId));

      if (lastSettlementDate != null) {
        return isDirectInteraction && e.date.isAfter(lastSettlementDate);
      }
      return isDirectInteraction;
    }).toList()..sort((a, b) => b.date.compareTo(a.date));

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: MediaQuery.of(context).size.width * 0.85,
            maxWidth: MediaQuery.of(context).size.width * 0.95,
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Color(0xFF335C81),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.white, size: 24),
                    SizedBox(width: 12),
                    Text(
                      'Settlement Details',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // From/To Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _buildDialogRow('From:', settlement.fromUserName),
                            const SizedBox(height: 8),
                            _buildDialogRow('To:', settlement.toUserName),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(color: Colors.grey),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total Amount:',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  CurrencyFormatter.format(settlement.amount),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),
                      const Text(
                        'Expense Breakdown:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 12),

                      if (sharedExpenses.isEmpty)
                        const Text(
                          'No direct shared expenses found.',
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        )
                      else
                        ...sharedExpenses.map((e) {
                          final perPerson =
                              e.amount /
                              (e.involvedUsers.isEmpty
                                  ? provider.members.length
                                  : e.involvedUsers.length);

                          return Card(
                            elevation: 0,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: Colors.grey.withValues(alpha: 0.1),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        e.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        CurrencyFormatter.format(e.amount),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  _buildSmallRow(
                                    'Paid by:',
                                    provider.members
                                        .firstWhere(
                                          (m) => m.userId == e.paidBy,
                                          orElse: () => UserModel(
                                            userId: '',
                                            name: 'Unknown',
                                            email: '',
                                          ),
                                        )
                                        .name,
                                  ),
                                  _buildSmallRow(
                                    'Split among:',
                                    '${e.involvedUsers.isEmpty ? provider.members.length : e.involvedUsers.length} people',
                                  ),
                                  _buildSmallRow(
                                    'Per person:',
                                    CurrencyFormatter.format(perPerson),
                                  ),
                                  const Divider(),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Your share',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        CurrencyFormatter.format(perPerson),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).pop();
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFF1F5F9),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Close',
                        style: TextStyle(
                          color: Color(0xFF335C81),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDialogRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(value),
      ],
    );
  }

  Widget _buildSmallRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text(value, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildMemberBalanceCard(
    BuildContext context,
    MemberBalance balance,
    GroupProvider provider,
  ) {
    final isPositive = balance.balance > 0.01;
    final isNegative = balance.balance < -0.01;

    // Calculate details for the "Active Cycle" (since last zero-out)
    final cycle = _getMemberCycleData(provider, balance.userId);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: CircleAvatar(
            backgroundColor: isPositive
                ? Colors.green.withValues(alpha: 0.1)
                : (isNegative
                      ? Colors.red.withValues(alpha: 0.1)
                      : Colors.grey.withValues(alpha: 0.1)),
            child: Icon(
              isPositive
                  ? Icons.arrow_upward
                  : (isNegative ? Icons.arrow_downward : Icons.check),
              color: isPositive
                  ? Colors.green
                  : (isNegative ? Colors.red : Colors.grey),
              size: 20,
            ),
          ),
          title: Text(
            balance.userName,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          subtitle: Text(
            isPositive
                ? 'Receives ${CurrencyFormatter.format(balance.balance)}'
                : (isNegative
                      ? 'Payable ${CurrencyFormatter.format(balance.balance.abs())}'
                      : 'Settled'),
            style: TextStyle(
              color: isPositive
                  ? Colors.green
                  : (isNegative ? Colors.red : Colors.grey),
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                children: [
                  const Divider(),
                  const SizedBox(height: 4),
                  const Center(
                    child: Text(
                      'Tap to see individual history in settlements',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const SizedBox(height: 8),
                  _buildBalanceRow(
                    'Spent on Expenses:',
                    CurrencyFormatter.format(cycle.paid),
                    isBold: true,
                  ),
                  _buildBalanceRow(
                    'Per Head:',
                    CurrencyFormatter.format(cycle.share),
                    color: Colors.blue,
                  ),

                  // Settlement Progress (Strikethrough "Paid")
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Paid:',
                        style: TextStyle(fontSize: 13, color: Colors.grey),
                      ),
                      Text(
                        CurrencyFormatter.format(
                          isPositive
                              ? cycle.settlementsReceived
                              : cycle.settlementsMade,
                        ),
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                          decoration: TextDecoration.lineThrough,
                          decorationThickness: 1.5,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),
                  const Divider(),
                  const SizedBox(height: 8),
                  _buildBalanceRow(
                    isPositive ? 'Remaining to Receive:' : 'Remaining to Pay:',
                    CurrencyFormatter.format(balance.balance.abs()),
                    color: isPositive ? Colors.green : Colors.red,
                    isBold: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- CYCLE LOGIC HELPERS ---

  _MemberCycleData _getMemberCycleData(GroupProvider provider, String userId) {
    final expenses =
        provider.expenses
            .where((e) => e.status == ExpenseStatus.completed)
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    final memberCount = provider.members.length;

    // 1. Find the last point where the user's balance was effectively zero.
    double runningBalance = 0;
    DateTime? lastZeroDate;

    for (var e in expenses) {
      double effect = 0;
      if (e.category == ExpenseCategory.settlement) {
        if (e.paidBy == userId) {
          effect = e.amount;
        } else if (e.involvedUsers.contains(userId)) {
          effect = -e.amount;
        }
      } else {
        final share =
            e.amount /
            (e.involvedUsers.isEmpty ? memberCount : e.involvedUsers.length);
        if (e.paidBy == userId) {
          effect = e.amount - (e.involvedUsers.contains(userId) ? share : 0);
        } else if (e.involvedUsers.contains(userId)) {
          effect = -share;
        }
      }
      runningBalance += effect;
      if (runningBalance.abs() < 0.1) {
        lastZeroDate = e.date;
      }
    }

    // 2. Sum everything AFTER that zero date.
    double cyclePaid = 0;
    double cycleShare = 0;
    double cycleSettlementsMade = 0;
    double cycleSettlementsReceived = 0;

    for (var e in expenses) {
      if (lastZeroDate != null &&
          (e.date.isBefore(lastZeroDate) ||
              e.date.isAtSameMomentAs(lastZeroDate))) {
        continue;
      }

      if (e.category == ExpenseCategory.settlement) {
        if (e.paidBy == userId) {
          cycleSettlementsMade += e.amount;
        } else if (e.involvedUsers.contains(userId)) {
          cycleSettlementsReceived += e.amount;
        }
      } else {
        if (e.paidBy == userId) cyclePaid += e.amount;
        if (e.involvedUsers.contains(userId)) {
          cycleShare +=
              e.amount /
              (e.involvedUsers.isEmpty ? memberCount : e.involvedUsers.length);
        }
      }
    }

    return _MemberCycleData(
      paid: cyclePaid,
      share: cycleShare,
      settlementsMade: cycleSettlementsMade,
      settlementsReceived: cycleSettlementsReceived,
    );
  }

  _PairCycleData _getPairCycleData(
    GroupProvider provider,
    String fromId,
    String toId,
  ) {
    final expenses =
        provider.expenses
            .where((e) => e.status == ExpenseStatus.completed)
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    final memberCount = provider.members.length;

    double runningBalance =
        0; // Net balance between fromId and toId (Positive means 'toId' owes 'fromId')
    double cycleSettled = 0;

    for (var e in expenses) {
      double effect = 0;
      bool relevant = false;

      if (e.category == ExpenseCategory.settlement) {
        if (e.paidBy == fromId && e.involvedUsers.contains(toId)) {
          effect = e.amount; // Debtor paid Creditor
          relevant = true;
        } else if (e.paidBy == toId && e.involvedUsers.contains(fromId)) {
          effect = -e.amount; // Creditor paid Debtor (refund/back-settlement)
          relevant = true;
        }
      } else {
        final share =
            e.amount /
            (e.involvedUsers.isEmpty ? memberCount : e.involvedUsers.length);
        if (e.paidBy == fromId && e.involvedUsers.contains(toId)) {
          effect = -share; // From paid, To owes their share
          relevant = true;
        } else if (e.paidBy == toId && e.involvedUsers.contains(fromId)) {
          effect = share; // To paid, From owes their share
          relevant = true;
        }
      }

      if (relevant) {
        runningBalance += effect;
        if (runningBalance.abs() < 0.1) {
          cycleSettled = 0;
        } else {
          if (e.category == ExpenseCategory.settlement && e.paidBy == fromId) {
            cycleSettled += e.amount;
          }
        }
      }
    }
    return _PairCycleData(totalSettled: cycleSettled);
  }

  _GroupCycleData _getGroupCycleData(GroupProvider provider) {
    final expenses =
        provider.expenses
            .where((e) => e.status == ExpenseStatus.completed)
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));

    // Simplification: Cycle starts after the group was last fully settled
    // Here we just show the volume of all expenses that haven't been factored out yet.
    // For the top card, the user's preference is the total of the current cycle.

    double volume = 0;
    // For group total, we show all non-settlement expenses in the current global cycle
    // We'll calculate the latest expenses where the group hasn't been fully squared
    for (var e in expenses) {
      if (e.category != ExpenseCategory.settlement) {
        volume += e.amount;
      } else {
        // This is a simplified check. A true "global zero" is rare.
        // We check if this settlement cleared some significant debt history.
      }
    }
    // Optimization: If the current group balance is very low, the cycle might be starting fresh
    if (provider.groupBalance?.totalGroupExpense == 0) volume = 0;

    return _GroupCycleData(totalVolume: volume);
  }

  Widget _buildBalanceRow(
    String label,
    String value, {
    Color? color,
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14)),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: color,
          ),
        ),
      ],
    );
  }

  Future<void> _handleSettlementAction(
    BuildContext context,
    ExpenseModel expense,
    ExpenseStatus status,
    GroupProvider provider,
  ) async {
    final updatedExpense = expense.copyWith(status: status);
    await provider.updateExpense(updatedExpense);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == ExpenseStatus.completed
                ? 'Payment confirmed!'
                : 'Payment rejected',
          ),
          backgroundColor: status == ExpenseStatus.completed
              ? Colors.green
              : Colors.red,
        ),
      );
    }
  }

  void _showPayDialog(
    BuildContext context,
    Settlement settlement,
    GroupProvider provider,
  ) {
    final toUser = provider.members.firstWhere(
      (m) => m.userId == settlement.toUserId,
      orElse: () => UserModel(userId: '', name: 'Unknown', email: ''),
    );
    final refController = TextEditingController();
    final amountController = TextEditingController(
      text: settlement.amount.toStringAsFixed(0),
    );
    bool isFullPay = true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.payments_outlined,
                  color: Colors.blue,
                  size: 28,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Confirm Payment',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              Text(
                'Settling up with ${settlement.toUserName}',
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                // Payment Type Toggle
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            isFullPay = true;
                            amountController.text = settlement.amount
                                .toStringAsFixed(0);
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: isFullPay
                                  ? Colors.white
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: isFullPay
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.05,
                                        ),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: const Center(
                              child: Text(
                                'Full Pay',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => isFullPay = false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: !isFullPay
                                  ? Colors.white
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: !isFullPay
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.05,
                                        ),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: const Center(
                              child: Text(
                                'Variable Pay',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Amount Field
                const Text(
                  'Amount to Pay',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: amountController,
                  enabled: !isFullPay,
                  onChanged: (value) => setState(() {}),
                  keyboardType: TextInputType.number,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isFullPay ? Colors.grey[700] : Colors.blue,
                  ),
                  decoration: InputDecoration(
                    prefixText: 'PKR ',
                    filled: true,
                    fillColor: isFullPay ? Colors.grey[50] : Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[200]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: Colors.blue,
                        width: 2,
                      ),
                    ),
                  ),
                ),
                if (!isFullPay) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Balance remaining: PKR ${(settlement.amount - (double.tryParse(amountController.text) ?? 0)).toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.orange[800],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                if (toUser.bankDetails != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.account_balance,
                              size: 16,
                              color: Colors.blue,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'BANK DETAILS',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                                letterSpacing: 1,
                                color: Colors.blue[800],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          toUser.bankDetails!.bankName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          toUser.bankDetails!.accountTitle,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SelectableText(
                              toUser.bankDetails!.accountNumber,
                              style: const TextStyle(
                                fontFamily: 'Monospace',
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            Icon(Icons.copy, size: 16, color: Colors.grey[400]),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                const Text(
                  'TRANSACTION INFO',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    letterSpacing: 1,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: refController,
                  decoration: InputDecoration(
                    hintText: 'Reference ID / Note',
                    hintStyle: const TextStyle(fontSize: 13),
                    prefixIcon: const Icon(Icons.receipt_long, size: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final amountRaw = double.tryParse(amountController.text) ?? 0;
                if (amountRaw <= 0) return;

                final expense = ExpenseModel(
                  expenseId: '',
                  title: 'Payment to ${settlement.toUserName}',
                  amount: amountRaw,
                  category: ExpenseCategory.settlement,
                  paidBy: settlement.fromUserId,
                  involvedUsers: [settlement.toUserId],
                  date: DateTime.now(),
                  createdAt: DateTime.now(),
                  groupId: provider.currentGroup!.groupId,
                  status: ExpenseStatus.pending,
                  transactionReference: refController.text.trim(),
                );

                await provider.addExpense(expense);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'PKR ${amountRaw.toStringAsFixed(0)} marked as sent. Balance will update after confirmation.',
                      ),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Mark as Sent',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberCycleData {
  final double paid;
  final double share;
  final double settlementsMade;
  final double settlementsReceived;
  _MemberCycleData({
    required this.paid,
    required this.share,
    required this.settlementsMade,
    required this.settlementsReceived,
  });
}

class _PairCycleData {
  final double totalSettled;
  _PairCycleData({required this.totalSettled});
}

class _GroupCycleData {
  final double totalVolume;
  _GroupCycleData({required this.totalVolume});
}
