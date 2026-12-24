import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_meta.dart';
import '../models/homeo_models.dart';

/// Cross-platform offline repository mirroring every query & rule from `electron/database.js`.
/// Works seamlessly across Android, iOS, Web, Windows, macOS, and Linux without native SQLite build friction.
class HomeoRepository {
  static const String _storageKey = 'homeocare_pro_db_v1';

  final List<Medicine> _medicines = [];
  final List<Symptom> _symptoms = [];
  final List<RemedySymptomMapping> _mappings = [];
  final List<DosageRule> _dosages = [];
  final List<RemedyRelationship> _relationships = [];
  final List<Composition> _compositions = [];
  final List<Patient> _patients = [];
  final List<Prescription> _prescriptions = [];
  final List<MedicinePurchase> _purchases = [];
  final List<DiseaseGuide> _diseases = [];
  AppSettings _settings = const AppSettings();

  bool _initialized = false;
  bool get isInitialized => _initialized;

  Future<void> init({String? seedJsonOverride}) async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);

    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        _loadFromBackupMap(decoded);
        if (_medicines.isNotEmpty) {
          // Backfill seeded diseases if upgrading from a pre-v1.0.20 database
          if (_diseases.length < 50 || _diseases.every((d) => d.tests.isEmpty)) {
            final seedRaw = seedJsonOverride ??
                await rootBundle.loadString('assets/data/seed_data.json');
            final seedMap = jsonDecode(seedRaw) as Map<String, dynamic>;
            _seedDiseasesOnly(seedMap);
            await _persist();
          }
          _initialized = true;
          return;
        }
      } catch (_) {
        // Fall through to fresh seed if corrupted.
      }
    }

    final seedRaw = seedJsonOverride ??
        await rootBundle.loadString('assets/data/seed_data.json');
    seedFromSeedMap(jsonDecode(seedRaw) as Map<String, dynamic>);
    await _persist();
    _initialized = true;
  }

  /// Synchronous initializer for unit tests without SharedPreferences.
  void seedFromSeedMap(Map<String, dynamic> seed) {
    _clearAll();

    final medNameToId = <String, int>{};
    final rawMeds = (seed['medicines'] as List?) ?? [];
    for (var i = 0; i < rawMeds.length; i++) {
      final m = Map<String, dynamic>.from(rawMeds[i] as Map);
      final id = i + 1;
      m['id'] = id;
      final med = Medicine.fromJson(m);
      _medicines.add(med);
      medNameToId[med.name] = id;
    }

    final symKeyToId = <String, int>{};
    final rawSyms = (seed['symptoms'] as List?) ?? [];
    for (var i = 0; i < rawSyms.length; i++) {
      final s = Map<String, dynamic>.from(rawSyms[i] as Map);
      final id = i + 1;
      final key = (s['key'] ?? '').toString();
      s['id'] = id;
      _symptoms.add(Symptom.fromJson(s));
      if (key.isNotEmpty) symKeyToId[key] = id;
    }

    final rawMaps = (seed['mappings'] as List?) ?? [];
    var mapId = 1;
    for (final entry in rawMaps) {
      if (entry is List && entry.length >= 3) {
        final medId = medNameToId[entry[0].toString()];
        final symId = symKeyToId[entry[1].toString()];
        final grade = entry[2] is num ? (entry[2] as num).toInt() : 1;
        if (medId != null && symId != null) {
          _mappings.add(RemedySymptomMapping(
            id: mapId++,
            medicineId: medId,
            symptomId: symId,
            grade: grade,
          ));
        }
      }
    }

    final rawDosages = (seed['dosages'] as List?) ?? [];
    var dosId = 1;
    for (final entry in rawDosages) {
      final d = Map<String, dynamic>.from(entry as Map);
      final medId = medNameToId[(d['med'] ?? '').toString()];
      if (medId != null) {
        _dosages.add(DosageRule(
          id: dosId++,
          medicineId: medId,
          conditionType: (d['condition_type'] ?? 'Acute').toString(),
          potency: (d['potency'] ?? '30C').toString(),
          dosageText: (d['dosage_text'] ?? '').toString(),
          frequency: (d['frequency'] ?? '').toString(),
          effectivenessNotes: (d['effectiveness_notes'] ?? '').toString(),
        ));
      }
    }

    final rawRels = (seed['relationships'] as List?) ?? [];
    var relId = 1;
    for (final entry in rawRels) {
      final r = Map<String, dynamic>.from(entry as Map);
      final aId = medNameToId[(r['a'] ?? '').toString()];
      final bId = medNameToId[(r['b'] ?? '').toString()];
      if (aId != null && bId != null) {
        _relationships.add(RemedyRelationship(
          id: relId++,
          medicineAId: aId,
          medicineBId: bId,
          relationType: (r['type'] ?? 'complementary').toString(),
          note: (r['note'] ?? '').toString(),
        ));
      }
    }

    _seedDiseasesOnly(seed);

    final rawComps = (seed['compositions'] as List?) ?? [];
    var compId = 1;
    for (final entry in rawComps) {
      final c = Map<String, dynamic>.from(entry as Map);
      final rawIngs = (c['ingredients'] as List?) ?? [];
      final ings = rawIngs.map((e) {
        final ing = Map<String, dynamic>.from(e as Map);
        final name = (ing['medicineName'] ?? '').toString();
        return CompositionIngredient(
          medicineId: medNameToId[name] ?? 1,
          medicineName: name,
          potency: (ing['potency'] ?? '30C').toString(),
          ratio: (ing['ratio'] ?? '1 Part (10 ml)').toString(),
        );
      }).toList();
      _compositions.add(Composition(
        id: compId++,
        title: (c['title'] ?? '').toString(),
        targetCondition: (c['target_condition'] ?? '').toString(),
        ingredients: ings,
        instructions: (c['instructions'] ?? '').toString(),
        warnings: const [],
        createdAt: DateTime.now().toIso8601String(),
      ));
    }

    _initialized = true;
  }

  void _clearAll() {
    _medicines.clear();
    _symptoms.clear();
    _mappings.clear();
    _dosages.clear();
    _relationships.clear();
    _compositions.clear();
    _patients.clear();
    _prescriptions.clear();
    _purchases.clear();
    _diseases.clear();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(exportAllJson()));
  }

  int _nextId<T>(Iterable<T> items, int Function(T) getId) {
    var maxId = 0;
    for (final item in items) {
      final id = getId(item);
      if (id > maxId) maxId = id;
    }
    return maxId + 1;
  }

  // -------------------- MEDICINES --------------------

  List<Medicine> searchMedicines({String query = '', String routeFilter = 'ALL'}) {
    final q = query.trim().toLowerCase();
    final filtered = _medicines.where((m) {
      if (routeFilter != 'ALL' && !m.usageRoute.contains(routeFilter)) {
        return false;
      }
      if (q.isEmpty) return true;
      return m.name.toLowerCase().contains(q) ||
          m.bengaliName.toLowerCase().contains(q) ||
          m.latinName.toLowerCase().contains(q) ||
          m.keynotes.toLowerCase().contains(q) ||
          m.diseases.toLowerCase().contains(q) ||
          m.description.toLowerCase().contains(q);
    }).toList();

    filtered.sort((a, b) {
      if (q.isNotEmpty) {
        final aRank = a.name.toLowerCase().startsWith(q)
            ? 0
            : a.bengaliName.toLowerCase().startsWith(q)
                ? 1
                : 2;
        final bRank = b.name.toLowerCase().startsWith(q)
            ? 0
            : b.bengaliName.toLowerCase().startsWith(q)
                ? 1
                : 2;
        if (aRank != bRank) return aRank.compareTo(bRank);
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return filtered;
  }

  MedicineDetails? getMedicineDetails(int id) {
    final med = _medicines.where((m) => m.id == id).firstOrNull;
    if (med == null) return null;

    final dosages = _dosages.where((d) => d.medicineId == id).toList();

    final symViews = <SymptomWithGrade>[];
    for (final map in _mappings.where((m) => m.medicineId == id)) {
      final sym = _symptoms.where((s) => s.id == map.symptomId).firstOrNull;
      if (sym != null) {
        symViews.add(SymptomWithGrade(symptom: sym, grade: map.grade));
      }
    }
    symViews.sort((a, b) {
      final g = b.grade.compareTo(a.grade);
      return g != 0 ? g : a.symptom.chapter.compareTo(b.symptom.chapter);
    });

    final relViews = <RelatedMedicineView>[];
    for (final rel in _relationships.where((r) => r.medicineAId == id || r.medicineBId == id)) {
      final relatedId = rel.medicineAId == id ? rel.medicineBId : rel.medicineAId;
      final other = _medicines.where((m) => m.id == relatedId).firstOrNull;
      if (other != null) {
        relViews.add(RelatedMedicineView(
          relatedId: other.id,
          relatedName: other.name,
          relatedBengaliName: other.bengaliName,
          relationType: rel.relationType,
          note: rel.note,
        ));
      }
    }

    return MedicineDetails(
      medicine: med,
      dosages: dosages,
      symptoms: symViews,
      relationships: relViews,
    );
  }

  Future<int> addMedicine(Medicine med, DosageRule? initialDosage) async {
    final exists = _medicines.any((m) => m.name.toLowerCase() == med.name.trim().toLowerCase());
    if (exists) {
      throw Exception('A medicine with this name already exists.');
    }
    final id = _nextId(_medicines, (m) => m.id);
    _medicines.add(Medicine(
      id: id,
      name: med.name.trim(),
      bengaliName: med.bengaliName,
      latinName: med.latinName,
      source: med.source,
      sphereOfAction: med.sphereOfAction,
      keynotes: med.keynotes,
      diseases: med.diseases,
      aggravation: med.aggravation,
      amelioration: med.amelioration,
      description: med.description,
      usageRoute: med.usageRoute,
      usageMethod: med.usageMethod,
      actionSummary: med.actionSummary,
    ));

    if (initialDosage != null && initialDosage.potency.isNotEmpty && initialDosage.dosageText.isNotEmpty) {
      _dosages.add(DosageRule(
        id: _nextId(_dosages, (d) => d.id),
        medicineId: id,
        conditionType: initialDosage.conditionType,
        potency: initialDosage.potency,
        dosageText: initialDosage.dosageText,
        frequency: initialDosage.frequency,
        effectivenessNotes: initialDosage.effectivenessNotes,
      ));
    }

    await _persist();
    return id;
  }

  Future<void> updateMedicine(Medicine med, DosageRule? dosage) async {
    final idx = _medicines.indexWhere((m) => m.id == med.id);
    if (idx == -1) return;
    _medicines[idx] = med;

    if (dosage != null && dosage.potency.isNotEmpty && dosage.dosageText.isNotEmpty) {
      final dIdx = _dosages.indexWhere((d) => d.medicineId == med.id);
      if (dIdx != -1) {
        _dosages[dIdx] = DosageRule(
          id: _dosages[dIdx].id,
          medicineId: med.id,
          conditionType: dosage.conditionType,
          potency: dosage.potency,
          dosageText: dosage.dosageText,
          frequency: dosage.frequency,
          effectivenessNotes: dosage.effectivenessNotes,
        );
      } else {
        _dosages.add(DosageRule(
          id: _nextId(_dosages, (d) => d.id),
          medicineId: med.id,
          conditionType: dosage.conditionType,
          potency: dosage.potency,
          dosageText: dosage.dosageText,
          frequency: dosage.frequency,
          effectivenessNotes: dosage.effectivenessNotes,
        ));
      }
    }

    await _persist();
  }

  // -------------------- REPERTORY --------------------

  List<String> getSymptomChapters() {
    final set = <String>{'All'};
    for (final s in _symptoms) {
      if (s.chapter.trim().isNotEmpty) set.add(s.chapter.trim());
    }
    final rest = set.where((c) => c != 'All').toList()..sort();
    return ['All', ...rest];
  }

  List<Symptom> getAllSymptoms({String query = '', String chapter = 'All'}) {
    final q = query.trim().toLowerCase();
    final list = _symptoms.where((s) {
      if (chapter != 'All' && s.chapter != chapter) return false;
      if (q.isEmpty) return true;
      return s.chapter.toLowerCase().contains(q) ||
          s.symptomEn.toLowerCase().contains(q) ||
          s.symptomBn.toLowerCase().contains(q) ||
          s.keywords.toLowerCase().contains(q);
    }).toList();
    list.sort((a, b) {
      final c = a.chapter.compareTo(b.chapter);
      return c != 0 ? c : a.id.compareTo(b.id);
    });
    return list;
  }

  List<RepertoryResult> repertorizeSymptoms(List<int> symptomIds) {
    if (symptomIds.isEmpty) return [];
    final idSet = symptomIds.toSet();
    final grouped = <int, List<RemedySymptomMapping>>{};

    for (final m in _mappings) {
      if (idSet.contains(m.symptomId)) {
        grouped.putIfAbsent(m.medicineId, () => []).add(m);
      }
    }

    final results = <RepertoryResult>[];
    grouped.forEach((medId, maps) {
      final med = _medicines.where((m) => m.id == medId).firstOrNull;
      if (med == null) return;
      final score = maps.fold<int>(0, (sum, m) => sum + m.grade);
      final symText = maps.map((m) {
        final s = _symptoms.where((sym) => sym.id == m.symptomId).firstOrNull;
        return s == null ? '' : '${s.symptomBn} (Grade ${m.grade})';
      }).where((e) => e.isNotEmpty).join(' | ');

      results.add(RepertoryResult(
        medicine: med,
        matchedCount: maps.length,
        totalScore: score,
        matchedSymptoms: symText,
        dosages: _dosages.where((d) => d.medicineId == medId).toList(),
      ));
    });

    results.sort((a, b) {
      final mc = b.matchedCount.compareTo(a.matchedCount);
      if (mc != 0) return mc;
      final sc = b.totalScore.compareTo(a.totalScore);
      if (sc != 0) return sc;
      return a.medicine.name.compareTo(b.medicine.name);
    });
    return results;
  }

  List<RepertoryDiagnosisMatch> diagnoseFromSymptoms(
    List<int> symptomIds,
    List<RepertoryResult> remedyResults,
  ) {
    if (symptomIds.isEmpty) return [];
    final selectedSymptoms = _symptoms.where((s) => symptomIds.contains(s.id)).toList();
    if (selectedSymptoms.isEmpty) return [];

    const stopWords = {
      'and', 'for', 'the', 'with', 'from', 'after', 'that', 'this', 'very',
      'into', 'over', 'when', 'more', 'less', 'also', 'feel', 'feeling',
      'pain', 'high', 'mild', 'worse', 'better', 'days', 'day', 'like',
      'have', 'has', 'had', 'not', 'but', 'all', 'one', 'two', 'due',
    };

    // Build per-symptom token sets so we can count distinct matched symptoms
    final symTokenSets = <Symptom, Set<String>>{};
    for (final s in selectedSymptoms) {
      final raw = '${s.chapter} ${s.symptomEn} ${s.symptomBn} ${s.keywords}'.toLowerCase();
      final tokens = raw
          .split(RegExp(r'[\s,;|()/:._\-]+'))
          .where((t) => t.length >= 3 && !stopWords.contains(t))
          .toSet();
      symTokenSets[s] = tokens;
    }

    // Build top ranked remedy score map (keyed by normalized medicineName)
    final medRankBonus = <String, int>{};
    for (var i = 0; i < remedyResults.length && i < 12; i++) {
      final r = remedyResults[i];
      final key = r.medicine.name.trim().toLowerCase();
      if (key.isNotEmpty) {
        medRankBonus[key] = r.totalScore + (r.matchedCount * 2);
      }
    }

    final matches = <RepertoryDiagnosisMatch>[];
    for (final d in _diseases) {
      final haystack = '${d.name} ${d.bengaliName} ${d.category} ${d.symptoms} ${d.causes} ${d.details}'.toLowerCase();
      final catLow = d.category.toLowerCase();
      var score = 0;
      var matchedSymCount = 0;
      final matchedSymLabels = <String>[];
      final sharedMedNames = <String>[];

      symTokenSets.forEach((sym, tokens) {
        var hits = 0;
        for (final tok in tokens) {
          if (haystack.contains(tok)) hits++;
        }
        final chapterHit = sym.chapter.trim().isNotEmpty && catLow.contains(sym.chapter.trim().toLowerCase());
        if (hits >= 1 || chapterHit) {
          matchedSymCount++;
          score += hits * 3 + (chapterHit ? 4 : 0);
          final label = sym.chapter.isNotEmpty ? '${sym.chapter}: ${sym.symptomEn.split(' ').take(4).join(' ')}' : sym.symptomEn;
          if (!matchedSymLabels.contains(label)) matchedSymLabels.add(label);
        }
      });

      for (final dr in d.remedies) {
        final bonus = medRankBonus[dr.medicineName.trim().toLowerCase()] ?? 0;
        if (bonus > 0) {
          score += bonus;
          if (!sharedMedNames.contains(dr.medicineName)) {
            sharedMedNames.add(dr.medicineName);
          }
        }
      }

      if (score >= 4) {
        final reasons = <String>[];
        if (matchedSymLabels.isNotEmpty) {
          reasons.add('Symptom link: ${matchedSymLabels.take(2).join(', ')}');
        }
        if (sharedMedNames.isNotEmpty) {
          reasons.add('Shared remedies: ${sharedMedNames.take(3).join(', ')}');
        }
        matches.add(RepertoryDiagnosisMatch(
          disease: d,
          matchedSymptomCount: matchedSymCount,
          matchScore: score,
          matchedReasons: reasons,
        ));
      }
    }

    matches.sort((a, b) {
      final sc = b.matchScore.compareTo(a.matchScore);
      if (sc != 0) return sc;
      final mc = b.matchedSymptomCount.compareTo(a.matchedSymptomCount);
      if (mc != 0) return mc;
      return a.disease.name.compareTo(b.disease.name);
    });
    return matches.take(15).toList();
  }

  List<RepertoryTestRecommendation> recommendTestsFromDiagnoses(
    List<RepertoryDiagnosisMatch> diagnoses,
  ) {
    if (diagnoses.isEmpty) return [];
    final top = diagnoses.take(8).toList();
    final agg = <String, _TestAgg>{};

    int urgencyWeight(String u) {
      switch (u.trim().toLowerCase()) {
        case 'essential':
          return 3;
        case 'recommended':
          return 2;
        default:
          return 1;
      }
    }

    for (final match in top) {
      final dName = match.disease.name;
      for (final t in match.disease.tests) {
        final key = t.testName.trim().toLowerCase();
        if (key.isEmpty) continue;
        final existing = agg[key];
        final w = urgencyWeight(t.urgency);
        if (existing == null) {
          agg[key] = _TestAgg(
            test: t,
            diseases: [dName],
            score: w * 4 + (match.matchScore ~/ 2),
          );
        } else {
          if (!existing.diseases.contains(dName)) {
            existing.diseases.add(dName);
          }
          existing.score += w * 3;
          // Upgrade urgency if a higher urgency version is seen
          if (urgencyWeight(t.urgency) > urgencyWeight(existing.test.urgency)) {
            existing.test = t;
          }
        }
      }
    }

    final recs = agg.values
        .map((e) => RepertoryTestRecommendation(
              test: e.test,
              relatedDiseases: e.diseases,
              relevanceScore: e.score,
            ))
        .toList();

    recs.sort((a, b) {
      final ua = urgencyWeight(a.test.urgency);
      final ub = urgencyWeight(b.test.urgency);
      if (ub != ua) return ub.compareTo(ua);
      final rc = b.relatedDiseases.length.compareTo(a.relatedDiseases.length);
      if (rc != 0) return rc;
      final sc = b.relevanceScore.compareTo(a.relevanceScore);
      if (sc != 0) return sc;
      return a.test.testName.compareTo(b.test.testName);
    });
    return recs;
  }

  // -------------------- QUICK REMEDY SUGGESTIONS (Prescription Tab) --------------------

  List<Medicine> getQuickSuggestedRemedies(String complaintsText) {
    final raw = complaintsText.trim().toLowerCase();
    if (raw.length < 2) return [];
    const stopWords = {'and', 'for', 'the', 'with', 'from', 'days', 'day', 'pain', 'worse', 'better'};
    final tokens = raw
        .split(RegExp(r'[\s,;/+]+'))
        .map((t) => t.trim())
        .where((t) => t.length >= 2 && !stopWords.contains(t))
        .toList();
    if (tokens.isEmpty) return [];

    final scored = <({Medicine med, int score})>[];
    for (final m in _medicines) {
      final hayDiseases = m.diseases.toLowerCase();
      final hayKeynotes = m.keynotes.toLowerCase();
      final hayAction = m.actionSummary.toLowerCase();
      final hayDesc = m.description.toLowerCase();
      final hayName = '${m.name} ${m.bengaliName}'.toLowerCase();
      var score = 0;
      for (final tok in tokens) {
        if (hayName.contains(tok)) score += 4;
        if (hayDiseases.contains(tok)) score += 3;
        if (hayKeynotes.contains(tok)) score += 2;
        if (hayAction.contains(tok) || hayDesc.contains(tok)) score += 1;
      }
      if (score > 0) scored.add((med: m, score: score));
    }
    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.take(6).map((x) => x.med).toList();
  }

  // -------------------- COMPOSITIONS & INTERACTION CHECK --------------------

  List<CompositionWarning> checkComposition(List<({int medicineId, String potency})> items) {
    final warnings = <CompositionWarning>[];
    final hasMotherTincture = items.any((i) => i.potency == 'Q (Mother Tincture)');
    final hasHighPotency = items.any((i) => ['200C', '1M', '10M'].contains(i.potency));

    if (hasMotherTincture && hasHighPotency) {
      warnings.add(const CompositionWarning(
        level: 'warning',
        title: 'Potency Compatibility Warning (পোটেন্সি সামঞ্জস্য সতর্কতা)',
        message:
            'Mother Tincture (Q) and high potencies (200C/1M/10M) should not be mixed in the same bottle; use them separately.',
      ));
    }

    for (var i = 0; i < items.length; i++) {
      for (var j = i + 1; j < items.length; j++) {
        final a = items[i].medicineId;
        final b = items[j].medicineId;
        if (a == b || a <= 0 || b <= 0) continue;

        final rels = _relationships.where((r) =>
            (r.medicineAId == a && r.medicineBId == b) ||
            (r.medicineAId == b && r.medicineBId == a));

        for (final rel in rels) {
          final nameA = _medicines.where((m) => m.id == rel.medicineAId).firstOrNull?.name ?? '';
          final nameB = _medicines.where((m) => m.id == rel.medicineBId).firstOrNull?.name ?? '';
          if (rel.relationType == 'inimical') {
            warnings.add(CompositionWarning(
              level: 'danger',
              title: 'Inimical (পরস্পরবিরোধী): $nameA + $nameB',
              message: rel.note.isNotEmpty
                  ? rel.note
                  : 'These two remedies are inimical and should not be combined.',
            ));
          } else if (rel.relationType == 'antidote') {
            warnings.add(CompositionWarning(
              level: 'warning',
              title: 'Antidote (অ্যান্টিডোট): $nameA ↔ $nameB',
              message: rel.note.isNotEmpty
                  ? rel.note
                  : 'One remedy may antidote the action of the other.',
            ));
          } else if (rel.relationType == 'complementary' || rel.relationType == 'follows_well') {
            warnings.add(CompositionWarning(
              level: 'info',
              title: 'Complementary Pair (${rel.relationType}): $nameA + $nameB',
              message: rel.note.isNotEmpty
                  ? rel.note
                  : 'These remedies complement each other well.',
            ));
          }
        }
      }
    }
    return warnings;
  }

  List<Composition> getCompositions() {
    final copy = List<Composition>.from(_compositions);
    copy.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return copy;
  }

  Future<int> saveComposition({
    required String title,
    required String targetCondition,
    required List<CompositionIngredient> ingredients,
    required String instructions,
    required List<CompositionWarning> warnings,
  }) async {
    final id = _nextId(_compositions, (c) => c.id);
    _compositions.add(Composition(
      id: id,
      title: title,
      targetCondition: targetCondition,
      ingredients: ingredients,
      instructions: instructions,
      warnings: warnings,
      createdAt: DateTime.now().toIso8601String(),
    ));
    await _persist();
    return id;
  }

  Future<void> updateComposition(Composition comp) async {
    final idx = _compositions.indexWhere((c) => c.id == comp.id);
    if (idx != -1) {
      _compositions[idx] = comp;
      await _persist();
    }
  }

  Future<void> deleteComposition(int id) async {
    _compositions.removeWhere((c) => c.id == id);
    await _persist();
  }

  // -------------------- PATIENTS & PRESCRIPTIONS --------------------

  List<Patient> getPatients({String query = ''}) {
    final q = query.trim().toLowerCase();
    final list = _patients.where((p) {
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) ||
          p.phone.toLowerCase().contains(q) ||
          p.medicalHistory.toLowerCase().contains(q);
    }).toList();
    if (q.isEmpty) {
      list.sort((a, b) => b.id.compareTo(a.id));
    } else {
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }
    return list;
  }

  Future<int> addPatient({
    required String name,
    String age = '',
    String gender = 'Male',
    String phone = '',
    String address = '',
    String medicalHistory = '',
  }) async {
    final id = _nextId(_patients, (p) => p.id);
    _patients.add(Patient(
      id: id,
      name: name.trim(),
      age: age,
      gender: gender,
      phone: phone,
      address: address,
      medicalHistory: medicalHistory,
      createdAt: DateTime.now().toIso8601String(),
    ));
    await _persist();
    return id;
  }

  PatientHistory? getPatientHistory(int patientId) {
    final patient = _patients.where((p) => p.id == patientId).firstOrNull;
    if (patient == null) return null;
    final rxs = _prescriptions.where((rx) => rx.patientId == patientId).toList()
      ..sort((a, b) {
        final v = a.visitNumber.compareTo(b.visitNumber);
        return v != 0 ? v : a.id.compareTo(b.id);
      });
    return PatientHistory(patient: patient, prescriptions: rxs);
  }

  Future<Prescription> createPrescription({
    required int patientId,
    required String visitDate,
    required String chiefComplaints,
    required List<PrescribedMedicine> medicines,
    String doctorNotes = '',
    String nextPlan = '',
    double visitingFee = 0,
    double discount = 0,
    String paymentStatus = 'Paid',
  }) async {
    final existing = _prescriptions.where((rx) => rx.patientId == patientId);
    var maxVisit = 0;
    for (final rx in existing) {
      if (rx.visitNumber > maxVisit) maxVisit = rx.visitNumber;
    }
    final visitNumber = maxVisit + 1;
    final medTotal = medicines.fold<double>(0, (sum, m) => sum + m.price);
    final grandTotal = (visitingFee + medTotal - discount).clamp(0.0, double.infinity);
    final invoiceNo = 'INV-${visitDate.replaceAll('-', '')}-$patientId-$visitNumber';

    final rx = Prescription(
      id: _nextId(_prescriptions, (r) => r.id),
      patientId: patientId,
      visitNumber: visitNumber,
      visitDate: visitDate,
      chiefComplaints: chiefComplaints,
      medicines: medicines,
      doctorNotes: doctorNotes,
      outcomeStatus: 'Ongoing',
      nextPlan: nextPlan,
      visitingFee: visitingFee,
      medicineTotal: medTotal,
      discount: discount,
      grandTotal: grandTotal,
      paymentStatus: paymentStatus,
      invoiceNo: invoiceNo,
      createdAt: DateTime.now().toIso8601String(),
    );
    _prescriptions.add(rx);
    await _persist();
    return rx;
  }

  Future<void> updatePrescriptionOutcome({
    required int id,
    required String outcomeStatus,
    required String outcomeNotes,
    required String nextPlan,
  }) async {
    final idx = _prescriptions.indexWhere((rx) => rx.id == id);
    if (idx == -1) return;
    final old = _prescriptions[idx];
    _prescriptions[idx] = Prescription(
      id: old.id,
      patientId: old.patientId,
      visitNumber: old.visitNumber,
      visitDate: old.visitDate,
      chiefComplaints: old.chiefComplaints,
      medicines: old.medicines,
      doctorNotes: old.doctorNotes,
      outcomeStatus: outcomeStatus,
      outcomeNotes: outcomeNotes,
      nextPlan: nextPlan,
      visitingFee: old.visitingFee,
      medicineTotal: old.medicineTotal,
      discount: old.discount,
      grandTotal: old.grandTotal,
      paymentStatus: old.paymentStatus,
      invoiceNo: old.invoiceNo,
      createdAt: old.createdAt,
    );
    await _persist();
  }

  Future<void> deletePrescription(int id) async {
    _prescriptions.removeWhere((rx) => rx.id == id);
    await _persist();
  }

  // -------------------- PURCHASES & STOCK --------------------

  List<MedicinePurchase> getPurchases({String query = ''}) {
    final q = query.trim().toLowerCase();
    final list = _purchases.where((p) {
      if (q.isEmpty) return true;
      return p.medicineName.toLowerCase().contains(q) ||
          p.supplierName.toLowerCase().contains(q) ||
          p.potency.toLowerCase().contains(q) ||
          p.unitType.toLowerCase().contains(q);
    }).toList();
    list.sort((a, b) {
      final d = b.purchaseDate.compareTo(a.purchaseDate);
      return d != 0 ? d : b.id.compareTo(a.id);
    });
    return list;
  }

  Future<int> addPurchase(MedicinePurchase purchase) async {
    final id = _nextId(_purchases, (p) => p.id);
    _purchases.add(MedicinePurchase(
      id: id,
      medicineId: purchase.medicineId,
      medicineName: purchase.medicineName,
      potency: purchase.potency,
      purchaseDate: purchase.purchaseDate,
      supplierName: purchase.supplierName,
      unitType: purchase.unitType,
      quantity: purchase.quantity,
      purchasePrice: purchase.purchasePrice,
      sellingPrice: purchase.sellingPrice,
      status: 'In Stock',
      notes: purchase.notes,
      createdAt: DateTime.now().toIso8601String(),
    ));
    await _persist();
    return id;
  }

  Future<void> markPurchaseFinished(int id, String finishedDate) async {
    final idx = _purchases.indexWhere((p) => p.id == id);
    if (idx == -1) return;
    final old = _purchases[idx];
    _purchases[idx] = MedicinePurchase(
      id: old.id,
      medicineId: old.medicineId,
      medicineName: old.medicineName,
      potency: old.potency,
      purchaseDate: old.purchaseDate,
      supplierName: old.supplierName,
      unitType: old.unitType,
      quantity: old.quantity,
      purchasePrice: old.purchasePrice,
      sellingPrice: old.sellingPrice,
      status: 'Finished',
      finishedDate: finishedDate,
      notes: old.notes,
      createdAt: old.createdAt,
    );
    await _persist();
  }

  Future<void> deletePurchase(int id) async {
    _purchases.removeWhere((p) => p.id == id);
    await _persist();
  }

  // -------------------- SETTINGS --------------------

  AppSettings getSettings() => _settings;

  Future<AppSettings> saveSettings(AppSettings next) async {
    _settings = next;
    await _persist();
    return _settings;
  }

  // -------------------- BACKUP & RESTORE (Compatible with Electron v1 JSON) --------------------

  Map<String, dynamic> exportAllJson() {
    return {
      'app': AppMeta.appName,
      'app_version': AppMeta.version,
      'export_version': 1,
      'exported_at': DateTime.now().toIso8601String(),
      'tables': {
        'medicines': _medicines.map((e) => e.toJson()).toList(),
        'symptoms': _symptoms.map((e) => e.toJson()).toList(),
        'remedy_symptom_map': _mappings.map((e) => e.toJson()).toList(),
        'potency_dosage_rules': _dosages.map((e) => e.toJson()).toList(),
        'remedy_relationships': _relationships.map((e) => e.toJson()).toList(),
        'compositions': _compositions.map((e) => e.toJson()).toList(),
        'patients': _patients.map((e) => e.toJson()).toList(),
        'prescriptions': _prescriptions.map((e) => e.toJson()).toList(),
        'medicine_purchases': _purchases.map((e) => e.toJson()).toList(),
        'diseases': _diseases.map((e) => e.toJson()).toList(),
        'app_settings': _settings
            .toMap()
            .entries
            .map((e) => {'key': e.key, 'value': e.value})
            .toList(),
      },
    };
  }

  void _loadFromBackupMap(Map<String, dynamic> data) {
    final tables = data['tables'] as Map<String, dynamic>?;
    if (tables == null || tables['medicines'] is! List) {
      throw Exception('Invalid HomeoCare Pro JSON backup file.');
    }
    _clearAll();

    for (final e in (tables['medicines'] as List)) {
      _medicines.add(Medicine.fromJson(Map<String, dynamic>.from(e as Map)));
    }
    for (final e in ((tables['symptoms'] as List?) ?? [])) {
      _symptoms.add(Symptom.fromJson(Map<String, dynamic>.from(e as Map)));
    }
    for (final e in ((tables['remedy_symptom_map'] as List?) ?? [])) {
      _mappings.add(RemedySymptomMapping.fromJson(Map<String, dynamic>.from(e as Map)));
    }
    for (final e in ((tables['potency_dosage_rules'] as List?) ?? [])) {
      _dosages.add(DosageRule.fromJson(Map<String, dynamic>.from(e as Map)));
    }
    for (final e in ((tables['remedy_relationships'] as List?) ?? [])) {
      _relationships.add(RemedyRelationship.fromJson(Map<String, dynamic>.from(e as Map)));
    }
    for (final e in ((tables['compositions'] as List?) ?? [])) {
      _compositions.add(Composition.fromJson(Map<String, dynamic>.from(e as Map)));
    }
    for (final e in ((tables['patients'] as List?) ?? [])) {
      _patients.add(Patient.fromJson(Map<String, dynamic>.from(e as Map)));
    }
    for (final e in ((tables['prescriptions'] as List?) ?? [])) {
      _prescriptions.add(Prescription.fromJson(Map<String, dynamic>.from(e as Map)));
    }
    for (final e in ((tables['medicine_purchases'] as List?) ?? [])) {
      _purchases.add(MedicinePurchase.fromJson(Map<String, dynamic>.from(e as Map)));
    }
    for (final e in ((tables['diseases'] as List?) ?? [])) {
      _diseases.add(DiseaseGuide.fromJson(Map<String, dynamic>.from(e as Map)));
    }

    final settingsMap = <String, String>{};
    for (final e in ((tables['app_settings'] as List?) ?? [])) {
      final row = Map<String, dynamic>.from(e as Map);
      final k = row['key']?.toString();
      if (k != null) settingsMap[k] = (row['value'] ?? '').toString();
    }
    _settings = AppSettings.fromMap(settingsMap);
  }

  Future<int> importAllJson(Map<String, dynamic> data) async {
    _loadFromBackupMap(data);
    await _persist();
    return _medicines.length;
  }

  // -------------------- SUMMARY COUNTS (for Web KPIs / Mobile Header) --------------------
  int get totalDiseases => _diseases.length;
  int get totalMedicines => _medicines.length;
  int get totalSymptoms => _symptoms.length;
  int get totalPatients => _patients.length;
  int get activeStockCount => _purchases.where((p) => !p.isFinished).length;


  // -------------------- DISEASES & REMEDIES GUIDE --------------------

  void _seedDiseasesOnly(Map<String, dynamic> seed) {
    _diseases.clear();
    final raw = (seed['diseases'] as List?) ?? [];
    for (var i = 0; i < raw.length; i++) {
      final d = Map<String, dynamic>.from(raw[i] as Map);
      d['id'] = (d['id'] as num?)?.toInt() ?? (i + 1);
      _diseases.add(DiseaseGuide.fromJson(d));
    }
  }

  List<DiseaseGuide> getDiseases({String query = '', String category = 'All'}) {
    final q = query.trim().toLowerCase();
    final filtered = _diseases.where((d) {
      final catOk = category == 'All' || category.isEmpty || d.category == category;
      if (!catOk) return false;
      if (q.isEmpty) return true;
      final inRemedy = d.remedies.any(
        (r) => r.medicineName.toLowerCase().contains(q) || r.whenToUse.toLowerCase().contains(q),
      );
      final inTest = d.tests.any(
        (t) => t.testName.toLowerCase().contains(q) || t.bengaliName.toLowerCase().contains(q) || t.purpose.toLowerCase().contains(q),
      );
      return d.name.toLowerCase().contains(q) ||
          d.bengaliName.toLowerCase().contains(q) ||
          d.symptoms.toLowerCase().contains(q) ||
          d.causes.toLowerCase().contains(q) ||
          d.category.toLowerCase().contains(q) ||
          inRemedy || inTest;
    }).toList();
    filtered.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return filtered;
  }

  List<String> getDiseaseCategories() {
    final set = <String>{'All'};
    for (final d in _diseases) {
      if (d.category.isNotEmpty) set.add(d.category);
    }
    return set.toList();
  }

  Future<DiseaseGuide> addDisease({
    required String name,
    required String bengaliName,
    required String category,
    required String symptoms,
    required String causes,
    required String details,
    required List<DiseaseRemedy> remedies,
    List<DiseaseTest> tests = const [],
  }) async {
    final id = _nextId(_diseases, (e) => e.id);
    final created = DiseaseGuide(
      id: id,
      name: name,
      bengaliName: bengaliName,
      category: category,
      symptoms: symptoms,
      causes: causes,
      details: details,
      remedies: remedies,
      tests: tests,
    );
    _diseases.add(created);
    await _persist();
    return created;
  }

  Future<DiseaseGuide> updateDisease(DiseaseGuide updated) async {
    final idx = _diseases.indexWhere((e) => e.id == updated.id);
    if (idx >= 0) {
      _diseases[idx] = updated;
    } else {
      _diseases.add(updated);
    }
    await _persist();
    return updated;
  }

  Future<void> deleteDisease(int id) async {
    _diseases.removeWhere((e) => e.id == id);
    await _persist();
  }

  Medicine? findMedicineByName(String name) {
    final target = name.trim().toLowerCase();
    for (final m in _medicines) {
      if (m.name.toLowerCase() == target) return m;
    }
    return null;
  }
}


class _TestAgg {
  DiseaseTest test;
  final List<String> diseases;
  int score;

  _TestAgg({
    required this.test,
    required this.diseases,
    required this.score,
  });
}
