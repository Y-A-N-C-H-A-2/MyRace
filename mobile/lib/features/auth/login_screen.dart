import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/app_text.dart';
import '../../widgets/primary_button.dart';
import 'auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = 'Enter your email and password.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .login(email: email, password: password);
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
                    'Welcome back!',
                    textAlign: TextAlign.center,
                    style: AppText.baloo(size: 26),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Sign in to keep your streak alive 🔥',
                    textAlign: TextAlign.center,
                    style:
                        AppText.nunito(size: 13.5, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 28),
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
                    decoration: const InputDecoration(hintText: 'Password'),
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
                    label: 'Sign in 🏁',
                    busy: _busy,
                    onTap: _submit,
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => context.go('/signup'),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'New here? ',
                            style: AppText.nunito(
                                size: 13, color: AppColors.textMuted),
                          ),
                          TextSpan(
                            text: 'Create an account',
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
