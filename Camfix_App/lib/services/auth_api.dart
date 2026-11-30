import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' hide UserInfo;

import '../models/user_info.dart';
import 'api_client.dart';
import 'bookings_store.dart';
import 'current_user.dart';
import 'favorites_api.dart';
import 'notifications_store.dart';
import 'profile_image.dart';
import 'saved_card_store.dart';
import 'search_history_store.dart';
import 'token_store.dart';

/// Result of requesting a phone OTP. [devCode] is only populated while the
/// backend runs with `app.otp.expose-code=true` (no SMS provider wired yet).
class OtpRequestResult {
  const OtpRequestResult({required this.message, this.devCode});
  final String message;
  final String? devCode;
}

/// Auth calls against `/api/auth/*`. On a successful sign-in the returned JWT
/// is persisted via [TokenStore].
class AuthApi {
  AuthApi._();
  static final AuthApi instance = AuthApi._();

  final _client = ApiClient.instance;

  /// `POST /api/auth/login` — email + password. Stores the JWT on success.
  Future<String> login(String email, String password) async {
    final cleanEmail = email.contains('@')
        ? email.trim().toLowerCase()
        : email.trim();
    final json = await _client.postJson('/api/auth/login', {
      'email': cleanEmail,
      'password': password,
    });
    return _storeToken(json);
  }

  /// `POST /api/auth/google` — exchange a Google ID token (from the real
  /// Google account picker via `google_sign_in`) for our JWT. Stores the JWT
  /// on success.
  Future<String> loginWithGoogle(String idToken) async {
    final json = await _client.postJson('/api/auth/google', {
      'idToken': idToken,
    });
    return _storeToken(json);
  }

  /// `POST /api/auth/firebase-phone` — exchange a Firebase ID token (from Firebase
  /// Phone Auth) for our JWT. Stores the JWT on success.
  Future<String> loginWithFirebasePhone(String idToken) async {
    final json = await _client.postJson('/api/auth/firebase-phone', {
      'idToken': idToken,
    });
    return _storeToken(json);
  }

  /// `POST /api/auth/register` — email + password (name / phone optional).
  /// The backend returns a JWT immediately (auto-login).
  Future<String> register(
    String email,
    String password, {
    String? firstName,
    String? lastName,
    String? phoneNumber,
  }) async {
    final json = await _client.postJson('/api/auth/register', {
      'email': email,
      'password': password,
      if (firstName != null) 'firstName': firstName,
      if (lastName != null) 'lastName': lastName,
      if (phoneNumber != null) 'phoneNumber': phoneNumber,
    });
    return _storeToken(json);
  }

  Future<String> _storeToken(Map<String, dynamic> json) async {
    final token = (json['token'] ?? '').toString();
    if (token.isEmpty) throw ApiException(500, 'No token in response');
    FavoritesApi.instance.clear();
    BookingsStore.instance.clear();
    NotificationsStore.instance.clear();
    await TokenStore.instance.save(token);
    // Pull the freshly-signed-in user's profile (fire and forget).
    unawaited(CurrentUser.instance.refresh());
    return token;
  }

  /// Clears all cached user session data and local history (search history,
  /// remembered emails, saved card, profile image, bookings, favorites,
  /// notifications) when no user is signed in or when signing out.
  Future<void> clearUserHistory() async {
    await TokenStore.instance.clear(clearEmails: true);
    CurrentUser.instance.clear();
    FavoritesApi.instance.clear();
    BookingsStore.instance.clear();
    NotificationsStore.instance.clear();
    await SearchHistoryStore.instance.clear();
    await SavedCardStore.instance.clear();
    await ProfileImage.instance.clear();
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
  }

  /// Signs out the current user and wipes all local user history.
  Future<void> signOut() => clearUserHistory();

  /// `GET /api/auth/me` — the signed-in user's profile.
  Future<UserInfo> me() async {
    final json = await _client.getJson('/api/auth/me');
    return UserInfo.fromJson(json);
  }

  /// `PUT /api/auth/me` — update name / phone / date of birth.
  Future<UserInfo> updateProfile({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? dateOfBirth,
  }) async {
    final json = await _client.putJson('/api/auth/me', {
      if (firstName != null) 'firstName': firstName,
      if (lastName != null) 'lastName': lastName,
      if (phoneNumber != null) 'phoneNumber': phoneNumber,
      if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
    });
    final user = UserInfo.fromJson(json);
    CurrentUser.instance.set(user);
    return user;
  }

  /// `POST /api/auth/phone/request-otp` — sends a code by SMS to [phoneNumber].
  Future<OtpRequestResult> requestPhoneOtp(String phoneNumber) =>
      _requestOtp('/api/auth/phone/request-otp', {'phoneNumber': phoneNumber});

  /// `POST /api/auth/email/request-otp` — sends a code by email to [email].
  Future<OtpRequestResult> requestEmailOtp(String email) =>
      _requestOtp('/api/auth/email/request-otp', {'email': email});

  /// `POST /api/auth/send-otp` — production 6-digit email OTP.
  Future<Map<String, dynamic>> sendOtp(String email, {String? purpose}) async {
    return _client.postJson('/api/auth/send-otp', {
      'email': email,
      if (purpose != null) 'purpose': purpose,
    });
  }

  /// `POST /api/auth/verify-otp` — production 6-digit email OTP verification.
  Future<String> verifyOtp(String email, String otp, {String? purpose}) async {
    final json = await _client.postJson('/api/auth/verify-otp', {
      'email': email,
      'otp': otp,
      if (purpose != null) 'purpose': purpose,
    });
    return _storeToken(json);
  }

  /// `POST /api/auth/resend-otp` — resend 6-digit email OTP with cooldown.
  Future<Map<String, dynamic>> resendOtp(
    String email, {
    String? purpose,
  }) async {
    return _client.postJson('/api/auth/resend-otp', {
      'email': email,
      if (purpose != null) 'purpose': purpose,
    });
  }

  /// `POST /api/auth/email/verify-otp` — verifies [code]; on success stores the
  /// JWT and returns it. First verification for an address also creates the user.
  Future<String> verifyEmailOtp(String email, String code) async {
    final json = await _client.postJson('/api/auth/email/verify-otp', {
      'email': email,
      'code': code,
    });
    return _storeToken(json);
  }

  /// `PUT /api/auth/me/password` — sets a new password for the signed-in
  /// user. Reached after an OTP-verified "forgot password" flow (that OTP
  /// step already stores a session token), and doubles as a plain "change
  /// password" for anyone already signed in. Stores the refreshed token.
  Future<String> setPassword(String newPassword) async {
    final json = await _client.putJson('/api/auth/me/password', {
      'newPassword': newPassword,
    });
    return _storeToken(json);
  }

  Future<OtpRequestResult> _requestOtp(
    String path,
    Map<String, dynamic> body,
  ) async {
    final json = await _client.postJson(path, body);
    return OtpRequestResult(
      message: (json['message'] ?? 'OTP sent').toString(),
      devCode: json['devCode']?.toString(),
    );
  }

  /// `POST /api/auth/phone/verify-otp` — verifies [code]; on success stores the
  /// JWT and returns it. First verification for a number also creates the user.
  Future<String> verifyPhoneOtp(String phoneNumber, String code) async {
    final json = await _client.postJson('/api/auth/phone/verify-otp', {
      'phoneNumber': phoneNumber,
      'code': code,
    });
    return _storeToken(json);
  }
}
