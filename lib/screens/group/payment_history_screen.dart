import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/group_provider.dart';
import '../../models/expense_model.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import '../../theme/auto_wallet_theme.dart';
import '../../widgets/auto_wallet_brand.dart';

class PaymentHistoryScreen extends StatelessWidget {
  const PaymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final groupProvider = Provider.of<GroupProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final members = groupProvider.members;

    final currentUser = authProvider.currentUser;

    // Filter all settlements where current user is involved
    final settlements =
        groupProvider.expenses
            .where(
              (e) =>
                  e.category == ExpenseCategory.settlement &&
                  (e.paidBy == currentUser?.userId ||
                      e.involvedUsers.contains(currentUser?.userId)),
            )
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date)); // Sort by date desc

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settlement history'),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AutoWalletTheme.primaryGradient,
          ),
        ),
      ),
      body: settlements.isEmpty
          ? const AutoWalletEmptyState(
              icon: Icons.history_rounded,
              title: 'No settlements found',
              message: 'Payments you send or receive will appear here.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: settlements.length,
              itemBuilder: (context, index) {
                final expense = settlements[index];
                final isSent = expense.paidBy == currentUser?.userId;

                UserModel? otherUser;
                final otherUserId = isSent
                    ? (expense.involvedUsers.isNotEmpty
                          ? expense.involvedUsers.first
                          : null)
                    : expense.paidBy;

                if (otherUserId != null) {
                  otherUser = members.firstWhere(
                    (m) => m.userId == otherUserId,
                    orElse: () =>
                        UserModel(userId: '', name: 'Unknown', email: ''),
                  );
                }

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(color: AutoWalletTheme.border),
                  ),
                  child: InkWell(
                    onTap: () => _showDetails(
                      context,
                      expense,
                      currentUser!,
                      otherUser,
                      groupProvider.expenses,
                      members,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 12.0,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: isSent
                                  ? AutoWalletTheme.warmGradient
                                  : AutoWalletTheme.actionGradient,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              isSent
                                  ? Icons.outbox_outlined
                                  : Icons.move_to_inbox_outlined,
                              color: AutoWalletTheme.ink,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isSent
                                      ? 'Sent to ${otherUser?.name ?? 'Unknown'}'
                                      : 'Received from ${otherUser?.name ?? 'Unknown'}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat(
                                    'MMM d, y • h:mm a',
                                  ).format(expense.date),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'PKR ${expense.amount.toStringAsFixed(0)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: isSent ? Colors.blue : Colors.green,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          expense.status ==
                                              ExpenseStatus.completed
                                          ? Colors.green.withValues(alpha: 0.1)
                                          : (expense.status ==
                                                    ExpenseStatus.rejected
                                                ? Colors.red.withValues(
                                                    alpha: 0.1,
                                                  )
                                                : Colors.orange.withValues(
                                                    alpha: 0.1,
                                                  )),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      expense.status.name.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        color:
                                            expense.status ==
                                                ExpenseStatus.completed
                                            ? Colors.green
                                            : (expense.status ==
                                                      ExpenseStatus.rejected
                                                  ? Colors.red
                                                  : Colors.orange),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.chevron_right,
                                    size: 16,
                                    color: Colors.grey,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showDetails(
    BuildContext context,
    ExpenseModel expense,
    UserModel currentUser,
    UserModel? otherUser,
    List<ExpenseModel> allExpenses,
    List<UserModel> members,
  ) {
    final isSettlement = expense.category == ExpenseCategory.settlement;
    final isSent = expense.paidBy == currentUser.userId;

    // Filter expenses that actually created this debt
    final sharedExpenses = allExpenses.where((e) {
      if (e.category == ExpenseCategory.settlement) return false;
      if (e.status != ExpenseStatus.completed) return false;

      // If I sent payment, I'm paying for things the other person paid for me
      // If I received payment, the other person is paying for things I paid for them
      final relevantInteraction = isSent
          ? (e.paidBy == otherUser?.userId &&
                e.involvedUsers.contains(currentUser.userId))
          : (e.paidBy == currentUser.userId &&
                e.involvedUsers.contains(otherUser?.userId));

      // Only show expenses that happened before or on the settlement date
      return relevantInteraction &&
          e.date.isBefore(expense.date.add(const Duration(minutes: 1)));
    }).toList()..sort((a, b) => b.date.compareTo(a.date));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Expanded(
              child: Text(
                isSettlement ? 'Settlement Details' : 'Expense Details',
              ),
            ),
            if (isSettlement)
              const Icon(Icons.info_outline, size: 20, color: Colors.blue),
          ],
        ),
        content: SizedBox(
          width: MediaQuery.of(context).size.width * 0.9,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSettlement
                            ? (isSent
                                  ? Icons.outbox_outlined
                                  : Icons.move_to_inbox_outlined)
                            : Icons.receipt_long_outlined,
                        color: isSent ? Colors.blue : Colors.green,
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isSettlement
                                ? (isSent ? 'Sent Amount' : 'Received Amount')
                                : 'Paid Amount',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          Text(
                            'PKR ${expense.amount.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (isSettlement) ...[
                  _detailRow(
                    isSent ? 'Sent To:' : 'Received From:',
                    otherUser?.name ?? 'Unknown',
                  ),
                  if (isSent)
                    _detailRow('Bank Details:', _getBankInfo(otherUser)),
                ] else ...[
                  _detailRow('Title:', expense.title),
                  _detailRow('Category:', expense.category.name.toUpperCase()),
                  _detailRow(
                    'Splitting:',
                    '${expense.involvedUsers.length} Members',
                  ),
                ],
                _detailRow(
                  'Date Payment:',
                  DateFormat('MMMM d, y • h:mm a').format(expense.date),
                ),
                _detailRow('Status:', expense.status.name.toUpperCase()),

                if (isSettlement && sharedExpenses.isNotEmpty) ...[
                  const Divider(height: 32),
                  Row(
                    children: [
                      const Text(
                        'RELATED EXPENSES',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                          letterSpacing: 1,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 12,
                        color: Colors.grey[400],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...sharedExpenses.take(5).map((se) {
                    final perHead =
                        se.amount /
                        (se.involvedUsers.isEmpty
                            ? members.length
                            : se.involvedUsers.length);
                    final involvedNames = se.involvedUsers
                        .map((id) {
                          return members
                              .firstWhere(
                                (m) => m.userId == id,
                                orElse: () => UserModel(
                                  userId: '',
                                  name: 'Unknown',
                                  email: '',
                                ),
                              )
                              .name;
                        })
                        .join(', ');

                    return Container(
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.grey.withValues(alpha: 0.1),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                se.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              Text(
                                'Total: ${se.amount.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'Per Head: PKR ${perHead.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Involved: $involvedNames',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                              fontStyle: FontStyle.italic,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  }),
                  if (sharedExpenses.length > 5)
                    Center(
                      child: Text(
                        '+ ${sharedExpenses.length - 5} more expenses',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[500],
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                ],

                const Divider(height: 32),
                const Text(
                  'FINANCIAL NOTES',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    letterSpacing: 1,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 12),
                if (expense.transactionReference != null &&
                    expense.transactionReference!.isNotEmpty)
                  _detailRow('Ref ID:', expense.transactionReference!)
                else if (isSettlement)
                  const Text(
                    'No reference provided for this settlement.',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  )
                else
                  const Text(
                    'Regular expense recorded in group history.',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                const SizedBox(height: 12),
                Text(
                  isSettlement
                      ? (isSent
                            ? 'Note: This payment was made to clear your debt. Balance updates once the recipient confirms.'
                            : 'Note: This payment was sent to you. Your balance will update once you confirm this.')
                      : 'Note: This was a regular expense you paid for the group. Your "Gets back" balance has been updated.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  String _getBankInfo(UserModel? user) {
    if (user == null || user.bankDetails == null) return 'Not available';
    return '${user.bankDetails!.bankName} - ${user.bankDetails!.accountNumber}';
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}
