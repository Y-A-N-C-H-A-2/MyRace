import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/app_text.dart';
import '../../widgets/primary_button.dart';
import 'auth_controller.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      setState(() => _error = 'Fill in your name, email and password.');
      return;
    }
    if (password.length < 8) {
      setState(() => _error = 'Password needs at least 8 characters.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .register(email: email, password: password, name: name);
      // Router redirect takes it from here.
    } catch (e) {
      setState(() {
        _busy = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        gradient: AppColors.logoGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      alignment: Alignment.center,
                      child: const Text('🏁',
                          style: TextStyle(fontSize: 32, height: 1)),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Join the race!',
                    textAlign: TextAlign.center,
                    style: AppText.baloo(size: 26),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Make an account and challenge your friends 👟',
                    textAlign: TextAlign.center,
                    style:
                        AppText.nunito(size: 13.5, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 28),
                  TextField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    style: AppText.nunito(size: 15, weight: FontWeight.w700),
                    decoration: const InputDecoration(hintText: 'Name'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    style: AppText.nunito(size: 15, weight: FontWeight.w700),
                    decoration: const InputDecoration(hintText: 'Email'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    onSubmitted: (_) => _submit(),
                    style: AppText.nunito(size: 15, weight: FontWeight.w700),
                    decoration:
                        const InputDecoration(hintText: 'Password (8+ chars)'),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: AppText.nunito(
                        size: 12.5,
                        weight: FontWeight.w800,
                        color: AppColors.danger,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  GradientCtaButton(
                    label: 'Create account 🎉',
                    busy: _busy,
                    onTap: _submit,
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => context.go('/login'),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Already racing? ',
                            style: AppText.nunito(
                                size: 13, color: AppColors.textMuted),
                          ),
                          TextSpan(
                            text: 'Sign in',
                            style: AppText.nunito(
                              size: 13,
                              weight: FontWeight.w900,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
