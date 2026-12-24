import 'package:flutter/material.dart';
import '../../config/app_constants.dart';
import '../../config/app_meta.dart';
import '../../config/app_theme.dart';
import '../../state/homeo_controller.dart';
import '../shared/app_badges.dart';
import '../shared/feature_workspaces.dart';

/// NATIVE DESKTOP STUDIO SHELL (Windows / macOS / Linux)
/// Visual identity: Persistent deep-teal left sidebar, split master-detail workspace,
/// clinical disclaimer footer, and dense desktop-ready tables.
class DesktopShell extends StatelessWidget {
  final HomeoController controller;

  const DesktopShell({super.key, required this.controller});

  static const _navItems = <(HomeoTab, IconData)>[
    (HomeoTab.diseases, Icons.local_hospital_outlined),
    (HomeoTab.search, Icons.search_rounded),
    (HomeoTab.repertory, Icons.medical_services_outlined),
    (HomeoTab.composition, Icons.science_outlined),
    (HomeoTab.prescription, Icons.assignment_outlined),
    (HomeoTab.purchases, Icons.shopping_bag_outlined),
    (HomeoTab.addEdit, Icons.add_circle_outline),
    (HomeoTab.settings, Icons.settings_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final s = controller.settings;
    return Scaffold(
      body: Row(
        children: [
          // Deep Teal Persistent Sidebar (auto-compacts on narrow preview windows)
          Container(
            width: MediaQuery.of(context).size.width < 820 ? 190 : 260,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppTheme.tealPrimary, AppTheme.tealDark],
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Brand block
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 2, 8, 18),
                  child: Row(
                    children: [
                      BrandLogoAvatar(logoBase64: s.appLogoBase64, size: 40, borderRadius: 10),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.appName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              s.appTagline,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Color(0xFFA5D8E6), fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(color: Colors.white.withOpacity(0.14), height: 1),
                const SizedBox(height: 14),
                Expanded(
                  child: ListView(
                    children: _navItems.map((item) {
                      final tab = item.$1;
                      final icon = item.$2;
                      final active = controller.activeTab == tab;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Material(
                          color: active ? AppTheme.tealAccent : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () {
                              if (tab == HomeoTab.addEdit) {
                                controller.cancelEditMedicine();
                              }
                              controller.setTab(tab);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              child: Row(
                                children: [
                                  Icon(icon, size: 19, color: active ? Colors.white : const Color(0xFFD6EEF5)),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      tab.title,
                                      style: TextStyle(
                                        color: active ? Colors.white : const Color(0xFFD6EEF5),
                                        fontSize: 14,
                                        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: controller.cycleThemeMode,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            switch (controller.themeMode) {
                              AppThemeMode.auto => Icons.brightness_auto_rounded,
                              AppThemeMode.day => Icons.light_mode_rounded,
                              AppThemeMode.night => Icons.dark_mode_rounded,
                            },
                            size: 16,
                            color: const Color(0xFFD6EEF5),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              controller.themeMode.label,
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                          const Icon(Icons.swap_horiz_rounded, size: 15, color: Color(0xFF93C5D6)),
                        ],
                      ),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.22),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Disclaimer: ${AppConstants.defaultDisclaimer}',
                        style: TextStyle(color: Color(0xFFCBE7EF), fontSize: 10.5, height: 1.4),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Desktop Studio • v${AppMeta.version}',
                        style: const TextStyle(color: Color(0xFF93C5D6), fontSize: 10, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Main Split-Pane Workspace
          Expanded(
            child: Column(
              children: [
                if (controller.updateInfo.state == 'available')
                  Container(
                    width: double.infinity,
                    color: const Color(0xFFDCFCE7),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    child: Row(
                      children: [
                        const Icon(Icons.system_update, color: Color(0xFF15803D), size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'New Update Available (v${controller.updateInfo.version})! Visit Settings to update.',
                            style: const TextStyle(color: Color(0xFF166534), fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    child: FeatureWorkspaceRouter(
                      controller: controller,
                      variant: LayoutVariant.desktop,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
