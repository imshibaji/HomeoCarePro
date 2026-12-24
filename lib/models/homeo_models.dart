import 'dart:convert';

class Medicine {
  final int id;
  final String name;
  final String bengaliName;
  final String latinName;
  final String source;
  final String sphereOfAction;
  final String keynotes;
  final String diseases;
  final String aggravation;
  final String amelioration;
  final String description;
  final String usageRoute;
  final String usageMethod;
  final String actionSummary;

  const Medicine({
    required this.id,
    required this.name,
    this.bengaliName = '',
    this.latinName = '',
    this.source = 'Plant',
    this.sphereOfAction = '',
    this.keynotes = '',
    this.diseases = '',
    this.aggravation = '',
    this.amelioration = '',
    this.description = '',
    this.usageRoute = 'Oral (খাওয়ার জন্য)',
    this.usageMethod = '',
    this.actionSummary = '',
  });

  factory Medicine.fromJson(Map<String, dynamic> json) => Medicine(
        id: _toInt(json['id']),
        name: (json['name'] ?? '').toString(),
        bengaliName: (json['bengali_name'] ?? '').toString(),
        latinName: (json['latin_name'] ?? '').toString(),
        source: (json['source'] ?? 'Plant').toString(),
        sphereOfAction: (json['sphere_of_action'] ?? '').toString(),
        keynotes: (json['keynotes'] ?? '').toString(),
        diseases: (json['diseases'] ?? '').toString(),
        aggravation: (json['aggravation'] ?? '').toString(),
        amelioration: (json['amelioration'] ?? '').toString(),
        description: (json['description'] ?? '').toString(),
        usageRoute: (json['usage_route'] ?? 'Oral (খাওয়ার জন্য)').toString(),
        usageMethod: (json['usage_method'] ?? '').toString(),
        actionSummary: (json['action_summary'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'bengali_name': bengaliName,
        'latin_name': latinName,
        'source': source,
        'sphere_of_action': sphereOfAction,
        'keynotes': keynotes,
        'diseases': diseases,
        'aggravation': aggravation,
        'amelioration': amelioration,
        'description': description,
        'usage_route': usageRoute,
        'usage_method': usageMethod,
        'action_summary': actionSummary,
      };
}

class DosageRule {
  final int id;
  final int medicineId;
  final String conditionType;
  final String potency;
  final String dosageText;
  final String frequency;
  final String effectivenessNotes;

  const DosageRule({
    required this.id,
    required this.medicineId,
    required this.conditionType,
    required this.potency,
    required this.dosageText,
    required this.frequency,
    this.effectivenessNotes = '',
  });

  factory DosageRule.fromJson(Map<String, dynamic> json) => DosageRule(
        id: _toInt(json['id']),
        medicineId: _toInt(json['medicine_id']),
        conditionType: (json['condition_type'] ?? 'Acute').toString(),
        potency: (json['potency'] ?? '30C').toString(),
        dosageText: (json['dosage_text'] ?? '').toString(),
        frequency: (json['frequency'] ?? '').toString(),
        effectivenessNotes: (json['effectiveness_notes'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'medicine_id': medicineId,
        'condition_type': conditionType,
        'potency': potency,
        'dosage_text': dosageText,
        'frequency': frequency,
        'effectiveness_notes': effectivenessNotes,
      };
}

class Symptom {
  final int id;
  final String chapter;
  final String symptomEn;
  final String symptomBn;
  final String keywords;

  const Symptom({
    required this.id,
    required this.chapter,
    required this.symptomEn,
    required this.symptomBn,
    this.keywords = '',
  });

  factory Symptom.fromJson(Map<String, dynamic> json) => Symptom(
        id: _toInt(json['id']),
        chapter: (json['chapter'] ?? '').toString(),
        symptomEn: (json['symptom_en'] ?? '').toString(),
        symptomBn: (json['symptom_bn'] ?? '').toString(),
        keywords: (json['keywords'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'chapter': chapter,
        'symptom_en': symptomEn,
        'symptom_bn': symptomBn,
        'keywords': keywords,
      };
}

class RemedySymptomMapping {
  final int id;
  final int medicineId;
  final int symptomId;
  final int grade;

  const RemedySymptomMapping({
    required this.id,
    required this.medicineId,
    required this.symptomId,
    required this.grade,
  });

  factory RemedySymptomMapping.fromJson(Map<String, dynamic> json) =>
      RemedySymptomMapping(
        id: _toInt(json['id']),
        medicineId: _toInt(json['medicine_id']),
        symptomId: _toInt(json['symptom_id']),
        grade: _toInt(json['grade'], fallback: 1),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'medicine_id': medicineId,
        'symptom_id': symptomId,
        'grade': grade,
      };
}

class RemedyRelationship {
  final int id;
  final int medicineAId;
  final int medicineBId;
  final String relationType;
  final String note;

  const RemedyRelationship({
    required this.id,
    required this.medicineAId,
    required this.medicineBId,
    required this.relationType,
    this.note = '',
  });

  factory RemedyRelationship.fromJson(Map<String, dynamic> json) =>
      RemedyRelationship(
        id: _toInt(json['id']),
        medicineAId: _toInt(json['medicine_a_id']),
        medicineBId: _toInt(json['medicine_b_id']),
        relationType: (json['relation_type'] ?? 'complementary').toString(),
        note: (json['note'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'medicine_a_id': medicineAId,
        'medicine_b_id': medicineBId,
        'relation_type': relationType,
        'note': note,
      };
}

class RelatedMedicineView {
  final int relatedId;
  final String relatedName;
  final String relatedBengaliName;
  final String relationType;
  final String note;

  const RelatedMedicineView({
    required this.relatedId,
    required this.relatedName,
    required this.relatedBengaliName,
    required this.relationType,
    required this.note,
  });
}

class SymptomWithGrade {
  final Symptom symptom;
  final int grade;

  const SymptomWithGrade({required this.symptom, required this.grade});
}

class MedicineDetails {
  final Medicine medicine;
  final List<DosageRule> dosages;
  final List<SymptomWithGrade> symptoms;
  final List<RelatedMedicineView> relationships;

  const MedicineDetails({
    required this.medicine,
    required this.dosages,
    required this.symptoms,
    required this.relationships,
  });
}

class RepertoryResult {
  final Medicine medicine;
  final int matchedCount;
  final int totalScore;
  final String matchedSymptoms;
  final List<DosageRule> dosages;

  const RepertoryResult({
    required this.medicine,
    required this.matchedCount,
    required this.totalScore,
    required this.matchedSymptoms,
    required this.dosages,
  });
}

class RepertoryDiagnosisMatch {
  final DiseaseGuide disease;
  final int matchedSymptomCount;
  final int matchScore;
  final List<String> matchedReasons;

  const RepertoryDiagnosisMatch({
    required this.disease,
    required this.matchedSymptomCount,
    required this.matchScore,
    required this.matchedReasons,
  });
}

class RepertoryTestRecommendation {
  final DiseaseTest test;
  final List<String> relatedDiseases;
  final int relevanceScore;

  const RepertoryTestRecommendation({
    required this.test,
    required this.relatedDiseases,
    required this.relevanceScore,
  });
}

class CompositionIngredient {
  final int medicineId;
  final String medicineName;
  final String potency;
  final String ratio;

  const CompositionIngredient({
    required this.medicineId,
    required this.medicineName,
    required this.potency,
    required this.ratio,
  });

  CompositionIngredient copyWith({
    int? medicineId,
    String? medicineName,
    String? potency,
    String? ratio,
  }) =>
      CompositionIngredient(
        medicineId: medicineId ?? this.medicineId,
        medicineName: medicineName ?? this.medicineName,
        potency: potency ?? this.potency,
        ratio: ratio ?? this.ratio,
      );

  factory CompositionIngredient.fromJson(Map<String, dynamic> json) =>
      CompositionIngredient(
        medicineId: _toInt(json['medicineId'] ?? json['medicine_id']),
        medicineName: (json['medicineName'] ?? json['medicine_name'] ?? '').toString(),
        potency: (json['potency'] ?? '30C').toString(),
        ratio: (json['ratio'] ?? '1 Part (10 ml)').toString(),
      );

  Map<String, dynamic> toJson() => {
        'medicineId': medicineId,
        'medicineName': medicineName,
        'potency': potency,
        'ratio': ratio,
      };
}

class CompositionWarning {
  final String level; // 'danger' | 'warning' | 'info'
  final String title;
  final String message;

  const CompositionWarning({
    required this.level,
    required this.title,
    required this.message,
  });

  factory CompositionWarning.fromJson(Map<String, dynamic> json) =>
      CompositionWarning(
        level: (json['level'] ?? 'info').toString(),
        title: (json['title'] ?? '').toString(),
        message: (json['message'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        'level': level,
        'title': title,
        'message': message,
      };
}

class Composition {
  final int id;
  final String title;
  final String targetCondition;
  final List<CompositionIngredient> ingredients;
  final String instructions;
  final List<CompositionWarning> warnings;
  final String createdAt;

  const Composition({
    required this.id,
    required this.title,
    this.targetCondition = '',
    required this.ingredients,
    this.instructions = '',
    this.warnings = const [],
    this.createdAt = '',
  });

  factory Composition.fromJson(Map<String, dynamic> json) {
    final ingRaw = json['ingredients'] ??
        (json['ingredients_json'] is String
            ? jsonDecode(json['ingredients_json'] as String)
            : []);
    final warnRaw = json['warnings'] ??
        (json['warnings_json'] is String
            ? jsonDecode(json['warnings_json'] as String)
            : []);
    return Composition(
      id: _toInt(json['id']),
      title: (json['title'] ?? '').toString(),
      targetCondition: (json['target_condition'] ?? '').toString(),
      ingredients: (ingRaw is List ? ingRaw : [])
          .whereType<Map>()
          .map((e) => CompositionIngredient.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      instructions: (json['instructions'] ?? '').toString(),
      warnings: (warnRaw is List ? warnRaw : [])
          .whereType<Map>()
          .map((e) => CompositionWarning.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      createdAt: (json['created_at'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'target_condition': targetCondition,
        'ingredients_json': jsonEncode(ingredients.map((e) => e.toJson()).toList()),
        'instructions': instructions,
        'warnings_json': jsonEncode(warnings.map((e) => e.toJson()).toList()),
        'created_at': createdAt,
      };
}

class Patient {
  final int id;
  final String name;
  final String age;
  final String gender;
  final String phone;
  final String address;
  final String medicalHistory;
  final String createdAt;

  const Patient({
    required this.id,
    required this.name,
    this.age = '',
    this.gender = 'Male',
    this.phone = '',
    this.address = '',
    this.medicalHistory = '',
    this.createdAt = '',
  });

  factory Patient.fromJson(Map<String, dynamic> json) => Patient(
        id: _toInt(json['id']),
        name: (json['name'] ?? '').toString(),
        age: (json['age'] ?? '').toString(),
        gender: (json['gender'] ?? 'Male').toString(),
        phone: (json['phone'] ?? '').toString(),
        address: (json['address'] ?? '').toString(),
        medicalHistory: (json['medical_history'] ?? '').toString(),
        createdAt: (json['created_at'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'age': age,
        'gender': gender,
        'phone': phone,
        'address': address,
        'medical_history': medicalHistory,
        'created_at': createdAt,
      };
}

class PrescribedMedicine {
  final int medicineId;
  final String medicineName;
  final String potency;
  final String usageRoute;
  final String dosage;
  final String durationDays;
  final double price;

  const PrescribedMedicine({
    required this.medicineId,
    required this.medicineName,
    this.potency = '30C',
    this.usageRoute = 'Oral',
    this.dosage = '2 drops 3 times daily',
    this.durationDays = '7 days',
    this.price = 60,
  });

  PrescribedMedicine copyWith({
    int? medicineId,
    String? medicineName,
    String? potency,
    String? usageRoute,
    String? dosage,
    String? durationDays,
    double? price,
  }) =>
      PrescribedMedicine(
        medicineId: medicineId ?? this.medicineId,
        medicineName: medicineName ?? this.medicineName,
        potency: potency ?? this.potency,
        usageRoute: usageRoute ?? this.usageRoute,
        dosage: dosage ?? this.dosage,
        durationDays: durationDays ?? this.durationDays,
        price: price ?? this.price,
      );

  factory PrescribedMedicine.fromJson(Map<String, dynamic> json) =>
      PrescribedMedicine(
        medicineId: _toInt(json['medicineId'] ?? json['medicine_id']),
        medicineName: (json['medicineName'] ?? json['medicine_name'] ?? '').toString(),
        potency: (json['potency'] ?? '30C').toString(),
        usageRoute: (json['usage_route'] ?? 'Oral').toString(),
        dosage: (json['dosage'] ?? '').toString(),
        durationDays: (json['duration_days'] ?? '7 days').toString(),
        price: _toDouble(json['price']),
      );

  Map<String, dynamic> toJson() => {
        'medicineId': medicineId,
        'medicineName': medicineName,
        'potency': potency,
        'usage_route': usageRoute,
        'dosage': dosage,
        'duration_days': durationDays,
        'price': price,
      };
}

class Prescription {
  final int id;
  final int patientId;
  final int visitNumber;
  final String visitDate;
  final String chiefComplaints;
  final List<PrescribedMedicine> medicines;
  final String doctorNotes;
  final String outcomeStatus;
  final String outcomeNotes;
  final String nextPlan;
  final double visitingFee;
  final double medicineTotal;
  final double discount;
  final double grandTotal;
  final String paymentStatus;
  final String invoiceNo;
  final String createdAt;

  const Prescription({
    required this.id,
    required this.patientId,
    required this.visitNumber,
    required this.visitDate,
    this.chiefComplaints = '',
    required this.medicines,
    this.doctorNotes = '',
    this.outcomeStatus = 'Ongoing',
    this.outcomeNotes = '',
    this.nextPlan = '',
    this.visitingFee = 0,
    this.medicineTotal = 0,
    this.discount = 0,
    this.grandTotal = 0,
    this.paymentStatus = 'Paid',
    this.invoiceNo = '',
    this.createdAt = '',
  });

  factory Prescription.fromJson(Map<String, dynamic> json) {
    final medsRaw = json['medicines'] ??
        (json['medicines_json'] is String
            ? jsonDecode(json['medicines_json'] as String)
            : []);
    return Prescription(
      id: _toInt(json['id']),
      patientId: _toInt(json['patient_id']),
      visitNumber: _toInt(json['visit_number'], fallback: 1),
      visitDate: (json['visit_date'] ?? '').toString(),
      chiefComplaints: (json['chief_complaints'] ?? '').toString(),
      medicines: (medsRaw is List ? medsRaw : [])
          .whereType<Map>()
          .map((e) => PrescribedMedicine.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      doctorNotes: (json['doctor_notes'] ?? '').toString(),
      outcomeStatus: (json['outcome_status'] ?? 'Ongoing').toString(),
      outcomeNotes: (json['outcome_notes'] ?? '').toString(),
      nextPlan: (json['next_plan'] ?? '').toString(),
      visitingFee: _toDouble(json['visiting_fee']),
      medicineTotal: _toDouble(json['medicine_total']),
      discount: _toDouble(json['discount']),
      grandTotal: _toDouble(json['grand_total']),
      paymentStatus: (json['payment_status'] ?? 'Paid').toString(),
      invoiceNo: (json['invoice_no'] ?? '').toString(),
      createdAt: (json['created_at'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patient_id': patientId,
        'visit_number': visitNumber,
        'visit_date': visitDate,
        'chief_complaints': chiefComplaints,
        'medicines_json': jsonEncode(medicines.map((e) => e.toJson()).toList()),
        'doctor_notes': doctorNotes,
        'outcome_status': outcomeStatus,
        'outcome_notes': outcomeNotes,
        'next_plan': nextPlan,
        'visiting_fee': visitingFee,
        'medicine_total': medicineTotal,
        'discount': discount,
        'grand_total': grandTotal,
        'payment_status': paymentStatus,
        'invoice_no': invoiceNo,
        'created_at': createdAt,
      };
}

class PatientHistory {
  final Patient patient;
  final List<Prescription> prescriptions;

  const PatientHistory({required this.patient, required this.prescriptions});
}

class MedicinePurchase {
  final int id;
  final int? medicineId;
  final String medicineName;
  final String potency;
  final String purchaseDate;
  final String supplierName;
  final String unitType;
  final double quantity;
  final double purchasePrice;
  final double sellingPrice;
  final String status;
  final String finishedDate;
  final String notes;
  final String createdAt;

  const MedicinePurchase({
    required this.id,
    this.medicineId,
    required this.medicineName,
    this.potency = '30C',
    required this.purchaseDate,
    this.supplierName = '',
    this.unitType = '30 ml Sealed Bottle',
    this.quantity = 1,
    this.purchasePrice = 0,
    this.sellingPrice = 0,
    this.status = 'In Stock',
    this.finishedDate = '',
    this.notes = '',
    this.createdAt = '',
  });

  bool get isFinished =>
      status.contains('Finished') || status.contains('শেষ');

  int get daysRunning {
    final start = DateTime.tryParse(purchaseDate);
    if (start == null) return 0;
    final end = (isFinished && finishedDate.isNotEmpty)
        ? (DateTime.tryParse(finishedDate) ?? DateTime.now())
        : DateTime.now();
    final diff = end.difference(start).inDays;
    return diff < 0 ? 0 : diff;
  }

  factory MedicinePurchase.fromJson(Map<String, dynamic> json) =>
      MedicinePurchase(
        id: _toInt(json['id']),
        medicineId: json['medicine_id'] == null ? null : _toInt(json['medicine_id']),
        medicineName: (json['medicine_name'] ?? '').toString(),
        potency: (json['potency'] ?? '30C').toString(),
        purchaseDate: (json['purchase_date'] ?? '').toString(),
        supplierName: (json['supplier_name'] ?? '').toString(),
        unitType: (json['unit_type'] ?? '30 ml Sealed Bottle').toString(),
        quantity: _toDouble(json['quantity'], fallback: 1),
        purchasePrice: _toDouble(json['purchase_price']),
        sellingPrice: _toDouble(json['selling_price']),
        status: (json['status'] ?? 'In Stock').toString(),
        finishedDate: (json['finished_date'] ?? '').toString(),
        notes: (json['notes'] ?? '').toString(),
        createdAt: (json['created_at'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'medicine_id': medicineId,
        'medicine_name': medicineName,
        'potency': potency,
        'purchase_date': purchaseDate,
        'supplier_name': supplierName,
        'unit_type': unitType,
        'quantity': quantity,
        'purchase_price': purchasePrice,
        'selling_price': sellingPrice,
        'status': status,
        'finished_date': finishedDate,
        'notes': notes,
        'created_at': createdAt,
      };
}

class AppSettings {
  final String appName;
  final String appTagline;
  final String appLogoBase64;
  final String clinicName;
  final String doctorName;
  final String clinicAddress;
  final String clinicPhone;
  final String clinicEmail;
  final String invoiceHeaderNote;
  final String invoiceFooterNote;
  final String currencySymbol;
  final double defaultVisitingFee;
  final String themeMode; // auto | day | night

  const AppSettings({
    this.appName = 'HomeoCare Pro',
    this.appTagline = 'Homeopathy Database & Clinic Studio',
    this.appLogoBase64 = '',
    this.clinicName = 'HomeoCare Pro Clinic',
    this.doctorName = '',
    this.clinicAddress = '',
    this.clinicPhone = '',
    this.clinicEmail = '',
    this.invoiceHeaderNote = '',
    this.invoiceFooterNote =
        'Thank you for visiting. Please bring this prescription on your next follow-up.',
    this.currencySymbol = '₹',
    this.defaultVisitingFee = 200.0,
    this.themeMode = 'auto',
  });

  AppSettings copyWith({
    String? appName,
    String? appTagline,
    String? appLogoBase64,
    String? clinicName,
    String? doctorName,
    String? clinicAddress,
    String? clinicPhone,
    String? clinicEmail,
    String? invoiceHeaderNote,
    String? invoiceFooterNote,
    String? currencySymbol,
    double? defaultVisitingFee,
    String? themeMode,
  }) =>
      AppSettings(
        appName: appName ?? this.appName,
        appTagline: appTagline ?? this.appTagline,
        appLogoBase64: appLogoBase64 ?? this.appLogoBase64,
        clinicName: clinicName ?? this.clinicName,
        doctorName: doctorName ?? this.doctorName,
        clinicAddress: clinicAddress ?? this.clinicAddress,
        clinicPhone: clinicPhone ?? this.clinicPhone,
        clinicEmail: clinicEmail ?? this.clinicEmail,
        invoiceHeaderNote: invoiceHeaderNote ?? this.invoiceHeaderNote,
        invoiceFooterNote: invoiceFooterNote ?? this.invoiceFooterNote,
        currencySymbol: currencySymbol ?? this.currencySymbol,
        defaultVisitingFee: defaultVisitingFee ?? this.defaultVisitingFee,
        themeMode: themeMode ?? this.themeMode,
      );

  factory AppSettings.fromMap(Map<String, String> map) => AppSettings(
        appName: map['app_name'] ?? 'HomeoCare Pro',
        appTagline: map['app_tagline'] ?? 'Homeopathy Database & Clinic Studio',
        appLogoBase64: map['app_logo'] ?? '',
        clinicName: map['clinic_name'] ?? 'HomeoCare Pro Clinic',
        doctorName: map['doctor_name'] ?? '',
        clinicAddress: map['clinic_address'] ?? '',
        clinicPhone: map['clinic_phone'] ?? '',
        clinicEmail: map['clinic_email'] ?? '',
        invoiceHeaderNote: map['invoice_header_note'] ?? '',
        invoiceFooterNote: map['invoice_footer_note'] ??
            'Thank you for visiting. Please bring this prescription on your next follow-up.',
        currencySymbol: map['currency_symbol'] ?? '₹',
        defaultVisitingFee: double.tryParse(map['default_visiting_fee'] ?? '') ?? 200.0,
        themeMode: map['app_theme_mode'] ?? 'auto',
      );

  Map<String, String> toMap() => {
        'app_name': appName,
        'app_tagline': appTagline,
        'app_logo': appLogoBase64,
        'clinic_name': clinicName,
        'doctor_name': doctorName,
        'clinic_address': clinicAddress,
        'clinic_phone': clinicPhone,
        'clinic_email': clinicEmail,
        'invoice_header_note': invoiceHeaderNote,
        'invoice_footer_note': invoiceFooterNote,
        'currency_symbol': currencySymbol,
        'default_visiting_fee': defaultVisitingFee.toStringAsFixed(0),
        'app_theme_mode': themeMode,
      };
}

class UpdateInfo {
  final String state; // idle | checking | up-to-date | available | disabled | error
  final String version;
  final String message;
  final String downloadUrl;
  final String assetName;
  final String releaseNotes;
  final String installHint;
  final String releasePageUrl;

  const UpdateInfo({
    this.state = 'idle',
    this.version = '',
    this.message = '',
    this.downloadUrl = '',
    this.assetName = '',
    this.releaseNotes = '',
    this.installHint = '',
    this.releasePageUrl = '',
  });
}

int _toInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

double _toDouble(dynamic value, {double fallback = 0}) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

class DiseaseRemedy {
  final String medicineName;
  final String potency;
  final String route;
  final String whenToUse;
  final String usageNote;

  const DiseaseRemedy({
    required this.medicineName,
    this.potency = '30C',
    this.route = 'Oral',
    this.whenToUse = '',
    this.usageNote = '',
  });

  factory DiseaseRemedy.fromJson(Map<String, dynamic> j) => DiseaseRemedy(
        medicineName: (j['medicine_name'] ?? '').toString(),
        potency: (j['potency'] ?? '30C').toString(),
        route: (j['route'] ?? 'Oral').toString(),
        whenToUse: (j['when_to_use'] ?? '').toString(),
        usageNote: (j['usage_note'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        'medicine_name': medicineName,
        'potency': potency,
        'route': route,
        'when_to_use': whenToUse,
        'usage_note': usageNote,
      };
}


class DiseaseTest {
  final String testName;
  final String bengaliName;
  final String category;
  final String urgency; // Essential | Recommended | If Persistent
  final String purpose;
  final String preparation;

  const DiseaseTest({
    required this.testName,
    this.bengaliName = '',
    this.category = 'Lab',
    this.urgency = 'Recommended',
    this.purpose = '',
    this.preparation = 'No special preparation',
  });

  factory DiseaseTest.fromJson(Map<String, dynamic> j) => DiseaseTest(
        testName: (j['test_name'] ?? '').toString(),
        bengaliName: (j['bengali_name'] ?? '').toString(),
        category: (j['category'] ?? 'Lab').toString(),
        urgency: (j['urgency'] ?? 'Recommended').toString(),
        purpose: (j['purpose'] ?? '').toString(),
        preparation: (j['preparation'] ?? 'No special preparation').toString(),
      );

  Map<String, dynamic> toJson() => {
        'test_name': testName,
        'bengali_name': bengaliName,
        'category': category,
        'urgency': urgency,
        'purpose': purpose,
        'preparation': preparation,
      };
}

class DiseaseGuide {
  final int id;
  final String name;
  final String bengaliName;
  final String category;
  final String symptoms;
  final String causes;
  final String details;
  final List<DiseaseRemedy> remedies;
  final List<DiseaseTest> tests;

  const DiseaseGuide({
    required this.id,
    required this.name,
    this.bengaliName = '',
    this.category = 'General',
    this.symptoms = '',
    this.causes = '',
    this.details = '',
    this.remedies = const [],
    this.tests = const [],
  });

  factory DiseaseGuide.fromJson(Map<String, dynamic> j) => DiseaseGuide(
        id: (j['id'] as num?)?.toInt() ?? 0,
        name: (j['name'] ?? '').toString(),
        bengaliName: (j['bengali_name'] ?? '').toString(),
        category: (j['category'] ?? 'General').toString(),
        symptoms: (j['symptoms'] ?? '').toString(),
        causes: (j['causes'] ?? '').toString(),
        details: (j['details'] ?? '').toString(),
        remedies: ((j['remedies'] as List?) ?? [])
            .map((e) => DiseaseRemedy.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        tests: ((j['tests'] as List?) ?? [])
            .map((e) => DiseaseTest.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'bengali_name': bengaliName,
        'category': category,
        'symptoms': symptoms,
        'causes': causes,
        'details': details,
        'remedies': remedies.map((r) => r.toJson()).toList(),
        'tests': tests.map((t) => t.toJson()).toList(),
      };
}
