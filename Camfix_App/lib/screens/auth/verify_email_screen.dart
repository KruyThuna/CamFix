import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/language.dart';
import '../../services/api_client.dart';
import '../../services/auth_api.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/otp_boxes.dart';
import 'login_success_screen.dart';

/// Email OTP verification matching Page 6 mockup.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  String _email = '';
  String _mode = 'signup';
  String _code = '';
  bool _verifying = false;
  bool _resending = false;
  int _boxesKey = 0;
  bool _argsRead = false;
  final _otpController = OtpController();

  // Timers
  Timer? _countdownTimer;
  int _expireSeconds = 180; // 3 minutes expiration
  int _resendCooldown = 60; // 60s cooldown

  @override
  void initState() {
    super.initState();
    _startTimers();
  }

  void _startTimers() {
    _countdownTimer?.cancel();
    _expireSeconds = 180;
    _resendCooldown = 60;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_expireSeconds > 0) _expireSeconds--;
        if (_resendCooldown > 0) _resendCooldown--;
      });
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_argsRead) return;
    _argsRead = true;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      _email = (args['email'] ?? '').toString();
      _mode = (args['mode'] ?? 'signup').toString();
      _code = (args['devCode'] ?? '').toString();
    } else if (args is String) {
      _email = args;
      _mode = 'reset';
      _code = '';
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  String _formatTime(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _verify() async {
    if (_expireSeconds <= 0) {
      _snack('Verification code has expired. Please request a new code.');
      return;
    }
    if (_code.length != 6) {
      _snack(AppStrings.t('errEnter6DigitCode'));
      return;
    }
    setState(() => _verifying = true);
    try {
      await AuthApi.instance.verifyOtp(_email, _code);
      if (!mounted) return;
      if (_mode == 'reset') {
        Navigator.of(context).pushNamed('/new-password');
      } else {
        goToDashboardAfterLogin(context);
      }
    } on ApiException catch (e) {
      _snack(e.message);
      setState(() {
        _code = '';
        _boxesKey++;
      });
    } catch (e) {
      _snack(e.toString());
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  Future<void> _resend() async {
    if (_resendCooldown > 0) return;
    setState(() => _resending = true);
    try {
      final res = await AuthApi.instance.resendOtp(_email);
      if (!mounted) return;
      final devCode = res['devCode']?.toString();
      setState(() {
        _resending = false;
        _code = devCode ?? '';
        _boxesKey++;
        _startTimers();
      });
      _snack('A new verification code has been sent to your email.');
    } on ApiException catch (e) {
      _snack(e.message);
      if (mounted) setState(() => _resending = false);
    } catch (e) {
      _snack(e.toString());
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isExpired = _expireSeconds <= 0;

    return Scaffold(
      backgroundColor: const Color(0xFF2F6BFF),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: CircleBackButton(
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Verification Code',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                        ),
                        children: [
                          const TextSpan(text: 'we sent a 6-digit code to '),
                          TextSpan(
                            text: _email,
                            style: const TextStyle(
                              color: Color(0xFFB5FF14), // lime/yellow
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          Icons.timer_outlined,
                          size: 16,
                          color: isExpired
                              ? const Color(0xFFFF6B6B)
                              : Colors.white.withValues(alpha: 0.8),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isExpired
                              ? 'Code expired'
                              : 'Expires in ${_formatTime(_expireSeconds)}',
                          style: TextStyle(
                            color: isExpired
                                ? const Color(0xFFFF6B6B)
                                : Colors.white.withValues(alpha: 0.85),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    OtpBoxes(
                      key: ValueKey(_boxesKey),
                      length: 6,
                      initialValue: _code.isNotEmpty ? _code : null,
                      controller: _otpController,
                      onChanged: (v) => setState(() => _code = v),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "Didn't get a code? ",
                            style: TextStyle(color: Colors.white, fontSize: 14),
                          ),
                          GestureDetector(
                            onTap: (_resending || _resendCooldown > 0)
                                ? null
                                : _resend,
                            child: Text(
                              _resending
                                  ? 'Sending...'
                                  : _resendCooldown > 0
                                  ? 'Resend in ${_resendCooldown}s'
                                  : 'Click to resend.',
                              style: TextStyle(
                                color: _resendCooldown > 0
                                    ? Colors.white.withValues(alpha: 0.6)
                                    : const Color(0xFFB5FF14),
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                decoration: _resendCooldown == 0
                                    ? TextDecoration.underline
                                    : TextDecoration.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        // Cancel Button
                        Expanded(
                          child: SizedBox(
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF0B0C1F),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                              ),
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        // Verify Button
                        Expanded(
                          child: SizedBox(
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0B0C1F),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                              ),
                              onPressed: (_verifying || isExpired)
                                  ? null
                                  : _verify,
                              child: Text(
                                _verifying ? 'Verifying...' : 'Verify',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
