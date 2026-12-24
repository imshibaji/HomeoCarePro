import 'package:flutter/material.dart';
import '../../config/app_constants.dart';
import '../../config/app_theme.dart';
import '../../models/homeo_models.dart';
import '../../services/pdf_service.dart';
import '../../state/homeo_controller.dart';
import 'app_badges.dart';
import 'feature_workspaces.dart';
import 'invoice_preview_dialog.dart';
import 'searchable_medicine_picker.dart';

class PrescriptionWorkspace extends StatefulWidget {
  final HomeoController controller;
  final LayoutVariant variant;

  const PrescriptionWorkspace({
    super.key,
    required this.controller,
    required this.variant,
  });

  @override
  State<PrescriptionWorkspace> createState() => _PrescriptionWorkspaceState();
}

class _PrescriptionWorkspaceState extends State<PrescriptionWorkspace> {
  bool _showAddPatient = false;
  bool _showNewRx = false;
  bool _mobileShowDetail = false;
  int? _editingOutcomeId;

  // New patient controllers
  final _pName = TextEditingController();
  final _pAge = TextEditingController();
  String _pGender = 'Male';
  final _pPhone = TextEditingController();
  final _pAddress = TextEditingController();
  final _pHistory = TextEditingController();

  // New Rx controllers
  final _rxDate = TextEditingController(text: _today());
  final _rxComplaints = TextEditingController();
  final _rxNotes = TextEditingController();
  final _rxNextPlan = TextEditingController();
  late final TextEditingController _rxFee;
  final _rxDiscount = TextEditingController(text: '0');
  String _rxPaymentStatus = 'Paid';
  List<PrescribedMedicine> _rxMeds = [];
  List<CompositionWarning> _rxWarnings = [];

  // Outcome draft
  String _outcomeStatus = 'Improved';
  final _outcomeNotes = TextEditingController();
  final _outcomeNextPlan = TextEditingController();

  static String _today() => DateTime.now().toIso8601String().substring(0, 10);

  @override
  void initState() {
    super.initState();
    _rxFee = TextEditingController(text: widget.controller.settings.defaultVisitingFee.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _pName.dispose();
    _pAge.dispose();
    _pPhone.dispose();
    _pAddress.dispose();
    _pHistory.dispose();
    _rxDate.dispose();
    _rxComplaints.dispose();
    _rxNotes.dispose();
    _rxNextPlan.dispose();
    _rxFee.dispose();
    _rxDiscount.dispose();
    _outcomeNotes.dispose();
    _outcomeNextPlan.dispose();
    super.dispose();
  }

  void _recheckRxWarnings() {
    _rxWarnings = widget.controller.checkComposition(
      _rxMeds.map((m) => (medicineId: m.medicineId, potency: m.potency)).toList(),
    );
  }

  void _addMedicineToRx(Medicine med) {
    setState(() {
      _rxMeds.add(PrescribedMedicine(
        medicineId: med.id,
        medicineName: med.name,
        potency: '30C',
        usageRoute: med.usageRoute.contains('External')
            ? 'External'
            : med.usageRoute.contains('Both')
                ? 'Both'
                : 'Oral',
        dosage: '2 drops 3 times daily',
        durationDays: '7 days',
        price: 60,
      ));
      _recheckRxWarnings();
    });
  }

  Future<void> _savePatient() async {
    if (_pName.text.trim().isEmpty) return;
    await widget.controller.addPatient(
      name: _pName.text.trim(),
      age: _pAge.text.trim(),
      gender: _pGender,
      phone: _pPhone.text.trim(),
      address: _pAddress.text.trim(),
      medicalHistory: _pHistory.text.trim(),
    );
    _pName.clear();
    _pAge.clear();
    _pPhone.clear();
    _pAddress.clear();
    _pHistory.clear();
    setState(() {
      _showAddPatient = false;
      _mobileShowDetail = true;
    });
  }

  Future<void> _saveRx(Patient patient) async {
    if (_rxComplaints.text.trim().isEmpty || _rxMeds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter chief complaints and add at least 1 medicine.')),
      );
      return;
    }
    await widget.controller.createPrescription(
      patientId: patient.id,
      visitDate: _rxDate.text.trim().isEmpty ? _today() : _rxDate.text.trim(),
      chiefComplaints: _rxComplaints.text.trim(),
      medicines: List.from(_rxMeds),
      doctorNotes: _rxNotes.text.trim(),
      nextPlan: _rxNextPlan.text.trim(),
      visitingFee: double.tryParse(_rxFee.text) ?? 0,
      discount: double.tryParse(_rxDiscount.text) ?? 0,
      paymentStatus: _rxPaymentStatus,
    );
    setState(() {
      _rxComplaints.clear();
      _rxNotes.clear();
      _rxNextPlan.clear();
      _rxFee.text = widget.controller.settings.defaultVisitingFee.toStringAsFixed(0);
      _rxDiscount.text = '0';
      _rxMeds = [];
      _rxWarnings = [];
      _showNewRx = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Prescription & Invoice saved!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final isMobile = widget.variant == LayoutVariant.mobile;
    final history = c.selectedPatientHistory;

    if (isMobile) {
      if (_mobileShowDetail && history != null) {
        return Column(
          children: [
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => setState(() => _mobileShowDetail = false),
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('Patients'),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Track Report PDF',
                  onPressed: () => PdfService.printPatientTrackReport(history: history, settings: c.settings),
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                ),
              ],
            ),
            Expanded(child: SingleChildScrollView(child: _buildPatientWorkspace(history, isMobile: true))),
          ],
        );
      }
      return _buildPatientsPanel(c, isMobile: true);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 760) {
          return Column(
            children: [
              SizedBox(height: 250, child: _buildPatientsPanel(c, isMobile: true)),
              const SizedBox(height: 12),
              Expanded(
                child: history == null
                    ? const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('Select a patient from the list or add a "New Patient".'),
                        ),
                      )
                    : SingleChildScrollView(child: _buildPatientWorkspace(history, isMobile: true)),
              ),
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: widget.variant == LayoutVariant.web ? 340 : 310, child: _buildPatientsPanel(c, isMobile: false)),
            const SizedBox(width: 16),
            Expanded(
              child: history == null
                  ? const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('Select a patient from the list or add a "New Patient" to create prescriptions and track outcomes.'),
                      ),
                    )
                  : SingleChildScrollView(child: _buildPatientWorkspace(history, isMobile: false)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPatientsPanel(HomeoController c, {required bool isMobile}) {
    final selId = c.selectedPatientHistory?.patient.id;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Patients (${c.patients.length})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                  onPressed: () => setState(() => _showAddPatient = !_showAddPatient),
                  icon: Icon(_showAddPatient ? Icons.close : Icons.person_add_outlined, size: 16),
                  label: Text(_showAddPatient ? 'Cancel' : 'New Patient'),
                ),
              ],
            ),
            if (_showAddPatient) ...[
              const SizedBox(height: 10),
              Flexible(
                child: SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.panelBg(context),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.borderColor(context)),
                ),
                child: Column(
                  children: [
                    TextField(controller: _pName, decoration: const InputDecoration(labelText: 'Patient Name *')),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: _pAge, decoration: const InputDecoration(labelText: 'Age'))),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                isExpanded: true,
                            value: _pGender,
                            decoration: const InputDecoration(labelText: 'Gender'),
                            items: AppConstants.genderOptions.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                            onChanged: (v) => v != null ? setState(() => _pGender = v) : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(controller: _pPhone, decoration: const InputDecoration(labelText: 'Phone Number')),
                    const SizedBox(height: 8),
                    TextField(controller: _pAddress, decoration: const InputDecoration(labelText: 'Address')),
                    const SizedBox(height: 8),
                    TextField(controller: _pHistory, maxLines: 2, decoration: const InputDecoration(labelText: 'Past Medical History')),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(onPressed: _savePatient, child: const Text('Save Patient')),
                    ),
                  ],
                ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            TextField(
              decoration: const InputDecoration(
                hintText: 'Search patient by name or phone...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: c.searchPatients,
            ),
            const SizedBox(height: 10),
            if (!_showAddPatient)
              Expanded(
                child: c.patients.isEmpty
                  ? Center(child: Text('No patients yet. Add a New Patient to begin.', style: TextStyle(color: AppTheme.mutedText(context))))
                  : ListView.builder(
                      itemCount: c.patients.length,
                      itemBuilder: (_, idx) {
                        final p = c.patients[idx];
                        final isSel = p.id == selId;
                        return InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () {
                            c.selectPatient(p.id);
                            setState(() {
                              _showNewRx = false;
                              _editingOutcomeId = null;
                              if (isMobile) _mobileShowDetail = true;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: isSel ? AppTheme.softBox(context) : AppTheme.cardSurface(context),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: isSel ? AppTheme.primaryHeading(context) : AppTheme.borderColor(context)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                Text(
                                  'Age: ${p.age.isEmpty ? 'N/A' : p.age} | ${p.gender} | ${p.phone.isEmpty ? 'No phone' : p.phone}',
                                  style: TextStyle(fontSize: 12, color: AppTheme.primaryHeading(context)),
                                ),
                                if (p.medicalHistory.isNotEmpty)
                                  Text(p.medicalHistory, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: AppTheme.mutedText(context))),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientWorkspace(PatientHistory history, {required bool isMobile}) {
    final c = widget.controller;
    final p = history.patient;
    final cur = c.settings.currencySymbol;
    final quickSuggestions = c.getQuickSuggestions(_rxComplaints.text);
    final medSum = _rxMeds.fold<double>(0, (s, m) => s + m.price);
    final fee = double.tryParse(_rxFee.text) ?? 0;
    final disc = double.tryParse(_rxDiscount.text) ?? 0;
    final grandTotal = (medSum + fee - disc).clamp(0, double.infinity);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${p.name} — Prescriptions & Track Report',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.primaryHeading(context))),
                    Text('Age: ${p.age.isEmpty ? '-' : p.age} | Gender: ${p.gender} | Phone: ${p.phone.isEmpty ? '-' : p.phone}',
                        style: const TextStyle(fontSize: 13)),
                    if (p.medicalHistory.isNotEmpty)
                      Text('Medical History: ${p.medicalHistory}', style: TextStyle(fontSize: 12.5, color: AppTheme.mutedText(context))),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => setState(() => _showNewRx = !_showNewRx),
                      icon: const Icon(Icons.add_circle_outline, size: 17),
                      label: const Text('New Prescription'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => PdfService.printPatientTrackReport(history: history, settings: c.settings),
                      icon: const Icon(Icons.print, size: 17),
                      label: const Text('Track Report PDF'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (_showNewRx) ...[
          const SizedBox(height: 14),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: AppTheme.primaryHeading(context), width: 1.5),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('Create New Visit / Prescription',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.primaryHeading(context))),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => setState(() {
                          _showNewRx = false;
                          _rxWarnings = [];
                        }),
                        icon: const Icon(Icons.close, size: 16),
                        label: const Text('Cancel'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (isMobile) ...[
                    TextField(controller: _rxDate, decoration: const InputDecoration(labelText: 'Visit Date (YYYY-MM-DD)')),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _rxComplaints,
                      decoration: const InputDecoration(labelText: 'Chief Complaints & Symptoms'),
                      onChanged: (_) => setState(() {}),
                    ),
                  ] else
                    Row(
                      children: [
                        SizedBox(width: 170, child: TextField(controller: _rxDate, decoration: const InputDecoration(labelText: 'Visit Date'))),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _rxComplaints,
                            decoration: const InputDecoration(
                              labelText: 'Chief Complaints & Symptoms (type for instant remedy suggestions)',
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                  if (quickSuggestions.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.softBox(context),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFBAE6FD)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Quick Remedy Suggestions (Based on Symptoms)',
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppTheme.primaryHeading(context)),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: quickSuggestions.map((m) {
                              final added = _rxMeds.any((x) => x.medicineId == m.id);
                              final dosages = c.repository.getMedicineDetails(m.id)?.dosages ?? const [];
                              final doseLine = dosages.isNotEmpty
                                  ? '${dosages.first.potency} • ${dosages.first.dosageText}${dosages.first.frequency.isNotEmpty ? ' (${dosages.first.frequency})' : ''}'
                                  : '';
                              final rawDesc = m.actionSummary.isNotEmpty
                                  ? m.actionSummary
                                  : m.keynotes.isNotEmpty
                                      ? m.keynotes
                                      : m.description;
                              return Container(
                                width: isMobile ? double.infinity : 310,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                                decoration: BoxDecoration(
                                  color: AppTheme.panelBg(context),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppTheme.borderColor(context)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            m.bengaliName.isNotEmpty ? '${m.name} (${m.bengaliName})' : m.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppTheme.primaryHeading(context),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Material(
                                          color: added ? const Color(0xFF475569) : AppTheme.tealPrimary,
                                          borderRadius: BorderRadius.circular(6),
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(6),
                                            onTap: () => _addMedicineToRx(m),
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    added ? Icons.check_rounded : Icons.add_rounded,
                                                    size: 13,
                                                    color: Colors.white,
                                                  ),
                                                  const SizedBox(width: 3),
                                                  Text(
                                                    added ? 'Added' : 'Add',
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w700,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (doseLine.isNotEmpty) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        'Dose: $doseLine',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.subText(context),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 2),
                                    Text(
                                      rawDesc,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppTheme.mutedText(context),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showSearchableMedicinePicker(
                        context: context,
                        medicines: c.allMedicines,
                        isMobile: isMobile,
                        title: 'Add Medicine to Prescription',
                      );
                      if (picked != null) _addMedicineToRx(picked);
                    },
                    icon: const Icon(Icons.add_circle_outline, size: 16),
                    label: const Text('Add Medicine to Rx'),
                  ),
                  const SizedBox(height: 10),
                  ..._rxMeds.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final m = entry.value;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.panelBg(context),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.borderColor(context)),
                      ),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SizedBox(width: 190, child: Text(m.medicineName, style: const TextStyle(fontWeight: FontWeight.w700))),
                          SizedBox(
                            width: 195,
                            child: DropdownButtonFormField<String>(
                isExpanded: true,
                              value: AppConstants.potencyOptions.contains(m.potency) ? m.potency : '30C',
                              decoration: const InputDecoration(labelText: 'Potency'),
                              items: AppConstants.potencyOptions.map((opt) => DropdownMenuItem(value: opt, child: Text(opt, overflow: TextOverflow.ellipsis))).toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() {
                                    _rxMeds[idx] = m.copyWith(potency: v);
                                    _recheckRxWarnings();
                                  });
                                }
                              },
                            ),
                          ),
                          SizedBox(
                            width: 110,
                            child: DropdownButtonFormField<String>(
                isExpanded: true,
                              value: AppConstants.routeOptions.contains(m.usageRoute) ? m.usageRoute : 'Oral',
                              decoration: const InputDecoration(labelText: 'Route'),
                              items: AppConstants.routeOptions.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _rxMeds[idx] = m.copyWith(usageRoute: v));
                              },
                            ),
                          ),
                          SizedBox(
                            width: 190,
                            child: TextFormField(
                              initialValue: m.dosage,
                              decoration: const InputDecoration(labelText: 'Dosage'),
                              onChanged: (v) => _rxMeds[idx] = m.copyWith(dosage: v),
                            ),
                          ),
                          SizedBox(
                            width: 95,
                            child: TextFormField(
                              initialValue: m.durationDays,
                              decoration: const InputDecoration(labelText: 'Duration'),
                              onChanged: (v) => _rxMeds[idx] = m.copyWith(durationDays: v),
                            ),
                          ),
                          SizedBox(
                            width: 90,
                            child: TextFormField(
                              initialValue: m.price.toStringAsFixed(0),
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(labelText: 'Price ($cur)'),
                              onChanged: (v) => setState(() => _rxMeds[idx] = m.copyWith(price: double.tryParse(v) ?? 0)),
                            ),
                          ),
                          IconButton(
                            color: Colors.red.shade400,
                            onPressed: () async {
                              final confirmed = await showDeleteConfirmation(
                                context,
                                title: 'Remove Medicine?',
                                itemName: _rxMeds[idx].medicineName,
                              );
                              if (!confirmed || !mounted) return;
                              setState(() {
                                _rxMeds.removeAt(idx);
                                _recheckRxWarnings();
                              });
                            },
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    );
                  }),
                  WarningListView(warnings: _rxWarnings),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _rxNotes, maxLines: 2, decoration: const InputDecoration(labelText: 'Doctor Notes / Diet'))),
                      const SizedBox(width: 10),
                      Expanded(child: TextField(controller: _rxNextPlan, maxLines: 2, decoration: const InputDecoration(labelText: 'Next Plan'))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.panelBg(context),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.borderColor(context)),
                    ),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: 130,
                          child: TextField(
                            controller: _rxFee,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(labelText: 'Visiting Fee ($cur)'),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        SizedBox(
                          width: 130,
                          child: TextField(
                            controller: _rxDiscount,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(labelText: 'Discount ($cur)'),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        SizedBox(
                          width: 130,
                          child: DropdownButtonFormField<String>(
                isExpanded: true,
                            value: _rxPaymentStatus,
                            decoration: const InputDecoration(labelText: 'Payment'),
                            items: AppConstants.paymentStatusOptions.map((opt) => DropdownMenuItem(value: opt, child: Text(opt))).toList(),
                            onChanged: (v) => v != null ? setState(() => _rxPaymentStatus = v) : null,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppTheme.softBox(context),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppTheme.softBoxBorder(context)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('Meds: $cur${medSum.toStringAsFixed(0)} + Fee: $cur${fee.toStringAsFixed(0)}',
                                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppTheme.subText(context))),
                              Text('Total: $cur${grandTotal.toStringAsFixed(0)}',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.primaryHeading(context))),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _saveRx(p),
                        icon: const Icon(Icons.check_circle_outline, size: 18),
                        label: const Text('Save Prescription & Bill'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => setState(() {
                          _showNewRx = false;
                          _rxWarnings = [];
                        }),
                        icon: const Icon(Icons.close, size: 16),
                        label: const Text('Cancel'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Step-by-Step Prescription History (${history.prescriptions.length} Visits)',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                if (history.prescriptions.isEmpty)
                  Text('No prescriptions recorded for this patient yet.', style: TextStyle(color: AppTheme.mutedText(context)))
                else
                  ...history.prescriptions.map((rx) => Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.only(left: 14, bottom: 12),
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(color: AppTheme.primaryHeading(context), width: 4),
                            bottom: BorderSide(color: AppTheme.borderColor(context)),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                AppBadge.teal('Visit #${rx.visitNumber}'),
                                Text('Date: ${rx.visitDate}', style: const TextStyle(fontWeight: FontWeight.w700)),
                                AppBadge.outcome('Outcome: ${rx.outcomeStatus}'),
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                                  onPressed: () => setState(() {
                                    if (_editingOutcomeId == rx.id) {
                                      _editingOutcomeId = null;
                                    } else {
                                      _editingOutcomeId = rx.id;
                                      _outcomeStatus = AppConstants.outcomeStatusOptions.contains(rx.outcomeStatus)
                                          ? rx.outcomeStatus
                                          : 'Improved';
                                      _outcomeNotes.text = rx.outcomeNotes;
                                      _outcomeNextPlan.text = rx.nextPlan;
                                    }
                                  }),
                                  icon: const Icon(Icons.edit_outlined, size: 13),
                                  label: const Text('Outcome', style: TextStyle(fontSize: 12)),
                                ),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4)),
                                  onPressed: () => showInvoicePreviewDialog(
                                    context: context,
                                    patient: p,
                                    rx: rx,
                                    settings: c.settings,
                                  ),
                                  icon: const Icon(Icons.receipt_long, size: 14),
                                  label: const Text('Invoice', style: TextStyle(fontSize: 12)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text('Complaints: ${rx.chiefComplaints}', style: const TextStyle(fontSize: 13.5)),
                            const SizedBox(height: 6),
                            ...rx.medicines.map((m) => Text(
                                  '• ${m.medicineName} ${m.potency} (${m.usageRoute}) — ${m.dosage}, ${m.durationDays} — $cur${m.price.toStringAsFixed(0)}',
                                  style: const TextStyle(fontSize: 13),
                                )),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(color: AppTheme.panelBg(context), borderRadius: BorderRadius.circular(6)),
                              child: Text(
                                'Invoice: ${rx.invoiceNo} | Fee: $cur${rx.visitingFee.toStringAsFixed(0)} | Meds: $cur${rx.medicineTotal.toStringAsFixed(0)} | Total: $cur${rx.grandTotal.toStringAsFixed(0)} (${rx.paymentStatus})',
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                              ),
                            ),
                            if (rx.outcomeNotes.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              AlertBanner(level: 'info', title: 'Follow-up Outcome', message: rx.outcomeNotes),
                            ],
                            if (rx.nextPlan.isNotEmpty)
                              Text('Next Plan: ${rx.nextPlan}', style: TextStyle(fontSize: 12.5, color: AppTheme.primaryHeading(context))),
                            if (_editingOutcomeId == rx.id) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppTheme.panelBg(context),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: const Color(0xFFCBD5E1)),
                                ),
                                child: Column(
                                  children: [
                                    DropdownButtonFormField<String>(
                isExpanded: true,
                                      value: _outcomeStatus,
                                      decoration: const InputDecoration(labelText: 'Outcome Status'),
                                      items: AppConstants.outcomeStatusOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                                      onChanged: (v) => v != null ? setState(() => _outcomeStatus = v) : null,
                                    ),
                                    const SizedBox(height: 8),
                                    TextField(controller: _outcomeNotes, maxLines: 2, decoration: const InputDecoration(labelText: 'Outcome Notes')),
                                    const SizedBox(height: 8),
                                    TextField(controller: _outcomeNextPlan, decoration: const InputDecoration(labelText: 'Next Plan')),
                                    const SizedBox(height: 8),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: ElevatedButton(
                                        onPressed: () async {
                                          await c.updateOutcome(
                                            rxId: rx.id,
                                            patientId: p.id,
                                            outcomeStatus: _outcomeStatus,
                                            outcomeNotes: _outcomeNotes.text.trim(),
                                            nextPlan: _outcomeNextPlan.text.trim(),
                                          );
                                          setState(() => _editingOutcomeId = null);
                                        },
                                        child: const Text('Save Outcome'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      )),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
