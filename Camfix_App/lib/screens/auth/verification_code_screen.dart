import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../l10n/language.dart';
import '../../services/api_client.dart';
import '../../services/auth_api.dart';
import '../../widgets/otp_boxes.dart';
import 'login_success_screen.dart';

/// Page 6 - Verification Code screen matching the design mockup.
class VerificationCodeScreen extends StatefulWidget {
  const VerificationCodeScreen({super.key});

  @override
  State<VerificationCodeScreen> createState() => _VerificationCodeScreenState();
}

class _VerificationCodeScreenState extends State<VerificationCodeScreen> {
  String _phone = '';
  String? _verificationId;
  int? _resendToken;
  String _code = '';
  bool _verifying = false;
  bool _resending = false;
  int _boxesKey = 0;
  bool _argsRead = false;
  final _otpController = OtpController();

  @override
  void dispose() {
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
      _phone = (args['phone'] ?? '').toString();
      _verificationId = (args['verificationId'] as String?)?.trim();
      _resendToken = args['resendToken'] as int?;
      _code = '';
    } else if (args is String) {
      _phone = args;
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _verify() async {
    if (_code.length != 6) {
      _snack(AppStrings.t('errEnter6DigitCode'));
      return;
    }
    setState(() => _verifying = true);
    try {
      if (_verificationId != null && _verificationId!.isNotEmpty) {
        final cred = PhoneAuthProvider.credential(
          verificationId: _verificationId!,
          smsCode: _code.trim(),
        );
        final userCred = await FirebaseAuth.instance.signInWithCredential(cred);
        final idToken = await userCred.user?.getIdToken();
        if (idToken == null) {
          throw Exception('Firebase token could not be obtained');
        }
        await AuthApi.instance.loginWithFirebasePhone(idToken);
      } else {
        await AuthApi.instance.verifyPhoneOtp(_phone, _code);
      }
      if (!mounted) return;
      goToDashboardAfterLogin(context);
    } catch (e) {
      if (!mounted) return;
      _snack(_readable(e));
      setState(() {
        _code = '';
        _boxesKey++;
      });
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  Future<void> _resend() async {
    setState(() => _resending = true);
    if (_verificationId != null && _verificationId!.isNotEmpty) {
      try {
        if (kDebugMode) {
          await FirebaseAuth.instance.setSettings(
            appVerificationDisabledForTesting: true,
          );
        }
        await FirebaseAuth.instance.verifyPhoneNumber(
          phoneNumber: _phone,
          forceResendingToken: _resendToken,
          verificationCompleted: (PhoneAuthCredential credential) async {
            try {
              final userCred = await FirebaseAuth.instance.signInWithCredential(
                credential,
              );
              final idToken = await userCred.user?.getIdToken();
              if (idToken != null) {
                await AuthApi.instance.loginWithFirebasePhone(idToken);
                if (mounted) goToDashboardAfterLogin(context);
              }
            } catch (_) {}
          },
          verificationFailed: (FirebaseAuthException e) {
            if (mounted) {
              setState(() => _resending = false);
              _snack('Firebase: ${e.message ?? e.code}');
            }
          },
          codeSent: (String verificationId, int? resendToken) {
            if (mounted) {
              setState(() {
                _verificationId = verificationId;
                _resendToken = resendToken;
                _resending = false;
              });
              _snack(AppStrings.t('newCodeSent'));
            }
          },
          codeAutoRetrievalTimeout: (String verificationId) {},
        );
      } catch (e) {
        if (mounted) {
          setState(() => _resending = false);
          _snack('$e');
        }
      }
      return;
    }
    try {
      await AuthApi.instance.requestPhoneOtp(_phone);
      if (!mounted) return;
      setState(() => _resending = false);
      _snack(AppStrings.t('newCodeSent'));
    } catch (e) {
      if (mounted) {
        setState(() => _resending = false);
        _snack(_readable(e));
      }
    }
  }

  String _readable(Object e) {
    if (e is ApiException) return e.message;
    return e.toString().replaceFirst('Exception: ', '');
  }

  @override
  Widget build(BuildContext context) {
    // Format display phone without country code or with it nicely formatted
    final displayPhone = _phone.replaceAll(' ', '');

    return Scaffold(
      backgroundColor: const Color(
        0xFF1E5BF8,
      ), // Vibrant royal blue from mockup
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
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.2),
                          ),
                          child: const Icon(
                            Icons.arrow_back,
                            size: 20,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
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
                            text: displayPhone,
                            style: const TextStyle(
                              color: Color(
                                0xFFB5FF14,
                              ), // bright lime/yellow from mockup
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    OtpBoxes(
                      key: ValueKey(_boxesKey),
                      length: 6,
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
                            onTap: _resending ? null : _resend,
                            child: Text(
                              _resending ? 'Sending...' : 'Click to resend.',
                              style: const TextStyle(
                                color: Color(
                                  0xFFFACC15,
                                ), // Gold/yellow from mockup
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        // Cancel Button (White/Light button from mockup)
                        Expanded(
                          child: SizedBox(
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(
                                  0xFFF1F5F9,
                                ), // Light grey/white
                                foregroundColor: const Color(0xFF0F172A),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        // Verify Button (Black/Navy button from mockup)
                        Expanded(
                          child: SizedBox(
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(
                                  0xFF0B0F19,
                                ), // Dark black/navy
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: _verifying ? null : _verify,
                              child: Text(
                                _verifying ? 'Verifying...' : 'Verify',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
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
