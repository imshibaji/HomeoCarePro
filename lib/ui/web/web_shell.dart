import 'package:flutter/material.dart';
import '../../config/app_constants.dart';
import '../../config/app_meta.dart';
import '../../config/app_theme.dart';
import '../../state/homeo_controller.dart';
import '../shared/app_badges.dart';
import '../shared/feature_workspaces.dart';

/// MODERN WEB SAAS PORTAL SHELL (Web Browser / PWA)
/// Visual identity: Clean white top horizontal navbar with pill-style tab bar,
/// KPI summary strip, centered max-width dashboard container, and web-first card spacing.
class WebShell extends StatelessWidget {
  final HomeoController controller;

  const WebShell({super.key, required this.controller});

  static const _tabs = <(HomeoTab, IconData)>[
    (HomeoTab.diseases, Icons.local_hospital_outlined),
    (HomeoTab.search, Icons.search_rounded),
    (HomeoTab.repertory, Icons.analytics_outlined),
    (HomeoTab.composition, Icons.science_outlined),
    (HomeoTab.prescription, Icons.description_outlined),
    (HomeoTab.purchases, Icons.inventory_2_outlined),
    (HomeoTab.addEdit, Icons.add_box_outlined),
    (HomeoTab.settings, Icons.settings_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final s = controller.settings;
    final repo = controller.repository;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerBg = isDark ? AppTheme.darkSurface : Colors.white;
    final borderCol = isDark ? AppTheme.darkBorder : const Color(0xFFE5EAF0);
    final titleCol = isDark ? AppTheme.darkTextPrimary : const Color(0xFF0F172A);
    final inactivePillBg = isDark ? AppTheme.darkSurfaceAlt : const Color(0xFFF1F5F9);
    final inactivePillFg = isDark ? AppTheme.darkTextPrimary : const Color(0xFF334155);
    final primaryCol = isDark ? const Color(0xFF0E7490) : AppTheme.webPrimary;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          // Top Horizontal SaaS Header Bar
          Container(
            decoration: BoxDecoration(
              color: headerBg,
              border: Border(bottom: BorderSide(color: borderCol)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1320),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppTheme.webPrimary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: BrandLogoAvatar(logoBase64: s.appLogoBase64, size: 28, borderRadius: 6),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    s.appName,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: titleCol,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  AppBadge.teal('WEB PORTAL v${AppMeta.version}', fontSize: 10),
                                ],
                              ),
                              Text(
                                s.appTagline,
                                style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                              ),
                            ],
                          ),
                        ),
                        // Compact Web KPI pills
                        Flexible(
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            alignment: WrapAlignment.end,
                            children: [
                            _kpiPill(Icons.medication_outlined, '${repo.totalMedicines} Remedies'),
                            _kpiPill(Icons.fact_check_outlined, '${repo.totalSymptoms} Symptoms'),
                            _kpiPill(Icons.people_outline, '${repo.totalPatients} Patients'),
                            _kpiPill(Icons.inventory_outlined, '${repo.activeStockCount} Active Stock'),
                            ActionChip(
                              avatar: Icon(
                                switch (controller.themeMode) {
                                  AppThemeMode.auto => Icons.brightness_auto_rounded,
                                  AppThemeMode.day => Icons.light_mode_rounded,
                                  AppThemeMode.night => Icons.dark_mode_rounded,
                                },
                                size: 15,
                                color: primaryCol,
                              ),
                              label: Text(
                                controller.themeMode.label,
                                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: titleCol),
                              ),
                              onPressed: controller.cycleThemeMode,
                            ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Horizontal Pill Tab Bar
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _tabs.map((item) {
                          final tab = item.$1;
                          final icon = item.$2;
                          final active = controller.activeTab == tab;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () {
                                if (tab == HomeoTab.addEdit) controller.cancelEditMedicine();
                                controller.setTab(tab);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: active ? primaryCol : inactivePillBg,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(icon, size: 15, color: active ? Colors.white : inactivePillFg),
                                    const SizedBox(width: 6),
                                    Text(
                                      tab.shortLabel,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: active ? Colors.white : inactivePillFg,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Centered Portal Content Area
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1320),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: FeatureWorkspaceRouter(
                    controller: controller,
                    variant: LayoutVariant.web,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kpiPill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.webPrimary),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
          ),
        ],
      ),
    );
  }
}
