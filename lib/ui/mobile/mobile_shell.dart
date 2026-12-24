import 'package:flutter/material.dart';
import '../../config/app_constants.dart';
import '../../config/app_meta.dart';
import '../../config/app_theme.dart';
import '../../state/homeo_controller.dart';
import '../shared/app_badges.dart';
import '../shared/feature_workspaces.dart';

/// MOBILE-FIRST UI SHELL (Android / iOS)
/// Visual identity: Compact rounded AppBar, bottom NavigationBar with 4 primary tabs
/// + "More" bottom sheet for Stock, Add Medicine & Settings, touch-friendly card stacks.
class MobileShell extends StatelessWidget {
  final HomeoController controller;

  const MobileShell({super.key, required this.controller});

  static const _primaryTabs = [
    HomeoTab.diseases,
    HomeoTab.search,
    HomeoTab.repertory,
    HomeoTab.prescription,
  ];

  void _openMoreSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'More Tools & Settings',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              _moreTile(ctx, HomeoTab.composition, Icons.science_outlined, 'Composition Builder & Alerts'),
              _moreTile(ctx, HomeoTab.purchases, Icons.inventory_2_outlined, 'Purchase & Stock History'),
              _moreTile(ctx, HomeoTab.addEdit, Icons.add_box_outlined, 'Add / Edit Medicine'),
              _moreTile(ctx, HomeoTab.settings, Icons.tune_rounded, 'Settings, Backup & Updates'),
              const Divider(height: 20),
              Text(
                '${controller.settings.appName} • Mobile v${AppMeta.version}',
                style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _moreTile(BuildContext ctx, HomeoTab tab, IconData icon, String subtitle) {
    final active = controller.activeTab == tab;
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      tileColor: active ? AppTheme.mobilePrimary.withOpacity(0.1) : null,
      leading: CircleAvatar(
        backgroundColor: AppTheme.mobilePrimary.withOpacity(0.12),
        child: Icon(icon, color: AppTheme.mobilePrimary, size: 20),
      ),
      title: Text(tab.title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {
        Navigator.of(ctx).pop();
        if (tab == HomeoTab.addEdit) controller.cancelEditMedicine();
        controller.setTab(tab);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = controller.settings;
    final primaryIdx = _primaryTabs.indexOf(controller.activeTab);
    final navIdx = primaryIdx >= 0 ? primaryIdx : 4;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 14,
        title: Row(
          children: [
            BrandLogoAvatar(logoBase64: s.appLogoBase64, size: 32, borderRadius: 9),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.appName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    controller.activeTab.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.85)),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Theme: ${controller.themeMode.label} (tap to switch)',
            onPressed: controller.cycleThemeMode,
            icon: Icon(switch (controller.themeMode) {
              AppThemeMode.auto => Icons.brightness_auto_rounded,
              AppThemeMode.day => Icons.light_mode_rounded,
              AppThemeMode.night => Icons.dark_mode_rounded,
            }),
          ),
          IconButton(
            tooltip: 'Quick Add Medicine',
            onPressed: () {
              controller.cancelEditMedicine();
              controller.setTab(HomeoTab.addEdit);
            },
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => controller.setTab(HomeoTab.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (controller.updateInfo.state == 'available')
              Material(
                color: const Color(0xFFDCFCE7),
                child: InkWell(
                  onTap: () => controller.setTab(HomeoTab.settings),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.system_update, color: Color(0xFF15803D), size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Update v${controller.updateInfo.version} available — Tap to download',
                            style: const TextStyle(
                              color: Color(0xFF166534),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: Color(0xFF166534)),
                      ],
                    ),
                  ),
                ),
              ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: FeatureWorkspaceRouter(
                  controller: controller,
                  variant: LayoutVariant.mobile,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navIdx,
        onDestinationSelected: (idx) {
          if (idx == 4) {
            _openMoreSheet(context);
          } else {
            controller.setTab(_primaryTabs[idx]);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.local_hospital_outlined),
            selectedIcon: Icon(Icons.local_hospital_rounded),
            label: 'Diseases',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search_rounded),
            label: 'Remedies',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_rounded),
            selectedIcon: Icon(Icons.fact_check_rounded),
            label: 'Repertory',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Rx & Bill',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_rounded),
            selectedIcon: Icon(Icons.menu_open_rounded),
            label: 'More',
          ),
        ],
      ),
    );
  }
}
