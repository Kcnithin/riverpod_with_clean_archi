import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/common_widgets/common_textfield.dart';
import '../notifiers/auth_notifier.dart';
import '../notifiers/auth_state.dart';
import '../../../../l10n/app_localizations.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController(text: 'test@test.com');
  final _passwordController = TextEditingController(text: 'password');
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      next.maybeWhen(
        authenticated: (_) => context.goNamed('home'),
        error: (failure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(failure.message)));
        },
        orElse: () {},
      );
    });

    final authState = ref.watch(authNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.loginTitle)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.max,
            children: [
              CommonTextField(
                controller: _emailController,
                hintText: l10n.emailHint,
                validator: (val) =>
                    val != null && val.isNotEmpty ? null : l10n.invalidEmail,
              ),
              const SizedBox(height: 16),
              CommonTextField(
                controller: _passwordController,
                hintText: l10n.passwordHint,
                obscureText: true,
                validator: (val) =>
                    val != null && val.isNotEmpty ? null : l10n.invalidPassword,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: authState.maybeWhen(
                    loading: () => null,
                    orElse: () => () {
                      if (_formKey.currentState!.validate()) {
                        ref
                            .read(authNotifierProvider.notifier)
                            .login(
                              _emailController.text,
                              _passwordController.text,
                            );
                      }
                    },
                  ),
                  child: authState.maybeWhen(
                    loading: () =>
                        const CircularProgressIndicator(color: Colors.white),
                    orElse: () => Text(l10n.loginButton),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
