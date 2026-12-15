/// Build-time configuration, passed with `--dart-define` (no URLs or keys in source).
///
/// ```
/// flutter run --dart-define=API_BASE_URL=https://fieldops.smkmc.gov.in
/// ```
class Env {
  Env._();

  /// Server origin without `/api/v1` (the generated client adds the path).
  static const String _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Android `versionCode`, compared with the server's minimum version.
  static const int versionCode =
      int.fromEnvironment('APP_VERSION_CODE', defaultValue: 1);

  /// Google's online satellite map. Optional: without a key the app never contacts Google.
  /// The Android build reads the same define for its manifest (android/app/build.gradle.kts).
  static const bool hasGoogleMaps = String.fromEnvironment('GOOGLE_MAPS_KEY') != '';

  /// IT help desk shown under More > IT Help Desk. Optional: without them the app sends
  /// people to their supervisor or ward office.
  static const String supportPhone = String.fromEnvironment('SUPPORT_PHONE');
  static const String supportEmail = String.fromEnvironment('SUPPORT_EMAIL');

  static bool get isConfigured => _apiBaseUrl.isNotEmpty;

  static String get apiBaseUrl => _apiBaseUrl.replaceAll(RegExp(r'/+$'), '');
}
