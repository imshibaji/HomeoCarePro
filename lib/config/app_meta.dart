/// Centralized application metadata, versioning & edition configuration.
///
/// When bumping the app version (e.g., 1.0.13 -> 1.0.14), update:
/// 1. `pubspec.yaml` (`version: 1.0.14+14`)
/// 2. `AppMeta.version` and `AppMeta.buildNumber` below
/// 3. `test/app_meta_test.dart`
class AppMeta {
  AppMeta._();

  static const String appName = 'HomeoCare Pro';
  static const String appTagline = 'Homeopathy Database & Clinic Studio';
  static const String packageId = 'com.shibaji.homeocarepro';
  static const String version = '1.0.29';
  static const int buildNumber = 29;
  static const String fullVersion = '$version+$buildNumber';

  /// Backend-only build-time edition flag (not exposed to end-user UI).
  /// Set to 'FREE' to disable auto-updates, or 'PREMIUM' to enable GitHub Releases update checks.
  static const String appEdition = 'PREMIUM';

  static bool get autoUpdatesEnabled => appEdition.toUpperCase() == 'PREMIUM';

  /// Live GitHub repository used for monitoring & downloading multi-platform releases.
  static const String githubOwner = 'imshibaji';
  static const String githubRepo = 'HomeoCarePro';
  static const String githubRepoUrl = 'https://github.com/$githubOwner/$githubRepo';
  static const String releasesApiUrl =
      'https://api.github.com/repos/$githubOwner/$githubRepo/releases/latest';
  static const String releasesPageUrl =
      'https://github.com/$githubOwner/$githubRepo/releases';
}
