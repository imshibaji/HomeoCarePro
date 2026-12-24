/// Shared domain constants preserved from the original JavaScript app.
class AppConstants {
  AppConstants._();

  static const List<String> potencyOptions = [
    'Q (Mother Tincture)',
    '6X',
    '6C',
    '30C',
    '200C',
    '1M',
    '10M',
    'LM 0/1',
  ];

  static const List<String> routeOptions = [
    'Oral',
    'External',
    'Both',
  ];

  static const List<String> unitTypeOptions = [
    '30 ml Sealed Bottle',
    '100 ml Bottle',
    '450 ml Bottle',
    '450 gm Globules / Tablets',
    '10-Piece Box',
  ];

  static const List<String> genderOptions = [
    'Male',
    'Female',
    'Other',
  ];

  static const List<String> outcomeStatusOptions = [
    'Ongoing',
    'Cured',
    'Improved',
    'Slightly Better',
    'No Change',
    'Aggravated',
  ];

  static const List<String> diseaseCategoryOptions = [
    'All',
    'Fever & Infection',
    'Respiratory',
    'Digestive',
    'Pain & Injury',
    'Skin',
    'Urinary & Kidney',
    'Mind & Sleep',
    'Women & Child',
    'Chronic & Lifestyle',
  ];

  static const List<String> paymentStatusOptions = [
    'Paid',
    'Due',
  ];

  static const String defaultDisclaimer =
      'This software is intended as a clinical reference tool for registered homeopathic practitioners and students. Final dosage must be determined by a qualified physician.';
}

/// Navigation sections across Desktop, Mobile, and Web shells.
enum HomeoTab {
  diseases('Diseases & Remedies', 'Diseases'),
  search('Materia Medica Search', 'Search'),
  repertory('Symptom Repertorizer', 'Repertory'),
  composition('Composition Builder', 'Compose'),
  prescription('Doctor Rx & History', 'Rx & Billing'),
  purchases('Purchase & Stock', 'Stock'),
  addEdit('Add / Edit Medicine', 'Add Med'),
  settings('Settings', 'Settings');

  final String title;
  final String shortLabel;
  const HomeoTab(this.title, this.shortLabel);
}

/// Controls which distinct UI shell is rendered.
enum UiPlatformMode {
  auto('Auto (Detect Platform)'),
  mobile('Mobile-First UI'),
  desktop('Desktop Studio UI'),
  web('Web Portal UI');

  final String label;
  const UiPlatformMode(this.label);
}

/// Controls Day (Light), Night (Dark), or Auto (System) appearance across all platforms.
enum AppThemeMode {
  auto('auto', 'Auto (System)'),
  day('day', 'Day Mode'),
  night('night', 'Night Mode');

  final String key;
  final String label;
  const AppThemeMode(this.key, this.label);

  static AppThemeMode fromKey(String? key) {
    switch (key?.toLowerCase()) {
      case 'day':
      case 'light':
        return AppThemeMode.day;
      case 'night':
      case 'dark':
        return AppThemeMode.night;
      default:
        return AppThemeMode.auto;
    }
  }
}
