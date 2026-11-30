import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../l10n/language.dart';
import '../services/api_client.dart';
import '../services/auth_api.dart';
import '../services/gmail_connect.dart';
import '../services/token_store.dart';
import '../services/web_wrapper.dart' as web;
import 'google_logo_widget.dart';

/// "Continue with Google" — picks an email straight from a real Google
/// account, never a password typed into this app.
///
/// * Web: renders Google's own Sign-In button (`accounts.google.com`'s
///   widget). Tapping it opens Google's real "choose an account" picker.
/// * Android / iOS: our own button opens the native account chooser via
///   `GoogleSignIn.authenticate()`.
/// * Not configured yet (no `GOOGLE_SIGNIN_CLIENT_ID` dart-define): falls
///   back to emailing a one-time code so sign-in still works.
class GoogleSignInButton extends StatefulWidget {
  const GoogleSignInButton({super.key});

  static const String _clientId = String.fromEnvironment(
    'GOOGLE_SIGNIN_CLIENT_ID',
    defaultValue: '53939267507-ldoesbrn8j7i91lgsqlmnhh0iaj6nbjg.apps.googleusercontent.com',
  );
  static bool get configured => _clientId.isNotEmpty;

  @override
  State<GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends State<GoogleSignInButton> {
  bool _ready = false;
  bool _busy = false;
  bool _initFailed = false;

  @override
  void initState() {
    super.initState();
    if (GoogleSignInButton.configured) _init();
  }

  Future<void> _init() async {
    try {
      await GoogleSignIn.instance.initialize(
        clientId: kIsWeb ? GoogleSignInButton._clientId : null,
        serverClientId: GoogleSignInButton._clientId,
      );
      GoogleSignIn.instance.authenticationEvents.listen(
        _onEvent,
        onError: (Object e, StackTrace st) => _onError(e),
      );
      if (mounted) setState(() => _ready = true);
    } catch (e) {
      debugPrint('Google sign-in init failed: $e');
      if (mounted) setState(() => _initFailed = true);
    }
  }

  Future<void> _onEvent(GoogleSignInAuthenticationEvent event) async {
    final account = switch (event) {
      GoogleSignInAuthenticationEventSignIn() => event.user,
      GoogleSignInAuthenticationEventSignOut() => null,
    };
    final email = account?.email.trim().toLowerCase();
    if (email == null || email.isEmpty) return;

    setState(() => _busy = true);
    try {
      await TokenStore.instance.rememberEmail(email);
      await AuthApi.instance.requestEmailOtp(email);
      if (!mounted) return;
      Navigator.of(context).pushNamed(
        '/verify-email',
        arguments: {'email': email, 'mode': 'signup'},
      );
    } on ApiException catch (e) {
      _snack(e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _onError(Object e) {
    if (e is GoogleSignInException &&
        e.code == GoogleSignInExceptionCode.canceled) {
      return; // user dismissed the picker
    }
    _snack(e.toString().replaceFirst('Exception: ', ''));
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _authenticateNative() async {
    setState(() => _busy = true);
    try {
      await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled) {
        _snack(e.description ?? e.code.toString());
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!GoogleSignInButton.configured || _initFailed) {
      // Fallback: pick a remembered Gmail address or input one
      return OutlinedButton.icon(
        icon: const _GoogleG(),
        label: const Text(
          'Continue with google',
          style: TextStyle(
            color: Color(0xFF0B0C1F),
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF0B0C1F),
          side: const BorderSide(color: Color(0xFF0B0C1F), width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          minimumSize: const Size.fromHeight(50),
        ),
        onPressed: () => continueWithGmail(context),
      );
    }

    if (kIsWeb) {
      if (!_ready) {
        return const SizedBox(
          height: 48,
          child: Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      }
      return SizedBox(
        height: 48,
        width: double.infinity,
        child: web.renderButton(),
      );
    }

    return OutlinedButton.icon(
      icon: const _GoogleG(),
      label: Text(
        _busy ? AppStrings.t('signingIn') : 'Continue with google',
        style: const TextStyle(
          color: Color(0xFF0B0C1F),
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF0B0C1F),
        side: const BorderSide(color: Color(0xFF0B0C1F), width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        minimumSize: const Size.fromHeight(50),
      ),
      onPressed: _busy ? null : _authenticateNative,
    );
  }
}

class _GoogleG extends StatelessWidget {
  const _GoogleG();

  @override
  Widget build(BuildContext context) {
    return const GoogleLogoWidget(size: 20);
  }
}
