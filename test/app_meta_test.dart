import 'package:flutter_test/flutter_test.dart';
import 'package:homeocare_pro/config/app_constants.dart';
import 'package:homeocare_pro/config/app_meta.dart';
import 'package:homeocare_pro/services/update_service.dart';

void main() {
  test('AppMeta matches Flutter release v1.0.28, package ID & GitHub repo', () {
    expect(AppMeta.appName, 'HomeoCare Pro');
    expect(AppMeta.packageId, 'com.shibaji.homeocarepro');
    expect(AppMeta.githubOwner, 'imshibaji');
    expect(AppMeta.githubRepo, 'HomeoCarePro');
    expect(
      AppMeta.releasesApiUrl,
      'https://api.github.com/repos/imshibaji/HomeoCarePro/releases/latest',
    );
    expect(AppMeta.version, '1.0.28');
    expect(AppMeta.buildNumber, 28);
    expect(AppMeta.fullVersion, '1.0.28+28');
  });

  test('AppThemeMode parses auto, day, and night keys accurately', () {
    expect(AppThemeMode.fromKey('auto'), AppThemeMode.auto);
    expect(AppThemeMode.fromKey('day'), AppThemeMode.day);
    expect(AppThemeMode.fromKey('light'), AppThemeMode.day);
    expect(AppThemeMode.fromKey('night'), AppThemeMode.night);
    expect(AppThemeMode.fromKey('dark'), AppThemeMode.night);
    expect(AppThemeMode.fromKey(null), AppThemeMode.auto);
  });

  test('UpdateService compares semantic versions accurately', () {
    expect(UpdateService.compareVersions('1.0.2', '1.0.1'), greaterThan(0));
    expect(UpdateService.compareVersions('1.0.1', '1.0.1'), 0);
    expect(UpdateService.compareVersions('1.0.0', '1.0.1'), lessThan(0));
    expect(UpdateService.compareVersions('1.1.0', '1.0.9'), greaterThan(0));
  });
}
