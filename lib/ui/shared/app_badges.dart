import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../models/homeo_models.dart';

class AppBadge extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  final double fontSize;

  const AppBadge({
    super.key,
    required this.text,
    required this.bg,
    required this.fg,
    this.fontSize = 11,
  });

  factory AppBadge.teal(String text, {double fontSize = 11}) => AppBadge(
        text: text,
        bg: const Color(0xFFE0F2FE),
        fg: const Color(0xFF0369A1),
        fontSize: fontSize,
      );

  factory AppBadge.green(String text, {double fontSize = 11}) => AppBadge(
        text: text,
        bg: const Color(0xFFDCFCE7),
        fg: const Color(0xFF15803D),
        fontSize: fontSize,
      );

  factory AppBadge.amber(String text, {double fontSize = 11}) => AppBadge(
        text: text,
        bg: const Color(0xFFFEF3C7),
        fg: const Color(0xFFB45309),
        fontSize: fontSize,
      );

  factory AppBadge.red(String text, {double fontSize = 11}) => AppBadge(
        text: text,
        bg: const Color(0xFFFEE2E2),
        fg: const Color(0xFFB91C1C),
        fontSize: fontSize,
      );

  factory AppBadge.route(String usageRoute, {double fontSize = 10}) {
    if (usageRoute.contains('External') && !usageRoute.contains('Both')) {
      return AppBadge.amber('External', fontSize: fontSize);
    }
    if (usageRoute.contains('Both')) {
      return AppBadge.teal('Oral + External', fontSize: fontSize);
    }
    return AppBadge.green('Oral', fontSize: fontSize);
  }

  factory AppBadge.outcome(String outcomeStatus, {double fontSize = 11}) {
    final s = outcomeStatus;
    if (s.contains('Cured') || s.contains('Improved') || s.contains('সুস্থ') || s.contains('উন্নতি')) {
      return AppBadge.green(s, fontSize: fontSize);
    }
    if (s.contains('Aggravated') || s.contains('বেড়েছে')) {
      return AppBadge.red(s, fontSize: fontSize);
    }
    return AppBadge.amber(s, fontSize: fontSize);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolvedBg = isDark ? fg.withOpacity(0.18) : bg;
    final resolvedFg = isDark
        ? Color.lerp(fg, Colors.white, 0.48) ?? fg
        : fg;
    final resolvedBorder = isDark ? fg.withOpacity(0.35) : Colors.transparent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: resolvedBg,
        borderRadius: BorderRadius.circular(6),
        border: isDark ? Border.all(color: resolvedBorder, width: 0.8) : null,
      ),
      child: Text(
        text,
        style: TextStyle(
          color: resolvedFg,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class AlertBanner extends StatelessWidget {
  final String level; // 'danger' | 'warning' | 'info'
  final String title;
  final String message;

  const AlertBanner({
    super.key,
    required this.level,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (bg, border, fg) = isDark
        ? switch (level) {
            'danger' => (const Color(0xFF2B1519), const Color(0xFFEF4444), const Color(0xFFFCA5A5)),
            'warning' => (const Color(0xFF2B2110), const Color(0xFFF59E0B), const Color(0xFFFCD34D)),
            _ => (const Color(0xFF11291F), const Color(0xFF22C55E), const Color(0xFF86EFAC)),
          }
        : switch (level) {
            'danger' => (const Color(0xFFFEF2F2), const Color(0xFFDC2626), const Color(0xFF991B1B)),
            'warning' => (const Color(0xFFFFFBEB), const Color(0xFFD97706), const Color(0xFF92400E)),
            _ => (const Color(0xFFF0FDF4), const Color(0xFF16A34A), const Color(0xFF166534)),
          };

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: border, width: 4)),
      ),
      child: RichText(
        text: TextSpan(
          style: TextStyle(color: fg, fontSize: 13, height: 1.4),
          children: [
            if (title.isNotEmpty)
              TextSpan(text: '$title: ', style: const TextStyle(fontWeight: FontWeight.w700)),
            TextSpan(text: message),
          ],
        ),
      ),
    );
  }
}

class BrandLogoAvatar extends StatelessWidget {
  final String logoBase64;
  final double size;
  final double borderRadius;

  const BrandLogoAvatar({
    super.key,
    required this.logoBase64,
    this.size = 38,
    this.borderRadius = 10,
  });

  Uint8List? _decode() {
    if (logoBase64.isEmpty) return null;
    try {
      final clean = logoBase64.contains(',') ? logoBase64.split(',').last : logoBase64;
      return base64Decode(clean);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _decode();
    if (bytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.memory(bytes, width: size, height: size, fit: BoxFit.cover),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Icon(Icons.local_hospital_rounded, color: Colors.white, size: size * 0.56),
    );
  }
}

class WarningListView extends StatelessWidget {
  final List<CompositionWarning> warnings;
  const WarningListView({super.key, required this.warnings});

  @override
  Widget build(BuildContext context) {
    if (warnings.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: warnings
          .map((w) => AlertBanner(
                level: w.level,
                title: w.level == 'danger' ? '⚠ ${w.title}' : w.title,
                message: w.message,
              ))
          .toList(),
    );
  }
}

/// Global delete confirmation dialog used across the entire app.
/// Returns `true` only when the user explicitly confirms deletion.
Future<bool> showDeleteConfirmation(
  BuildContext context, {
  String title = 'Confirm Delete',
  required String itemName,
}) async {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => AlertDialog(
      backgroundColor: isDark ? const Color(0xFF131D27) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      title: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: isDark ? const Color(0xFFFCA5A5) : const Color(0xFFDC2626),
            size: 24,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: isDark ? const Color(0xFFE2E8F0) : const Color(0xFF1E293B),
              ),
            ),
          ),
        ],
      ),
      content: Text(
        'Are you sure you want to delete "$itemName"? This action cannot be undone.',
        style: TextStyle(
          fontSize: 13.5,
          height: 1.45,
          color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFDC2626),
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          ),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return result == true;
}
