import 'package:flutter/material.dart';
import 'package:flutter_nduthi/features/auth/domain/auth_repository.dart';
import 'package:flutter_nduthi/features/auth/presentation/auth_controller.dart';

class EmailVerificationPage extends StatefulWidget {
  const EmailVerificationPage({
    super.key,
    required this.authRepository,
    required this.onVerified,
  });

  final AuthRepository authRepository;
  final Future<void> Function() onVerified;

  @override
  State<EmailVerificationPage> createState() =>
      _EmailVerificationPageState();
}

class _EmailVerificationPageState extends State<EmailVerificationPage> {
  late final AuthController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AuthController(
      authRepository: widget.authRepository,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _checkVerification() async {
    final verified = await _controller.reloadUser();
    if (verified) {
      await widget.onVerified();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Verify your email')),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'We sent a verification link to your email. Open it, then '
                  'check your status below.',
                  textAlign: TextAlign.center,
                ),
                if (_controller.errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    _controller.errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _controller.isLoading
                      ? null
                      : _checkVerification,
                  child: const Text('I verified my email'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _controller.isLoading
                      ? null
                      : _controller.resendVerificationEmail,
                  child: const Text('Resend verification email'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _controller.signOut,
                  child: const Text('Use another account'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
