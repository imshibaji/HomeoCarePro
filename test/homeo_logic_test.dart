import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeocare_pro/data/homeo_repository.dart';

void main() {
  late HomeoRepository repo;

  setUp(() {
    repo = HomeoRepository();
    final seedText = File('assets/data/seed_data.json').readAsStringSync();
    repo.seedFromSeedMap(jsonDecode(seedText) as Map<String, dynamic>);
  });

  test('Seeds all 50 medicines, 42 symptoms, and 5 compositions', () {
    expect(repo.totalMedicines, 50);
    expect(repo.totalSymptoms, 42);
    expect(repo.getCompositions().length, 5);
  });

  test('Searches medicines in English and Bengali', () {
    final en = repo.searchMedicines(query: 'Aconite');
    expect(en, isNotEmpty);
    expect(en.first.name, contains('Aconitum'));

    final bn = repo.searchMedicines(query: 'অ্যাকোনাইট');
    expect(bn, isNotEmpty);
  });

  test('Repertorizer ranks remedies by match count and score', () {
    final syms = repo.getAllSymptoms(query: 'fever');
    expect(syms, isNotEmpty);
    final results = repo.repertorizeSymptoms([syms.first.id]);
    expect(results, isNotEmpty);
    expect(results.first.matchedCount, 1);
    expect(results.first.totalScore, greaterThan(0));
  });

  test('Composition checker detects Mother Tincture + high potency warning', () {
    final warnings = repo.checkComposition([
      (medicineId: 1, potency: 'Q (Mother Tincture)'),
      (medicineId: 2, potency: '200C'),
    ]);
    expect(warnings.any((w) => w.level == 'warning'), isTrue);
  });

  test('Quick remedy suggestions match chief complaints', () {
    final suggestions = repo.getQuickSuggestedRemedies('sudden fever restlessness');
    expect(suggestions, isNotEmpty);
  });

  test('Backup JSON export preserves Electron export_version 1 schema', () {
    final backup = repo.exportAllJson();
    expect(backup['export_version'], 1);
    expect(backup['app'], 'HomeoCare Pro');
    expect((backup['tables'] as Map)['medicines'], isList);
    expect(((backup['tables'] as Map)['medicines'] as List).length, 50);
  });
}
