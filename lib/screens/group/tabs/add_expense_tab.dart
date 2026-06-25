import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../models/expense_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/group_provider.dart';
import '../../../theme/auto_wallet_theme.dart';
import '../../../widgets/auto_wallet_brand.dart';

class AddExpenseTab extends StatefulWidget {
  final ExpenseModel? expenseToEdit;

  const AddExpenseTab({super.key, this.expenseToEdit});

  @override
  State<AddExpenseTab> createState() => _AddExpenseTabState();
}

class _AddExpenseTabState extends State<AddExpenseTab> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _customCategoryController = TextEditingController();
  ExpenseCategory _selectedCategory = ExpenseCategory.misc;
  bool _isCustomCategory = false;
  DateTime _selectedDate = DateTime.now();
  final Map<String, bool> _selectedUsers = {};

  @override
  void initState() {
    super.initState();
    if (widget.expenseToEdit != null) {
      _titleController.text = widget.expenseToEdit!.title;
      _amountController.text = widget.expenseToEdit!.amount.toString();
      _selectedCategory = widget.expenseToEdit!.category;
      _selectedDate = widget.expenseToEdit!.date;
      if (widget.expenseToEdit!.customCategory != null &&
          widget.expenseToEdit!.customCategory!.isNotEmpty) {
        _customCategoryController.text = widget.expenseToEdit!.customCategory!;
        _isCustomCategory = true;
      }
      for (String userId in widget.expenseToEdit!.involvedUsers) {
        _selectedUsers[userId] = true;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _customCategoryController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _submitExpense() async {
    if (_formKey.currentState!.validate()) {
      if (_isCustomCategory && _customCategoryController.text.trim().isEmpty) {
        Fluttertoast.showToast(
          msg: 'Please enter a custom category name',
          toastLength: Toast.LENGTH_SHORT,
          backgroundColor: Colors.red,
        );
        return;
      }

      final groupProvider = Provider.of<GroupProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      if (groupProvider.currentGroup == null ||
          authProvider.currentUser == null) {
        return;
      }

      List<String> involvedUsers = _selectedUsers.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toList();

      if (involvedUsers.isEmpty) {
        involvedUsers = groupProvider.currentGroup!.members;
      }

      final expense = ExpenseModel(
        expenseId: widget.expenseToEdit?.expenseId ?? const Uuid().v4(),
        title: _titleController.text.trim(),
        amount: double.parse(_amountController.text.trim()),
        category: _isCustomCategory ? ExpenseCategory.misc : _selectedCategory,
        customCategory: _isCustomCategory
            ? _customCategoryController.text.trim()
            : null,
        paidBy: authProvider.currentUser!.userId,
        involvedUsers: involvedUsers,
        date: _selectedDate,
        createdAt: widget.expenseToEdit?.createdAt ?? DateTime.now(),
        groupId: groupProvider.currentGroup!.groupId,
      );

      bool success;
      if (widget.expenseToEdit != null) {
        success = await groupProvider.updateExpense(expense);
      } else {
        success = await groupProvider.addExpense(expense);
      }

      if (mounted) {
        if (success) {
          Fluttertoast.showToast(
            msg: widget.expenseToEdit != null
                ? 'Expense updated successfully!'
                : 'Expense added successfully!',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
          );
          if (widget.expenseToEdit == null) {
            setState(() {
              _formKey.currentState!.reset();
              _titleController.clear();
              _amountController.clear();
              _customCategoryController.clear();
              _selectedCategory = ExpenseCategory.misc;
              _isCustomCategory = false;
              _selectedDate = DateTime.now();
              _selectedUsers.clear();
            });
          }
        } else {
          Fluttertoast.showToast(
            msg:
                'Failed to ${widget.expenseToEdit != null ? "update" : "add"} expense. Please try again.',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: Colors.red,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final groupProvider = Provider.of<GroupProvider>(context);

    if (authProvider.currentUser == null ||
        groupProvider.currentGroup == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final members = groupProvider.members;

    if (_selectedUsers.isEmpty && members.isNotEmpty) {
      for (var member in members) {
        _selectedUsers[member.userId] = true;
      }
    }

    final selectedCount = _selectedUsers.values
        .where((isSelected) => isSelected)
        .length;
    final participantCount = selectedCount == 0
        ? members.length
        : selectedCount;
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    final perPerson = participantCount == 0 ? 0 : amount / participantCount;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnimatedEntrance(
              child: AutoWalletPanel(
                gradient: AutoWalletTheme.primaryGradient,
                border: Border.all(color: Colors.white12),
                child: Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        gradient: AutoWalletTheme.warmGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.receipt_long_rounded,
                        color: AutoWalletTheme.ink,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.expenseToEdit != null
                                ? 'Edit expense'
                                : 'Add shared bill',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: Text(
                              'PKR ${perPerson.toStringAsFixed(0)} per student across $participantCount',
                              key: ValueKey('$perPerson-$participantCount'),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.74),
                                fontWeight: FontWeight.w700,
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
            const SizedBox(height: 18),
            const AutoWalletSectionLabel(
              'Bill details',
              icon: Icons.edit_note_rounded,
            ),
            const SizedBox(height: 10),
            AutoWalletPanel(
              child: Column(
                children: [
                  Semantics(
                    label: 'expenseTitleField',
                    textField: true,
                    child: TextFormField(
                      key: const ValueKey('expenseTitleField'),
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        hintText: 'Dinner, snacks, transport',
                        prefixIcon: Icon(Icons.title_rounded),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a title';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    label: 'expenseAmountField',
                    textField: true,
                    child: TextFormField(
                      key: const ValueKey('expenseAmountField'),
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Amount (PKR)',
                        prefixIcon: Icon(Icons.payments_rounded),
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter an amount';
                        }
                        final amount = double.tryParse(value);
                        if (amount == null || amount <= 0) {
                          return 'Please enter a valid amount';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          label: 'splitTypeDropdown',
                          child: DropdownButtonFormField<ExpenseCategory>(
                            key: const ValueKey('splitTypeDropdown'),
                            initialValue: _isCustomCategory
                                ? ExpenseCategory.misc
                                : _selectedCategory,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                              prefixIcon: Icon(Icons.category_rounded),
                            ),
                            items: ExpenseCategory.values
                                .where((c) => c != ExpenseCategory.settlement)
                                .map((category) {
                                  return DropdownMenuItem(
                                    value: category,
                                    child: Text(
                                      '${category.icon} ${category.displayName}',
                                    ),
                                  );
                                })
                                .toList(),
                            onChanged: _isCustomCategory
                                ? null
                                : (value) {
                                    if (value != null) {
                                      setState(() {
                                        _selectedCategory = value;
                                        _isCustomCategory = false;
                                      });
                                    }
                                  },
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      FilterChip(
                        label: const Text('Custom'),
                        avatar: const Icon(Icons.tune_rounded, size: 16),
                        selected: _isCustomCategory,
                        onSelected: (value) {
                          setState(() {
                            _isCustomCategory = value;
                          });
                        },
                      ),
                    ],
                  ),
                  if (_isCustomCategory) ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _customCategoryController,
                      decoration: const InputDecoration(
                        labelText: 'Custom category name',
                        prefixIcon: Icon(Icons.edit_rounded),
                      ),
                      validator: (value) {
                        if (_isCustomCategory &&
                            (value == null || value.isEmpty)) {
                          return 'Please enter a category name';
                        }
                        return null;
                      },
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _selectDate,
                          icon: const Icon(Icons.calendar_today_rounded),
                          label: Text(
                            '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AutoWalletTheme.cloud,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AutoWalletTheme.border),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.person_pin_circle_rounded,
                                color: AutoWalletTheme.teal,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Semantics(
                                  label: 'paidByDropdown',
                                  child: Text(
                                    'Paid by ${authProvider.currentUser!.name}',
                                    key: const ValueKey('paidByDropdown'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AutoWalletTheme.muted,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    label: 'expenseDescriptionField',
                    textField: true,
                    child: TextFormField(
                      key: const ValueKey('expenseDescriptionField'),
                      decoration: const InputDecoration(
                        labelText: 'Notes (optional)',
                        hintText: 'Short reference or reminder',
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                      maxLines: 2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Expanded(
                  child: AutoWalletSectionLabel(
                    'Students involved',
                    icon: Icons.groups_rounded,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      for (final member in members) {
                        _selectedUsers[member.userId] = true;
                      }
                    });
                  },
                  child: const Text('All'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      for (final member in members) {
                        _selectedUsers[member.userId] = false;
                      }
                    });
                  },
                  child: const Text('Clear'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            AutoWalletPanel(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: members.map((member) {
                  final selected = _selectedUsers[member.userId] ?? false;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? AutoWalletTheme.teal.withValues(alpha: 0.12)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selected
                            ? AutoWalletTheme.teal.withValues(alpha: 0.36)
                            : Colors.transparent,
                      ),
                    ),
                    child: CheckboxListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      controlAffinity: ListTileControlAffinity.leading,
                      secondary: CircleAvatar(
                        backgroundColor: selected
                            ? AutoWalletTheme.teal
                            : AutoWalletTheme.cloud,
                        child: Text(
                          member.name.isNotEmpty
                              ? member.name[0].toUpperCase()
                              : '?',
                          style: TextStyle(
                            color: selected
                                ? AutoWalletTheme.ink
                                : AutoWalletTheme.muted,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      title: Text(
                        member.name,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(member.email),
                      value: selected,
                      onChanged: (value) {
                        setState(() {
                          _selectedUsers[member.userId] = value ?? false;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),
            Semantics(
              label: 'addExpenseButton',
              button: true,
              child: ElevatedButton.icon(
                key: const ValueKey('addExpenseButton'),
                onPressed: groupProvider.isLoading ? null : _submitExpense,
                icon: groupProvider.isLoading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_circle_rounded),
                label: Text(
                  groupProvider.isLoading
                      ? 'Saving'
                      : widget.expenseToEdit != null
                      ? 'Update expense'
                      : 'Add expense',
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
