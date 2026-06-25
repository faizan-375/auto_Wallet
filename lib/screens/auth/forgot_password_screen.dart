import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/auto_wallet_theme.dart';
import '../../widgets/auto_wallet_brand.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleResetPassword() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final success = await authProvider.sendPasswordReset(
        _emailController.text.trim(),
      );

      if (mounted) {
        if (success) {
          Fluttertoast.showToast(
            msg: 'Password reset email sent! Check your inbox.',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
          );
          Navigator.of(context).pop();
        } else {
          Fluttertoast.showToast(
            msg: 'Failed to send reset email. Please try again.',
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

    return Scaffold(
      body: AutoWalletBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Semantics(
                        label: 'backToLoginButton',
                        button: true,
                        child: IconButton.filled(
                          key: const ValueKey('backToLoginButton'),
                          tooltip: 'Back',
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    const AnimatedEntrance(
                      child: Column(
                        children: [
                          AutoWalletLogo(size: 82),
                          SizedBox(height: 16),
                          Text(
                            'Reset your password',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AutoWalletTheme.ink,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'We will send a secure reset link to your email.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AutoWalletTheme.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    AnimatedEntrance(
                      delayMs: 120,
                      child: AutoWalletPanel(
                        padding: const EdgeInsets.all(22),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Semantics(
                                label: 'forgotEmailField',
                                textField: true,
                                child: TextFormField(
                                  key: const ValueKey('forgotEmailField'),
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: const InputDecoration(
                                    labelText: 'Email',
                                    prefixIcon: Icon(
                                      Icons.alternate_email_rounded,
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your email';
                                    }
                                    if (!value.contains('@')) {
                                      return 'Please enter a valid email';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: 24),
                              Semantics(
                                label: 'resetPasswordButton',
                                button: true,
                                child: ElevatedButton.icon(
                                  key: const ValueKey('resetPasswordButton'),
                                  onPressed: authProvider.isLoading
                                      ? null
                                      : _handleResetPassword,
                                  icon: authProvider.isLoading
                                      ? const SizedBox(
                                          height: 18,
                                          width: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.mark_email_read_rounded,
                                        ),
                                  label: Text(
                                    authProvider.isLoading
                                        ? 'Sending link'
                                        : 'Send reset link',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
