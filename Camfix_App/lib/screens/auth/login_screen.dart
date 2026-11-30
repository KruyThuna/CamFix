import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/language.dart';
import '../../services/api_client.dart';
import '../../services/app_update_service.dart';
import '../../services/auth_api.dart';
import '../../theme/app_images.dart';
import '../../widgets/animated_camfix_logo.dart';
import '../../widgets/google_signin_button.dart';
import 'login_success_screen.dart';

/// Page 3 - Login Screen matching the Figma design mockup.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppUpdateService.instance.checkOnStart(context);
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _signIn() async {
    final input = _email.text.trim();
    final password = _password.text;
    final isPhone = RegExp(r'^[+\d][\d\s\-]{6,}$').hasMatch(input);
    if (isPhone) {
      Navigator.of(context).pushNamed('/phone-login', arguments: input);
      return;
    }
    if (input.isEmpty || password.isEmpty) {
      _snack(AppStrings.t('errEnterEmailAndPassword'));
      return;
    }
    setState(() => _loading = true);
    try {
      await AuthApi.instance.login(input, password);
      if (!mounted) return;
      goToDashboardAfterLogin(context);
    } on ApiException catch (e) {
      _snack(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const PopScope(
        canPop: false,
        child: Scaffold(
          backgroundColor: AnimatedCamFixLogo.backgroundColor,
          body: Center(child: AnimatedCamFixLogo()),
        ),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // --- Header with mascot, wave ribbon & back button ---
                        _LoginHeader(
                          onBack: () =>
                              Navigator.of(context)
                                  .pushReplacementNamed('/language'),
                        ),

                        // --- Bottom Sheet / Card with Form Controls ---
                        Expanded(
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Color(0xFFF8F9FA),
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(28),
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 24,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const SizedBox(height: 4),

                                // Email or mobile number input
                                Container(
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: const Color(0xFFD1D5DB),
                                      width: 1,
                                    ),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  alignment: Alignment.centerLeft,
                                  child: TextField(
                                    controller: _email,
                                    keyboardType: TextInputType.emailAddress,
                                    style: const TextStyle(
                                      color: Color(0xFF111827),
                                      fontSize: 14,
                                    ),
                                    decoration: const InputDecoration(
                                      isDense: true,
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.zero,
                                      hintText: 'Email or mobile number',
                                      hintStyle: TextStyle(
                                        color: Color(0xFF9CA3AF),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // Password input
                                Container(
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: const Color(0xFFD1D5DB),
                                      width: 1,
                                    ),
                                  ),
                                  padding: const EdgeInsets.only(
                                    left: 16,
                                    right: 8,
                                  ),
                                  alignment: Alignment.centerLeft,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: _password,
                                          obscureText: _obscure,
                                          style: const TextStyle(
                                            color: Color(0xFF111827),
                                            fontSize: 14,
                                          ),
                                          decoration: const InputDecoration(
                                            isDense: true,
                                            border: InputBorder.none,
                                            contentPadding: EdgeInsets.zero,
                                            hintText: 'Password',
                                            hintStyle: TextStyle(
                                              color: Color(0xFF9CA3AF),
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          _obscure
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: const Color(0xFF9CA3AF),
                                          size: 20,
                                        ),
                                        onPressed: () => setState(
                                          () => _obscure = !_obscure,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Login Button (Black Pill)
                                SizedBox(
                                  height: 48,
                                  child: ElevatedButton(
                                    onPressed: _loading ? null : _signIn,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF0D0F19),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                    ),
                                    child: const Text(
                                      'Login',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // Forgot password?
                                Center(
                                  child: GestureDetector(
                                    onTap: () =>
                                        Navigator.of(context)
                                            .pushNamed('/forgot-password'),
                                    child: const Text(
                                      'Forgot password?',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF111827),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),

                                // Create New Account Button
                                SizedBox(
                                  height: 48,
                                  child: OutlinedButton(
                                    onPressed: () =>
                                        Navigator.of(context)
                                            .pushNamed('/signup'),
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      side: const BorderSide(
                                        color: Color(0xFF1F2937),
                                        width: 1.2,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                    ),
                                    child: const Text(
                                      'Create New Account',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF111827),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Login with Phone number Button
                                SizedBox(
                                  height: 48,
                                  child: OutlinedButton.icon(
                                    onPressed: () =>
                                        Navigator.of(context)
                                            .pushNamed('/phone-login'),
                                    icon: const Icon(
                                      Icons.phone_outlined,
                                      size: 18,
                                      color: Color(0xFF111827),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      side: const BorderSide(
                                        color: Color(0xFF1F2937),
                                        width: 1.2,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                    ),
                                    label: Text(
                                      AppStrings.t('loginWithPhone'),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF111827),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Continue with Google Button
                                const GoogleSignInButton(),
                                const SizedBox(height: 16),

                                // Continue as Technician
                                Center(
                                  child: TextButton.icon(
                                    onPressed: () =>
                                        Navigator.of(context)
                                            .pushNamed('/technician'),
                                    icon: const Icon(
                                      Icons.handyman_outlined,
                                      size: 18,
                                      color: Color(0xFF2563EB),
                                    ),
                                    label: const Text(
                                      'Continue as Technician',
                                      style: TextStyle(
                                        color: Color(0xFF2563EB),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ],
                            ),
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
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      height: 285,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // 1. Double wave ribbon: sharp_wave.png (cropped to exact visible curve)
          Positioned(
            left: 0,
            right: 0,
            top: 75,
            height: 140,
            child: Image.asset(AppImages.sharpWave, fit: BoxFit.fill),
          ),

          // 2. CamFix Mascot Logo standing in center (clean, no duplicate robot, no border radius)
          Positioned(
            left: 0,
            right: 0,
            top: 45,
            child: Center(
              child: SizedBox(
                width: 185,
                height: 185,
                child: Image.asset(
                  AppImages.splashTransparent,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

          // 4. Circular Back Button at top-left
          Positioned(
            top: 8,
            left: 20,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF222634), width: 1.2),
              ),
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  size: 18,
                  color: Color(0xFF1F2937),
                ),
                padding: EdgeInsets.zero,
                onPressed: onBack,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
