import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../theme/auto_wallet_theme.dart';
import '../../widgets/auto_wallet_brand.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _accountTitleController;
  late TextEditingController _accountNumberController;
  late TextEditingController _bankNameController;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    _nameController = TextEditingController(text: user?.name ?? '');
    _accountTitleController = TextEditingController(
      text: user?.bankDetails?.accountTitle ?? '',
    );
    _accountNumberController = TextEditingController(
      text: user?.bankDetails?.accountNumber ?? '',
    );
    _bankNameController = TextEditingController(
      text: user?.bankDetails?.bankName ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _accountTitleController.dispose();
    _accountNumberController.dispose();
    _bankNameController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUser = authProvider.currentUser;

    if (currentUser == null) return;

    final updatedUser = currentUser.copyWith(
      name: _nameController.text.trim(),
      bankDetails: BankDetails(
        accountTitle: _accountTitleController.text.trim(),
        accountNumber: _accountNumberController.text.trim(),
        bankName: _bankNameController.text.trim(),
      ),
    );

    final success = await authProvider.updateUserData(updatedUser);

    if (mounted) {
      if (success) {
        setState(() => _isEditing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update profile')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Semantics(
      label: 'profileScreen',
      container: true,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 250,
              floating: false,
              pinned: true,
              backgroundColor: AutoWalletTheme.ink,
              foregroundColor: Colors.white,
              title: const Text('Profile'),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: AutoWalletTheme.primaryGradient,
                  ),
                  child: SafeArea(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 44, 24, 20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const AutoWalletLogo(size: 76, showShadow: false),
                            const SizedBox(height: 14),
                            Text(
                              user.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              user.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.72),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              actions: [
                Semantics(
                  label: 'editProfileButton',
                  button: true,
                  child: IconButton.filledTonal(
                    key: const ValueKey('editProfileButton'),
                    tooltip: _isEditing ? 'Save profile' : 'Edit profile',
                    icon: Icon(
                      _isEditing ? Icons.check_rounded : Icons.edit_rounded,
                    ),
                    onPressed: () {
                      if (_isEditing) {
                        _saveProfile();
                      } else {
                        setState(() => _isEditing = true);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AutoWalletSectionLabel(
                        'Personal profile',
                        icon: Icons.person_rounded,
                      ),
                      const SizedBox(height: 10),
                      AutoWalletPanel(
                        child: TextFormField(
                          controller: _nameController,
                          enabled: _isEditing,
                          decoration: const InputDecoration(
                            labelText: 'Full name',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                          validator: (value) =>
                              value!.isEmpty ? 'Please enter your name' : null,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const AutoWalletSectionLabel(
                        'Wallet payout details',
                        icon: Icons.account_balance_wallet_rounded,
                      ),
                      const SizedBox(height: 10),
                      AutoWalletPanel(
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _bankNameController,
                              enabled: _isEditing,
                              decoration: const InputDecoration(
                                labelText: 'Bank or mobile wallet',
                                hintText: 'HBL, Easypaisa, JazzCash',
                                prefixIcon: Icon(
                                  Icons.account_balance_outlined,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _accountTitleController,
                              enabled: _isEditing,
                              decoration: const InputDecoration(
                                labelText: 'Account title',
                                prefixIcon: Icon(Icons.badge_outlined),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _accountNumberController,
                              enabled: _isEditing,
                              decoration: const InputDecoration(
                                labelText: 'Account number / IBAN',
                                prefixIcon: Icon(Icons.numbers_outlined),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      Semantics(
                        label: 'logoutButton',
                        button: true,
                        child: OutlinedButton.icon(
                          key: const ValueKey('logoutButton'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AutoWalletTheme.coral,
                            side: BorderSide(
                              color: AutoWalletTheme.coral.withValues(
                                alpha: 0.35,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          icon: const Icon(Icons.logout_rounded),
                          label: const Text('Sign out'),
                          onPressed: () => _handleLogout(authProvider),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleLogout(AuthProvider authProvider) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: const Text('Sign out'),
        content: const Text('Are you sure you want to end your session?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Sign out',
              style: TextStyle(
                color: AutoWalletTheme.coral,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );

    if (shouldLogout == true && mounted) {
      await authProvider.signOut();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }
}
