import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../models/expense_model.dart';
import '../../../models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/group_provider.dart';
import '../../../theme/auto_wallet_theme.dart';
import '../../../utils/currency_formatter.dart';
import '../../../widgets/auto_wallet_brand.dart';
import 'add_expense_tab.dart';

class ExpensesTab extends StatefulWidget {
  const ExpensesTab({super.key});

  @override
  State<ExpensesTab> createState() => _ExpensesTabState();
}

class _ExpensesTabState extends State<ExpensesTab> {
  final TextEditingController _searchController = TextEditingController();
  ExpenseCategory? _selectedCategory;
  DateTimeRange? _selectedDateRange;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ExpenseModel> _getFilteredExpenses(
    List<ExpenseModel> expenses,
    String? currentUserId,
  ) {
    List<ExpenseModel> filtered = expenses
        .where((expense) => expense.category != ExpenseCategory.settlement)
        .toList();

    if (currentUserId != null) {
      filtered = filtered
          .where(
            (expense) =>
                expense.paidBy == currentUserId ||
                expense.involvedUsers.contains(currentUserId),
          )
          .toList();
    }

    if (_searchController.text.isNotEmpty) {
      filtered = filtered
          .where(
            (expense) => expense.title.toLowerCase().contains(
              _searchController.text.toLowerCase(),
            ),
          )
          .toList();
    }

    if (_selectedCategory != null) {
      filtered = filtered
          .where((expense) => expense.category == _selectedCategory)
          .toList();
    }

    if (_selectedDateRange != null) {
      filtered = filtered.where((expense) {
        return expense.date.isAfter(
              _selectedDateRange!.start.subtract(const Duration(days: 1)),
            ) &&
            expense.date.isBefore(
              _selectedDateRange!.end.add(const Duration(days: 1)),
            );
      }).toList();
    }

    return filtered;
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _selectedDateRange,
    );
    if (picked != null) {
      setState(() {
        _selectedDateRange = picked;
      });
    }
  }

  void _editExpense(ExpenseModel expense) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Edit expense'),
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                gradient: AutoWalletTheme.primaryGradient,
              ),
            ),
          ),
          body: AddExpenseTab(expenseToEdit: expense),
        ),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  String _memberName(List<UserModel> members, String userId) {
    for (final member in members) {
      if (member.userId == userId) return member.name;
    }
    return 'Unknown';
  }

  @override
  Widget build(BuildContext context) {
    final groupProvider = Provider.of<GroupProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final expenses = groupProvider.expenses;
    final members = groupProvider.members;

    final filteredExpenses = _getFilteredExpenses(
      expenses,
      authProvider.currentUser?.userId,
    );

    final totalFiltered = filteredExpenses.fold<double>(
      0,
      (sum, expense) => sum + expense.amount,
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: AnimatedEntrance(
            child: AutoWalletPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Expense history',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          gradient: AutoWalletTheme.actionGradient,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          CurrencyFormatter.format(totalFiltered),
                          style: const TextStyle(
                            color: AutoWalletTheme.ink,
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search expenses',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                setState(() {
                                  _searchController.clear();
                                });
                              },
                            )
                          : null,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<ExpenseCategory?>(
                          initialValue: _selectedCategory,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                            prefixIcon: Icon(Icons.category_rounded),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('All categories'),
                            ),
                            ...ExpenseCategory.values
                                .where((c) => c != ExpenseCategory.settlement)
                                .map((category) {
                                  return DropdownMenuItem(
                                    value: category,
                                    child: Text(
                                      '${category.icon} ${category.displayName}',
                                    ),
                                  );
                                }),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedCategory = value;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _selectDateRange,
                          icon: const Icon(Icons.date_range_rounded),
                          label: Text(
                            _selectedDateRange == null
                                ? 'Date range'
                                : '${DateFormat('MMM d').format(_selectedDateRange!.start)} - ${DateFormat('MMM d').format(_selectedDateRange!.end)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      if (_selectedDateRange != null)
                        IconButton(
                          tooltip: 'Clear date range',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            setState(() {
                              _selectedDateRange = null;
                            });
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: filteredExpenses.isEmpty
                ? AutoWalletEmptyState(
                    key: const ValueKey('emptyExpenses'),
                    icon: Icons.receipt_long_rounded,
                    title: expenses.isEmpty
                        ? 'No expenses yet'
                        : 'No matching expenses',
                    message: expenses.isEmpty
                        ? 'Add the first paid bill and auto_wallet will track the split.'
                        : 'Try clearing search, category, or date filters.',
                  )
                : ListView.builder(
                    key: const ValueKey('expenseList'),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: filteredExpenses.length,
                    itemBuilder: (context, index) {
                      final expense = filteredExpenses[index];
                      final paidByName = _memberName(members, expense.paidBy);
                      final isCurrentUser =
                          expense.paidBy == authProvider.currentUser?.userId;
                      final involvedUserNames = expense.involvedUsers
                          .map((userId) => _memberName(members, userId))
                          .toList();

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AnimatedEntrance(
                          delayMs: 45 * index,
                          child: AutoWalletPanel(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    gradient: index.isEven
                                        ? AutoWalletTheme.actionGradient
                                        : AutoWalletTheme.warmGradient,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    expense.category.icon,
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        expense.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        'Paid by $paidByName',
                                        style: const TextStyle(
                                          color: AutoWalletTheme.muted,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        involvedUserNames.isEmpty
                                            ? 'All members involved'
                                            : 'Split with ${involvedUserNames.join(", ")}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: AutoWalletTheme.teal,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 7),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 6,
                                        children: [
                                          _TinyTag(
                                            icon: Icons.category_rounded,
                                            label: expense.displayCategory,
                                          ),
                                          _TinyTag(
                                            icon: Icons.calendar_today_rounded,
                                            label: DateFormat(
                                              'MMM d',
                                            ).format(expense.date),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 116,
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        CurrencyFormatter.formatCompact(
                                          expense.amount,
                                        ),
                                        textAlign: TextAlign.right,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w900,
                                          color: AutoWalletTheme.success,
                                        ),
                                      ),
                                      if (isCurrentUser) ...[
                                        const SizedBox(height: 8),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton.filledTonal(
                                              tooltip: 'Edit expense',
                                              onPressed: () =>
                                                  _editExpense(expense),
                                              icon: const Icon(
                                                Icons.edit_rounded,
                                                size: 18,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            IconButton.filledTonal(
                                              tooltip: 'Delete expense',
                                              onPressed: () async {
                                                final confirm = await showDialog<bool>(
                                                  context: context,
                                                  builder: (context) => AlertDialog(
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                    title: const Text(
                                                      'Delete expense',
                                                    ),
                                                    content: const Text(
                                                      'Are you sure you want to delete this expense?',
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                              context,
                                                              false,
                                                            ),
                                                        child: const Text(
                                                          'Cancel',
                                                        ),
                                                      ),
                                                      ElevatedButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                              context,
                                                              true,
                                                            ),
                                                        style:
                                                            ElevatedButton.styleFrom(
                                                              backgroundColor:
                                                                  Colors.red,
                                                              foregroundColor:
                                                                  Colors.white,
                                                            ),
                                                        child: const Text(
                                                          'Delete',
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                                if (confirm == true) {
                                                  await groupProvider
                                                      .deleteExpense(
                                                        expense.expenseId,
                                                      );
                                                  if (context.mounted) {
                                                    Fluttertoast.showToast(
                                                      msg: 'Expense deleted',
                                                      toastLength:
                                                          Toast.LENGTH_SHORT,
                                                    );
                                                  }
                                                }
                                              },
                                              icon: const Icon(
                                                Icons.delete_rounded,
                                                color: AutoWalletTheme.coral,
                                                size: 18,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class _TinyTag extends StatelessWidget {
  final IconData icon;
  final String label;

  const _TinyTag({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AutoWalletTheme.cloud,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AutoWalletTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AutoWalletTheme.muted),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: AutoWalletTheme.muted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
