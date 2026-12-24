import 'package:flutter/foundation.dart';
import '../config/app_constants.dart';
import '../config/app_meta.dart';
import '../data/homeo_repository.dart';
import '../models/homeo_models.dart';
import '../services/update_service.dart';

/// Central reactive controller shared by Desktop, Mobile, and Web UI shells.
/// Keeps business logic decoupled so each platform renders its own distinct UI.
class HomeoController extends ChangeNotifier {
  final HomeoRepository repository;

  HomeoController({required this.repository});

  bool isLoading = true;
  HomeoTab activeTab = HomeoTab.diseases;
  UiPlatformMode platformMode = UiPlatformMode.auto;

  // Diseases & Remedies (Default Home) state
  String diseaseQuery = '';
  String diseaseCategory = 'All';
  List<DiseaseGuide> diseases = [];
  DiseaseGuide? selectedDisease;

  // Materia Medica state
  String medQuery = '';
  String routeFilter = 'ALL';
  List<Medicine> medicines = [];
  List<Medicine> allMedicines = [];
  MedicineDetails? selectedMedDetails;
  MedicineDetails? editingMedicineDetails;

  // Repertory state
  String symptomQuery = '';
  String symptomChapter = 'All';
  List<Symptom> symptoms = [];
  final Set<int> selectedSymptomIds = {};
  List<RepertoryResult> repertoryResults = [];
  List<RepertoryDiagnosisMatch> repertoryDiagnoses = [];
  List<RepertoryTestRecommendation> repertoryTests = [];

  // Compositions state
  List<Composition> savedCompositions = [];

  // Patients & Rx state
  String patientQuery = '';
  List<Patient> patients = [];
  PatientHistory? selectedPatientHistory;

  // Purchases state
  String purchaseQuery = '';
  List<MedicinePurchase> purchases = [];

  // Settings & Update state
  AppSettings settings = const AppSettings();
  UpdateInfo updateInfo = const UpdateInfo();

  String? initError;

  Future<void> initialize() async {
    isLoading = true;
    initError = null;
    notifyListeners();
    try {
      await repository.init();
      _refreshAll();
    } catch (e) {
      initError = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
    // Silent background update check (never blocks startup or shows offline errors)
    if (AppMeta.autoUpdatesEnabled) {
      checkForUpdates(silent: true);
    }
  }

  void _refreshAll() {
    settings = repository.getSettings();
    diseases = repository.getDiseases(query: diseaseQuery, category: diseaseCategory);
    if (diseases.isNotEmpty && selectedDisease == null) selectedDisease = diseases.first;
    allMedicines = repository.searchMedicines();
    medicines = repository.searchMedicines(query: medQuery, routeFilter: routeFilter);
    if (medicines.isNotEmpty && selectedMedDetails == null) {
      selectedMedDetails = repository.getMedicineDetails(medicines.first.id);
    }
    symptoms = repository.getAllSymptoms(query: symptomQuery, chapter: symptomChapter);
    savedCompositions = repository.getCompositions();
    patients = repository.getPatients(query: patientQuery);
    purchases = repository.getPurchases(query: purchaseQuery);
  }

  void setTab(HomeoTab tab) {
    activeTab = tab;
    notifyListeners();
  }

  void setPlatformMode(UiPlatformMode mode) {
    platformMode = mode;
    notifyListeners();
  }

  AppThemeMode get themeMode => AppThemeMode.fromKey(settings.themeMode);

  Future<void> setThemeMode(AppThemeMode mode) async {
    await saveSettings(settings.copyWith(themeMode: mode.key));
  }

  Future<void> cycleThemeMode() async {
    final next = switch (themeMode) {
      AppThemeMode.auto => AppThemeMode.day,
      AppThemeMode.day => AppThemeMode.night,
      AppThemeMode.night => AppThemeMode.auto,
    };
    await setThemeMode(next);
  }

  // -------------------- Materia Medica Actions --------------------

  void searchMedicines(String q) {
    medQuery = q;
    medicines = repository.searchMedicines(query: medQuery, routeFilter: routeFilter);
    notifyListeners();
  }

  void setRouteFilter(String filter) {
    routeFilter = filter;
    medicines = repository.searchMedicines(query: medQuery, routeFilter: routeFilter);
    notifyListeners();
  }

  void selectMedicine(int id) {
    selectedMedDetails = repository.getMedicineDetails(id);
    notifyListeners();
  }

  void jumpToMedicineDetails(int id) {
    selectedMedDetails = repository.getMedicineDetails(id);
    activeTab = HomeoTab.search;
    notifyListeners();
  }

  void startEditMedicine(MedicineDetails med) {
    editingMedicineDetails = med;
    activeTab = HomeoTab.addEdit;
    notifyListeners();
  }

  void cancelEditMedicine() {
    editingMedicineDetails = null;
    notifyListeners();
  }

  Future<int> addMedicine(Medicine med, DosageRule? dosage) async {
    final id = await repository.addMedicine(med, dosage);
    allMedicines = repository.searchMedicines();
    medicines = repository.searchMedicines(query: medQuery, routeFilter: routeFilter);
    selectedMedDetails = repository.getMedicineDetails(id);
    notifyListeners();
    return id;
  }

  Future<void> updateMedicine(Medicine med, DosageRule? dosage) async {
    await repository.updateMedicine(med, dosage);
    editingMedicineDetails = null;
    allMedicines = repository.searchMedicines();
    medicines = repository.searchMedicines(query: medQuery, routeFilter: routeFilter);
    selectedMedDetails = repository.getMedicineDetails(med.id);
    activeTab = HomeoTab.search;
    notifyListeners();
  }

  // -------------------- Repertory Actions --------------------

  void searchSymptoms(String q) {
    symptomQuery = q;
    symptoms = repository.getAllSymptoms(query: q, chapter: symptomChapter);
    notifyListeners();
  }

  void filterSymptomChapter(String chapter) {
    symptomChapter = chapter;
    symptoms = repository.getAllSymptoms(query: symptomQuery, chapter: chapter);
    notifyListeners();
  }

  void _recomputeRepertory() {
    final ids = selectedSymptomIds.toList();
    repertoryResults = repository.repertorizeSymptoms(ids);
    repertoryDiagnoses = repository.diagnoseFromSymptoms(ids, repertoryResults);
    repertoryTests = repository.recommendTestsFromDiagnoses(repertoryDiagnoses);
  }

  void toggleSymptom(int id) {
    if (selectedSymptomIds.contains(id)) {
      selectedSymptomIds.remove(id);
    } else {
      selectedSymptomIds.add(id);
    }
    _recomputeRepertory();
    notifyListeners();
  }

  void clearSelectedSymptoms() {
    selectedSymptomIds.clear();
    repertoryResults = [];
    repertoryDiagnoses = [];
    repertoryTests = [];
    notifyListeners();
  }

  void jumpToDiseaseDetails(int diseaseId) {
    final found = repository.getDiseases().where((d) => d.id == diseaseId).firstOrNull;
    if (found != null) {
      diseaseQuery = '';
      diseaseCategory = 'All';
      diseases = repository.getDiseases();
      selectedDisease = found;
      activeTab = HomeoTab.diseases;
      notifyListeners();
    }
  }

  // -------------------- Compositions Actions --------------------

  List<CompositionWarning> checkComposition(List<({int medicineId, String potency})> items) {
    return repository.checkComposition(items);
  }

  Future<void> saveComposition({
    required String title,
    required String targetCondition,
    required List<CompositionIngredient> ingredients,
    required String instructions,
    required List<CompositionWarning> warnings,
  }) async {
    await repository.saveComposition(
      title: title,
      targetCondition: targetCondition,
      ingredients: ingredients,
      instructions: instructions,
      warnings: warnings,
    );
    savedCompositions = repository.getCompositions();
    notifyListeners();
  }

  Future<void> updateComposition(Composition comp) async {
    await repository.updateComposition(comp);
    savedCompositions = repository.getCompositions();
    notifyListeners();
  }

  Future<void> deleteComposition(int id) async {
    await repository.deleteComposition(id);
    savedCompositions = repository.getCompositions();
    notifyListeners();
  }

  // -------------------- Patients & Rx Actions --------------------

  List<Medicine> getQuickSuggestions(String complaintsText) {
    return repository.getQuickSuggestedRemedies(complaintsText);
  }

  void searchPatients(String q) {
    patientQuery = q;
    patients = repository.getPatients(query: q);
    notifyListeners();
  }

  void selectPatient(int id) {
    selectedPatientHistory = repository.getPatientHistory(id);
    notifyListeners();
  }

  Future<int> addPatient({
    required String name,
    String age = '',
    String gender = 'Male',
    String phone = '',
    String address = '',
    String medicalHistory = '',
  }) async {
    final id = await repository.addPatient(
      name: name,
      age: age,
      gender: gender,
      phone: phone,
      address: address,
      medicalHistory: medicalHistory,
    );
    patients = repository.getPatients(query: patientQuery);
    selectedPatientHistory = repository.getPatientHistory(id);
    notifyListeners();
    return id;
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
    final rx = await repository.createPrescription(
      patientId: patientId,
      visitDate: visitDate,
      chiefComplaints: chiefComplaints,
      medicines: medicines,
      doctorNotes: doctorNotes,
      nextPlan: nextPlan,
      visitingFee: visitingFee,
      discount: discount,
      paymentStatus: paymentStatus,
    );
    selectedPatientHistory = repository.getPatientHistory(patientId);
    notifyListeners();
    return rx;
  }

  Future<void> updateOutcome({
    required int rxId,
    required int patientId,
    required String outcomeStatus,
    required String outcomeNotes,
    required String nextPlan,
  }) async {
    await repository.updatePrescriptionOutcome(
      id: rxId,
      outcomeStatus: outcomeStatus,
      outcomeNotes: outcomeNotes,
      nextPlan: nextPlan,
    );
    selectedPatientHistory = repository.getPatientHistory(patientId);
    notifyListeners();
  }

  Future<void> deletePrescription(int rxId, int patientId) async {
    await repository.deletePrescription(rxId);
    selectedPatientHistory = repository.getPatientHistory(patientId);
    notifyListeners();
  }

  // -------------------- Purchases Actions --------------------

  void searchPurchases(String q) {
    purchaseQuery = q;
    purchases = repository.getPurchases(query: q);
    notifyListeners();
  }

  Future<void> addPurchase(MedicinePurchase purchase) async {
    await repository.addPurchase(purchase);
    purchases = repository.getPurchases(query: purchaseQuery);
    notifyListeners();
  }

  Future<void> markPurchaseFinished(int id, String finishedDate) async {
    await repository.markPurchaseFinished(id, finishedDate);
    purchases = repository.getPurchases(query: purchaseQuery);
    notifyListeners();
  }

  Future<void> deletePurchase(int id) async {
    await repository.deletePurchase(id);
    purchases = repository.getPurchases(query: purchaseQuery);
    notifyListeners();
  }

  // -------------------- Settings, Backup & Updates --------------------

  Future<void> saveSettings(AppSettings next) async {
    settings = await repository.saveSettings(next);
    notifyListeners();
  }

  Map<String, dynamic> exportBackupJson() => repository.exportAllJson();

  Future<int> restoreBackupJson(Map<String, dynamic> data) async {
    final count = await repository.importAllJson(data);
    selectedMedDetails = null;
    selectedPatientHistory = null;
    _refreshAll();
    notifyListeners();
    return count;
  }

  Future<void> checkForUpdates({bool silent = false}) async {
    if (!silent) {
      updateInfo = const UpdateInfo(state: 'checking');
      notifyListeners();
    }
    final result = await UpdateService.checkForUpdates(silent: silent);
    if (!silent || result.state == 'available') {
      updateInfo = result;
      notifyListeners();
    }
  }


  // -------------------- Diseases & Remedies Actions --------------------

  void searchDiseases(String q) {
    diseaseQuery = q;
    diseases = repository.getDiseases(query: diseaseQuery, category: diseaseCategory);
    notifyListeners();
  }

  void filterDiseaseCategory(String cat) {
    diseaseCategory = cat;
    diseases = repository.getDiseases(query: diseaseQuery, category: diseaseCategory);
    notifyListeners();
  }

  void selectDisease(DiseaseGuide d) {
    selectedDisease = d;
    notifyListeners();
  }

  Future<void> saveDisease({
    required String name,
    required String bengaliName,
    required String category,
    required String symptoms,
    required String causes,
    required String details,
    required List<DiseaseRemedy> remedies,
    List<DiseaseTest> tests = const [],
  }) async {
    final created = await repository.addDisease(
      name: name,
      bengaliName: bengaliName,
      category: category,
      symptoms: symptoms,
      causes: causes,
      details: details,
      remedies: remedies,
      tests: tests,
    );
    diseases = repository.getDiseases(query: diseaseQuery, category: diseaseCategory);
    selectedDisease = created;
    notifyListeners();
  }

  Future<void> updateDisease(DiseaseGuide updated) async {
    final saved = await repository.updateDisease(updated);
    diseases = repository.getDiseases(query: diseaseQuery, category: diseaseCategory);
    selectedDisease = saved;
    notifyListeners();
  }

  Future<void> deleteDisease(int id) async {
    await repository.deleteDisease(id);
    diseases = repository.getDiseases(query: diseaseQuery, category: diseaseCategory);
    if (selectedDisease?.id == id) {
      selectedDisease = diseases.isNotEmpty ? diseases.first : null;
    }
    notifyListeners();
  }

  void openMedicineByName(String name) {
    final med = repository.findMedicineByName(name);
    if (med != null) {
      selectMedicine(med.id);
      activeTab = HomeoTab.search;
      notifyListeners();
    }
  }
}
