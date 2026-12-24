import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/app_meta.dart';
import '../models/homeo_models.dart';

/// Multi-platform semantic version update checker backed by GitHub Releases.
///
/// NOTE FOR GOOGLE PLAY STORE:
/// Google Play policy prohibits sideloading APKs from GitHub inside Play Store
/// builds. Use Play Store In-App Updates for Play releases, and GitHub Releases
/// direct download assets for sideloaded Android APK, Windows, macOS, Linux, & Web.
class UpdateService {
  static String expectedAssetName() {
    if (kIsWeb) return 'homeocare-pro-web.zip';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'homeocare-pro-android.apk',
      TargetPlatform.windows => 'homeocare-pro-windows.zip',
      TargetPlatform.macOS => 'homeocare-pro-macos.zip',
      TargetPlatform.linux => 'homeocare-pro-linux.zip',
      TargetPlatform.iOS => 'TestFlight / App Store',
      TargetPlatform.fuchsia => 'homeocare-pro-web.zip',
    };
  }

  static String installHintForPlatform() {
    if (kIsWeb) {
      return 'Hard-refresh your browser (Ctrl+Shift+R / Cmd+Shift+R) or redeploy the web zip.';
    }
    return switch (defaultTargetPlatform) {
      TargetPlatform.android =>
        'For Google Play installs, update via Play Store. For direct APK installs, download homeocare-pro-android.apk and tap Install (enable "Install unknown apps" once).',
      TargetPlatform.windows =>
        'Download homeocare-pro-windows.zip, extract, and replace your existing HomeoCarePro folder.',
      TargetPlatform.macOS =>
        'Download homeocare-pro-macos.zip, extract, and drag HomeoCarePro.app into /Applications (replace existing).',
      TargetPlatform.linux =>
        'Download homeocare-pro-linux.zip, extract, and replace the existing bundle directory.',
      TargetPlatform.iOS =>
        'Open App Store or TestFlight to install the latest signed release.',
      TargetPlatform.fuchsia => 'Download the latest release package from GitHub Releases.',
    };
  }

  static Future<UpdateInfo> checkForUpdates({bool silent = false}) async {
    if (!AppMeta.autoUpdatesEnabled) {
      return UpdateInfo(
        state: silent ? 'idle' : 'disabled',
        version: AppMeta.version,
        message: 'You are on the latest available version (v${AppMeta.version}).',
      );
    }

    if (AppMeta.githubOwner == 'YOUR_GITHUB_USERNAME') {
      return UpdateInfo(
        state: silent ? 'idle' : 'up-to-date',
        version: AppMeta.version,
        message:
            'Configure AppMeta.githubOwner in lib/config/app_meta.dart to enable live GitHub Releases checks (current: v${AppMeta.version}).',
        releasePageUrl: AppMeta.releasesPageUrl,
        installHint: installHintForPlatform(),
      );
    }

    try {
      final response = await http
          .get(
            Uri.parse(AppMeta.releasesApiUrl),
            headers: {'Accept': 'application/vnd.github+json'},
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) {
        return UpdateInfo(
          state: silent ? 'idle' : 'error',
          message: 'Unable to reach GitHub Releases (HTTP ${response.statusCode}).',
          releasePageUrl: AppMeta.releasesPageUrl,
        );
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final rawTag = (data['tag_name'] ?? '').toString().trim();
      final remoteVersion = rawTag.startsWith('v') ? rawTag.substring(1) : rawTag;
      final htmlUrl = (data['html_url'] ?? AppMeta.releasesPageUrl).toString();
      final notes = (data['body'] ?? '').toString().trim();

      // Match platform-specific direct download asset if published
      final targetAsset = expectedAssetName();
      String directDownloadUrl = htmlUrl;
      String matchedAsset = '';
      final rawAssets = data['assets'];
      if (rawAssets is List) {
        for (final item in rawAssets) {
          if (item is Map<String, dynamic>) {
            final name = (item['name'] ?? '').toString();
            final url = (item['browser_download_url'] ?? '').toString();
            if (name == targetAsset && url.isNotEmpty) {
              matchedAsset = name;
              directDownloadUrl = url;
              break;
            }
          }
        }
      }

      if (compareVersions(remoteVersion, AppMeta.version) > 0) {
        return UpdateInfo(
          state: 'available',
          version: remoteVersion,
          message: 'New version v$remoteVersion is available!',
          downloadUrl: directDownloadUrl,
          assetName: matchedAsset.isNotEmpty ? matchedAsset : targetAsset,
          releaseNotes: notes,
          installHint: installHintForPlatform(),
          releasePageUrl: htmlUrl,
        );
      }

      return UpdateInfo(
        state: silent ? 'idle' : 'up-to-date',
        version: AppMeta.version,
        message: 'You are on the latest version (v${AppMeta.version}).',
        releasePageUrl: htmlUrl,
      );
    } catch (e) {
      return UpdateInfo(
        state: silent ? 'idle' : 'error',
        message: 'Update check failed: $e',
        releasePageUrl: AppMeta.releasesPageUrl,
      );
    }
  }

  /// Returns > 0 if `a > b`, 0 if equal, < 0 if `a < b` (e.g. 1.0.2 vs 1.0.1).
  static int compareVersions(String a, String b) {
    final pa = a.split('+').first.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final pb = b.split('+').first.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final len = pa.length > pb.length ? pa.length : pb.length;
    for (var i = 0; i < len; i++) {
      final va = i < pa.length ? pa[i] : 0;
      final vb = i < pb.length ? pb[i] : 0;
      if (va != vb) return va.compareTo(vb);
    }
    return 0;
  }
}
