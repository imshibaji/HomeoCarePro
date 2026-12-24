import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../config/app_constants.dart';
import '../config/app_theme.dart';
import '../state/homeo_controller.dart';
import 'desktop/desktop_shell.dart';
import 'mobile/mobile_shell.dart';
import 'web/web_shell.dart';

/// Detects the current runtime platform and mounts a completely separate UI shell:
/// - Android / iOS     -> Mobile-First UI (`MobileShell`)
/// - Web               -> Modern SaaS Web Portal UI (`WebShell`)
/// - Windows/Mac/Linux -> Native Studio Desktop UI (`DesktopShell`)
///
/// Also resolves Day (Light), Night (Dark), or Auto (System) theme mode dynamically.
class PlatformShellRouter extends StatelessWidget {
  final HomeoController controller;

  const PlatformShellRouter({super.key, required this.controller});

  UiPlatformMode _resolveMode() {
    if (controller.platformMode != UiPlatformMode.auto) {
      return controller.platformMode;
    }
    if (kIsWeb) {
      return UiPlatformMode.web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
        return UiPlatformMode.mobile;
      case TargetPlatform.windows:
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return UiPlatformMode.desktop;
    }
  }

  bool _resolveIsDark(BuildContext context) {
    return switch (controller.themeMode) {
      AppThemeMode.day => false,
      AppThemeMode.night => true,
      AppThemeMode.auto =>
        MediaQuery.platformBrightnessOf(context) == Brightness.dark,
    };
  }

  @override
  Widget build(BuildContext context) {
    final mode = _resolveMode();
    final isDark = _resolveIsDark(context);
    final theme = AppTheme.themeForMode(platform: mode, isDark: isDark);

    return Theme(
      data: theme,
      child: switch (mode) {
        UiPlatformMode.mobile => MobileShell(controller: controller),
        UiPlatformMode.web => WebShell(controller: controller),
        UiPlatformMode.desktop || UiPlatformMode.auto =>
          DesktopShell(controller: controller),
      },
    );
  }
}
