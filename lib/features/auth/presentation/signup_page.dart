import 'package:flutter/material.dart';
import 'package:flutter_nduthi/features/auth/domain/user_profile.dart';
import 'package:flutter_nduthi/features/auth/presentation/auth_controller.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({
    super.key,
    required this.controller,
    required this.showLoginPage,
  });

  final AuthController controller;
  final VoidCallback showLoginPage;

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _saccoNameController = TextEditingController();
  final _saccoRegistrationController = TextEditingController();

  @override
  void dispose() {
    for (final controller in [
      _nameController,
      _emailController,
      _passwordController,
      _confirmPasswordController,
      _phoneController,
      _nationalIdController,
      _saccoNameController,
      _saccoRegistrationController,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await widget.controller.signUp(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      profile: UserProfile(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        nationalId: _nationalIdController.text.trim(),
        saccoName: _saccoNameController.text.trim(),
        saccoRegistrationNumber: _saccoRegistrationController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Create account')),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Join Nduthi',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 24),
                    _field(
                      controller: _nameController,
                      label: 'Full name',
                      textInputAction: TextInputAction.next,
                    ),
                    _field(
                      controller: _emailController,
                      label: 'Email',
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: _emailValidator,
                    ),
                    _field(
                      controller: _passwordController,
                      label: 'Password',
                      obscureText: true,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if ((value ?? '').length < 8) {
                          return 'Use at least 8 characters.';
                        }
                        return null;
                      },
                    ),
                    _field(
                      controller: _confirmPasswordController,
                      label: 'Confirm password',
                      obscureText: true,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value != _passwordController.text) {
                          return 'Passwords do not match.';
                        }
                        return null;
                      },
                    ),
                    _field(
                      controller: _phoneController,
                      label: 'Phone number',
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      validator: _requiredValidator,
                    ),
                    _field(
                      controller: _nationalIdController,
                      label: 'National ID',
                      textInputAction: TextInputAction.next,
                      validator: _requiredValidator,
                    ),
                    _field(
                      controller: _saccoNameController,
                      label: 'Sacco',
                      textInputAction: TextInputAction.next,
                      validator: _requiredValidator,
                    ),
                    _field(
                      controller: _saccoRegistrationController,
                      label: 'Sacco registration number',
                      textInputAction: TextInputAction.done,
                      validator: _requiredValidator,
                    ),
                    if (widget.controller.errorMessage != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        widget.controller.errorMessage!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed:
                          widget.controller.isLoading ? null : _signUp,
                      child: widget.controller.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Create account'),
                    ),
                    TextButton(
                      onPressed: widget.controller.isLoading
                          ? null
                          : widget.showLoginPage,
                      child: const Text('Already have an account? Sign in'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    bool obscureText = false,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        obscureText: obscureText,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: validator ?? _requiredValidator,
      ),
    );
  }

  String? _emailValidator(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty || !email.contains('@')) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  String? _requiredValidator(String? value) {
    if (value?.trim().isEmpty ?? true) {
      return 'This field is required.';
    }
    return null;
  }
}
