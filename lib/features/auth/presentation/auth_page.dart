import 'package:flutter/material.dart';
import 'package:flutter_nduthi/features/auth/domain/auth_repository.dart';
import 'package:flutter_nduthi/features/auth/domain/user_profile_repository.dart';
import 'package:flutter_nduthi/features/auth/presentation/auth_controller.dart';
import 'package:flutter_nduthi/features/auth/presentation/login_page.dart';
import 'package:flutter_nduthi/features/auth/presentation/signup_page.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({
    super.key,
    required this.authRepository,
    required this.profileRepository,
  });

  final AuthRepository authRepository;
  final UserProfileRepository profileRepository;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  late final AuthController _controller;
  bool _showLoginPage = true;

  @override
  void initState() {
    super.initState();
    _controller = AuthController(
      authRepository: widget.authRepository,
      profileRepository: widget.profileRepository,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleScreens() {
    _controller.clearError();
    setState(() {
      _showLoginPage = !_showLoginPage;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showLoginPage) {
      return LoginPage(
        controller: _controller,
        showSignupPage: _toggleScreens,
      );
    }

    return SignupPage(
      controller: _controller,
      showLoginPage: _toggleScreens,
    );
  }
}
