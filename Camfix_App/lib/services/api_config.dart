import 'package:shared_preferences/shared_preferences.dart';

/// Resolves the single backend base URL used by every app role.
/// Supports in-app device storage so users and devices can connect from any network.
abstract final class ApiConfig {
  // v3 automatically purges legacy or local-IP URLs saved by previous versions.
  static const String _storageKey = 'custom_api_base_url_v3';
  static String? _savedUrl;

  static const String _override = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: '',
  );

  /// Custom domain configured for production
  static const String domainUrl = 'https://api.camonline.store';

  /// Public API exposed through the named Cloudflare tunnel.
  static const String liveTunnelUrl = domainUrl;

  /// Stable release endpoint backed by the named Cloudflare tunnel.
  static const String defaultProductionUrl = domainUrl;

  /// Loads saved custom server URL from device storage on launch.
  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _savedUrl = prefs.getString(_storageKey);
    } catch (_) {}
  }

  /// The active base URL.
  static String get baseUrl {
    // 1. Prioritize user's custom URL saved on device storage (ignore legacy loopback IPs)
    if (_savedUrl != null &&
        _savedUrl!.trim().isNotEmpty &&
        !_savedUrl!.contains('10.0.2.2') &&
        !_savedUrl!.contains('127.0.0.1')) {
      return _savedUrl!.trim();
    }

    // 2. Compile-time override passed via --dart-define=API_BASE_URL=...
    if (_override.isNotEmpty) return _override;

    // 3. Default to public production domain so users can access from anywhere
    // (4G/5G mobile data, home Wi-Fi, or abroad) without timeout.
    return defaultProductionUrl;
  }

  /// Save or change the server URL directly on the phone
  static Future<void> setCustomUrl(String? url) async {
    final clean = url?.trim().replaceAll(RegExp(r'/+$'), '') ?? '';
    _savedUrl = clean.isEmpty ? null : clean;
    final prefs = await SharedPreferences.getInstance();
    if (_savedUrl == null) {
      await prefs.remove(_storageKey);
    } else {
      await prefs.setString(_storageKey, _savedUrl!);
    }
  }

  static String? get customUrl => _savedUrl;
}
