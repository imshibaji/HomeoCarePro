import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/app_constants.dart';
import '../../config/app_meta.dart';
import '../../config/app_theme.dart';
import '../../state/homeo_controller.dart';
import 'app_badges.dart';
import 'feature_workspaces.dart';

class SettingsWorkspace extends StatefulWidget {
  final HomeoController controller;
  final LayoutVariant variant;

  const SettingsWorkspace({
    super.key,
    required this.controller,
    required this.variant,
  });

  @override
  State<SettingsWorkspace> createState() => _SettingsWorkspaceState();
}

class _SettingsWorkspaceState extends State<SettingsWorkspace> {
  late final TextEditingController _appName;
  late final TextEditingController _appTagline;
  late final TextEditingController _clinicName;
  late final TextEditingController _doctorName;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _currency;
  late final TextEditingController _defaultFee;
  late final TextEditingController _address;
  late final TextEditingController _headerNote;
  late final TextEditingController _footerNote;
  String _logoBase64 = '';
  String _backupStatus = '';

  @override
  void initState() {
    super.initState();
    final s = widget.controller.settings;
    _appName = TextEditingController(text: s.appName);
    _appTagline = TextEditingController(text: s.appTagline);
    _clinicName = TextEditingController(text: s.clinicName);
    _doctorName = TextEditingController(text: s.doctorName);
    _phone = TextEditingController(text: s.clinicPhone);
    _email = TextEditingController(text: s.clinicEmail);
    _currency = TextEditingController(text: s.currencySymbol);
    _defaultFee = TextEditingController(text: s.defaultVisitingFee.toStringAsFixed(0));
    _address = TextEditingController(text: s.clinicAddress);
    _headerNote = TextEditingController(text: s.invoiceHeaderNote);
    _footerNote = TextEditingController(text: s.invoiceFooterNote);
    _logoBase64 = s.appLogoBase64;
  }

  @override
  void dispose() {
    _appName.dispose();
    _appTagline.dispose();
    _clinicName.dispose();
    _doctorName.dispose();
    _phone.dispose();
    _email.dispose();
    _currency.dispose();
    _defaultFee.dispose();
    _address.dispose();
    _headerNote.dispose();
    _footerNote.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    try {
      final file = await FilePicker.pickFile(type: FileType.image);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.isNotEmpty) {
        setState(() {
          _logoBase64 = base64Encode(bytes);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not pick logo: $e')),
      );
    }
  }

  Future<void> _saveSettings() async {
    final next = widget.controller.settings.copyWith(
      appName: _appName.text.trim().isEmpty ? AppMeta.appName : _appName.text.trim(),
      appTagline: _appTagline.text.trim(),
      appLogoBase64: _logoBase64,
      clinicName: _clinicName.text.trim(),
      doctorName: _doctorName.text.trim(),
      clinicPhone: _phone.text.trim(),
      clinicEmail: _email.text.trim(),
      currencySymbol: _currency.text.trim().isEmpty ? '₹' : _currency.text.trim(),
      defaultVisitingFee: double.tryParse(_defaultFee.text.trim()) ?? widget.controller.settings.defaultVisitingFee,
      clinicAddress: _address.text.trim(),
      invoiceHeaderNote: _headerNote.text.trim(),
      invoiceFooterNote: _footerNote.text.trim(),
    );
    await widget.controller.saveSettings(next);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings saved successfully!')),
    );
  }

  Future<void> _copyJsonBackup() async {
    final jsonStr = const JsonEncoder.withIndent('  ').convert(widget.controller.exportBackupJson());
    await Clipboard.setData(ClipboardData(text: jsonStr));
    setState(() => _backupStatus = 'Full JSON backup copied to clipboard! Paste & save as .json for migration.');
  }

  Future<void> _importJsonBackup() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final raw = utf8.decode(bytes);
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final count = await widget.controller.restoreBackupJson(decoded);
      setState(() => _backupStatus = 'Database restored successfully ($count medicines loaded)!');
    } catch (e) {
      setState(() => _backupStatus = 'Restore failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final isMobile = widget.variant == LayoutVariant.mobile;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. UI Layout Mode Selector (Preview Mobile / Desktop / Web UIs anytime)
          Card(
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 14 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('1. Platform UI Mode', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.primaryHeading(context))),
                  const SizedBox(height: 4),
                  const Text(
                    'HomeoCare Pro ships with 3 completely separate UIs for Mobile, Desktop, and Web. Leave on Auto or preview any UI below.',
                    style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: UiPlatformMode.values.map((m) {
                      return ChoiceChip(
                        label: Text(m.label),
                        selected: c.platformMode == m,
                        onSelected: (_) => c.setPlatformMode(m),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  const Text(
                    'Appearance (Day / Night / Auto)',
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Choose Auto to follow device theme, or lock Day (Light) / Night (Dark) mode separately.',
                    style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppThemeMode.values.map((mode) {
                      final icon = switch (mode) {
                        AppThemeMode.auto => Icons.brightness_auto_rounded,
                        AppThemeMode.day => Icons.light_mode_rounded,
                        AppThemeMode.night => Icons.dark_mode_rounded,
                      };
                      return ChoiceChip(
                        avatar: Icon(icon, size: 16),
                        label: Text(mode.label),
                        selected: c.themeMode == mode,
                        onSelected: (_) => c.setThemeMode(mode),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 2. Branding & Invoice Settings
          Card(
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 14 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('2. App Branding & Invoice Details',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.primaryHeading(context))),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      BrandLogoAvatar(logoBase64: _logoBase64, size: 54, borderRadius: 10),
                      const SizedBox(width: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton.icon(onPressed: _pickLogo, icon: const Icon(Icons.upload_outlined, size: 17), label: Text('Upload Logo')),
                          if (_logoBase64.isNotEmpty)
                            TextButton(onPressed: () => setState(() => _logoBase64 = ''), child: const Text('Remove')),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(width: isMobile ? double.infinity : 280, child: TextField(controller: _appName, decoration: const InputDecoration(labelText: 'Application Name'))),
                      SizedBox(width: isMobile ? double.infinity : 320, child: TextField(controller: _appTagline, decoration: const InputDecoration(labelText: 'Tagline'))),
                      SizedBox(width: isMobile ? double.infinity : 280, child: TextField(controller: _clinicName, decoration: const InputDecoration(labelText: 'Clinic / Shop Name'))),
                      SizedBox(width: isMobile ? double.infinity : 320, child: TextField(controller: _doctorName, decoration: const InputDecoration(labelText: 'Doctor Name & Reg. No'))),
                      SizedBox(width: isMobile ? double.infinity : 220, child: TextField(controller: _phone, decoration: const InputDecoration(labelText: 'Phone'))),
                      SizedBox(width: isMobile ? double.infinity : 240, child: TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email / Website'))),
                      SizedBox(width: 110, child: TextField(controller: _currency, decoration: const InputDecoration(labelText: 'Currency'))),
                      SizedBox(
                        width: isMobile ? 160 : 170,
                        child: TextField(
                          controller: _defaultFee,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Default Visiting Fee'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(controller: _address, maxLines: 2, decoration: const InputDecoration(labelText: 'Clinic Full Address')),
                  const SizedBox(height: 12),
                  TextField(controller: _headerNote, decoration: const InputDecoration(labelText: 'Invoice Header Note / Timing')),
                  const SizedBox(height: 12),
                  TextField(controller: _footerNote, decoration: const InputDecoration(labelText: 'Invoice Footer Note / Terms')),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: _saveSettings,
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text('Save Settings'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 3. Full JSON Backup & Restore (Compatible with Electron v1 backups)
          Card(
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 14 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('3. Database Backup & Restore (Migration Compatible)',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.primaryHeading(context))),
                  const SizedBox(height: 4),
                  Text(
                    'Portable JSON backup compatible with the original JavaScript/Electron HomeoCare Pro database format.',
                    style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _copyJsonBackup,
                        icon: const Icon(Icons.copy_all_outlined, size: 17),
                        label: const Text('Copy Full JSON Backup'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _importJsonBackup,
                        icon: const Icon(Icons.upload_file_outlined, size: 17),
                        label: const Text('Restore from JSON File'),
                      ),
                    ],
                  ),
                  if (_backupStatus.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    AlertBanner(level: 'info', title: 'Backup', message: _backupStatus),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 4. Version & GitHub Releases Update Check
          Card(
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 14 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('4. Software Updates',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.primaryHeading(context))),
                  const SizedBox(height: 4),
                  Text('Current Installed Version: v${AppMeta.version} (Build ${AppMeta.buildNumber})'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => c.checkForUpdates(silent: false),
                        icon: const Icon(Icons.refresh_rounded, size: 17),
                        label: const Text('Check for Updates'),
                      ),
                      if (c.updateInfo.downloadUrl.isNotEmpty)
                        ElevatedButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(ClipboardData(text: c.updateInfo.downloadUrl));
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Download link copied (${c.updateInfo.assetName.isNotEmpty ? c.updateInfo.assetName : "Release Page"}). Open in browser to download & install!',
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.download_rounded, size: 17),
                          label: Text(
                            c.updateInfo.assetName.isNotEmpty
                                ? 'Copy ${c.updateInfo.assetName} Link'
                                : 'Copy Download Link',
                          ),
                        ),
                    ],
                  ),
                  if (c.updateInfo.state != 'idle') ...[
                    const SizedBox(height: 10),
                    AlertBanner(
                      level: c.updateInfo.state == 'error'
                          ? 'danger'
                          : c.updateInfo.state == 'available'
                              ? 'success'
                              : 'info',
                      title: c.updateInfo.state.toUpperCase(),
                      message: c.updateInfo.state == 'checking'
                          ? 'Checking GitHub Releases for updates...'
                          : c.updateInfo.message,
                    ),
                    if (c.updateInfo.releaseNotes.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Release Notes:\n${c.updateInfo.releaseNotes}',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textMuted, height: 1.4),
                      ),
                    ],
                    if (c.updateInfo.installHint.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'How to Install: ${c.updateInfo.installHint}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
