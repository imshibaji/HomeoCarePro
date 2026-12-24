import 'package:flutter/material.dart';
import '../../config/app_constants.dart';
import '../../config/app_theme.dart';
import '../../models/homeo_models.dart';
import '../../state/homeo_controller.dart';
import 'app_badges.dart';
import 'feature_workspaces.dart';
import 'searchable_medicine_picker.dart';

class DiseaseWorkspace extends StatefulWidget {
  final HomeoController controller;
  final LayoutVariant variant;

  const DiseaseWorkspace({
    super.key,
    required this.controller,
    required this.variant,
  });

  @override
  State<DiseaseWorkspace> createState() => _DiseaseWorkspaceState();
}

class _DiseaseWorkspaceState extends State<DiseaseWorkspace> {
  final _searchCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _bnNameCtrl = TextEditingController();
  final _symptomsCtrl = TextEditingController();
  final _causesCtrl = TextEditingController();
  final _detailsCtrl = TextEditingController();

  String _category = 'Fever & Infection';
  List<DiseaseRemedy> _remedies = [];
  List<DiseaseTest> _tests = [];
  int? _editingId;
  bool _showForm = false;
  bool _mobileShowDetail = false;

  @override
  void initState() {
    super.initState();
    _searchCtrl.text = widget.controller.diseaseQuery;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _nameCtrl.dispose();
    _bnNameCtrl.dispose();
    _symptomsCtrl.dispose();
    _causesCtrl.dispose();
    _detailsCtrl.dispose();
    super.dispose();
  }

  void _openNewForm() {
    setState(() {
      _editingId = null;
      _nameCtrl.clear();
      _bnNameCtrl.clear();
      _symptomsCtrl.clear();
      _causesCtrl.clear();
      _detailsCtrl.clear();
      _category = 'Fever & Infection';
      _remedies = [];
      _tests = [];
      _showForm = true;
    });
  }

  void _openEditForm(DiseaseGuide d) {
    setState(() {
      _editingId = d.id;
      _nameCtrl.text = d.name;
      _bnNameCtrl.text = d.bengaliName;
      _category = d.category.isEmpty ? 'Fever & Infection' : d.category;
      _symptomsCtrl.text = d.symptoms;
      _causesCtrl.text = d.causes;
      _detailsCtrl.text = d.details;
      _remedies = List.from(d.remedies);
      _tests = List.from(d.tests);
      _showForm = true;
    });
  }

  void _addRemedyRow() {
    final meds = widget.controller.allMedicines;
    if (meds.isEmpty) return;
    setState(() {
      _remedies.add(DiseaseRemedy(
        medicineName: meds.first.name,
        potency: '30C',
        route: meds.first.usageRoute.contains('External') ? 'External' : 'Oral',
        whenToUse: '',
        usageNote: '4 globules 3 times daily',
      ));
    });
  }

  Future<void> _saveDisease() async {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the disease name.')),
      );
      return;
    }
    if (_editingId != null) {
      await widget.controller.updateDisease(DiseaseGuide(
        id: _editingId!,
        name: _nameCtrl.text.trim(),
        bengaliName: _bnNameCtrl.text.trim(),
        category: _category,
        symptoms: _symptomsCtrl.text.trim(),
        causes: _causesCtrl.text.trim(),
        details: _detailsCtrl.text.trim(),
        remedies: List.from(_remedies),
        tests: List.from(_tests),
      ));
    } else {
      await widget.controller.saveDisease(
        name: _nameCtrl.text.trim(),
        bengaliName: _bnNameCtrl.text.trim(),
        category: _category,
        symptoms: _symptomsCtrl.text.trim(),
        causes: _causesCtrl.text.trim(),
        details: _detailsCtrl.text.trim(),
        remedies: List.from(_remedies),
        tests: List.from(_tests),
      );
    }
    setState(() {
      _showForm = false;
      _editingId = null;
      _mobileShowDetail = true;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Disease guide saved successfully!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final isMobile = widget.variant == LayoutVariant.mobile;

    if (_showForm) {
      return _buildFormView(c, isMobile: isMobile);
    }

    if (isMobile) {
      if (_mobileShowDetail && c.selectedDisease != null) {
        return _buildDetailPanel(c, c.selectedDisease!, isMobile: true);
      }
      return _buildListPanel(c, isMobile: true);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 760) {
          if (_mobileShowDetail && c.selectedDisease != null) {
            return _buildDetailPanel(c, c.selectedDisease!, isMobile: true);
          }
          return _buildListPanel(c, isMobile: true);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: 360, child: _buildListPanel(c, isMobile: false)),
            const SizedBox(width: 16),
            Expanded(
              child: c.selectedDisease == null
                  ? Card(
                      child: Center(
                        child: Text(
                          'Select a disease to view symptoms, causes & medicines.',
                          style: TextStyle(color: AppTheme.mutedText(context)),
                        ),
                      ),
                    )
                  : _buildDetailPanel(c, c.selectedDisease!, isMobile: false),
            ),
          ],
        );
      },
    );
  }

  Widget _buildListPanel(HomeoController c, {required bool isMobile}) {
    final categories = c.repository.getDiseaseCategories();
    final selId = c.selectedDisease?.id;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Diseases & Remedies (${c.diseases.length})',
                        style: TextStyle(
                          fontSize: isMobile ? 16 : 17,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryHeading(context),
                        ),
                      ),
                      Text(
                        'অসুখ অনুযায়ী লক্ষণ, কারণ ও ওষুধ',
                        style: TextStyle(fontSize: 11.5, color: AppTheme.mutedText(context)),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    minimumSize: const Size(0, 34),
                  ),
                  onPressed: _openNewForm,
                  icon: const Icon(Icons.add_rounded, size: 17),
                  label: const Text('New'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search disease, symptom, medicine or test...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          c.searchDiseases('');
                        },
                      )
                    : null,
              ),
              onChanged: c.searchDiseases,
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: categories.map((cat) {
                  final active = c.diseaseCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(cat, style: const TextStyle(fontSize: 11.5)),
                      selected: active,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => c.filterDiseaseCategory(cat),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: c.diseases.isEmpty
                  ? Center(
                      child: Text(
                        'No diseases found matching your search.',
                        style: TextStyle(color: AppTheme.mutedText(context)),
                      ),
                    )
                  : ListView.builder(
                      itemCount: c.diseases.length,
                      itemBuilder: (_, idx) {
                        final d = c.diseases[idx];
                        final isSel = !isMobile && d.id == selId;
                        return InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () {
                            c.selectDisease(d);
                            if (isMobile) setState(() => _mobileShowDetail = true);
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSel ? AppTheme.softBox(context) : AppTheme.cardSurface(context),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSel ? AppTheme.primaryHeading(context) : AppTheme.borderColor(context),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        d.name,
                                        style: TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.bodyText(context),
                                        ),
                                      ),
                                    ),
                                    AppBadge.green('${d.remedies.length} Meds', fontSize: 10),
                                    if (d.tests.isNotEmpty) ...[
                                      const SizedBox(width: 4),
                                      AppBadge.amber('${d.tests.length} Tests', fontSize: 10),
                                    ],
                                  ],
                                ),
                                if (d.bengaliName.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    d.bengaliName,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.primaryHeading(context),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 5),
                                Text(
                                  d.symptoms,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 12, color: AppTheme.mutedText(context), height: 1.35),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    AppBadge.teal(d.category, fontSize: 10),
                                    const Spacer(),
                                    Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppTheme.mutedText(context)),
                                  ],
                                ),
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

  Widget _buildDetailPanel(HomeoController c, DiseaseGuide d, {required bool isMobile}) {
    return Column(
      children: [
        if (isMobile)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                TextButton.icon(
                  onPressed: () => setState(() => _mobileShowDetail = false),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('Back to Diseases'),
                ),
              ],
            ),
          ),
        Expanded(
          child: Card(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isMobile ? 14 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              d.name,
                              style: TextStyle(
                                fontSize: isMobile ? 20 : 23,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.primaryHeading(context),
                              ),
                            ),
                            if (d.bengaliName.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                d.bengaliName,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.subText(context),
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            AppBadge.teal(d.category, fontSize: 11),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => _openEditForm(d),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.softBox(context),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppTheme.softBoxBorder(context)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.edit_outlined, size: 14, color: AppTheme.primaryHeading(context)),
                              const SizedBox(width: 4),
                              Text(
                                'Edit',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primaryHeading(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: 'Delete Disease',
                        color: Colors.red.shade400,
                        icon: const Icon(Icons.delete_outline_rounded, size: 20),
                        onPressed: () async {
                          final ok = await showDeleteConfirmation(
                            context,
                            title: 'Delete Disease?',
                            itemName: d.name,
                          );
                          if (!ok || !mounted) return;
                          await c.deleteDisease(d.id);
                          setState(() => _mobileShowDetail = false);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _infoBlock(context, Icons.healing_outlined, 'Symptoms (উপসর্গ)', d.symptoms),
                  const SizedBox(height: 10),
                  _infoBlock(context, Icons.help_outline_rounded, 'Causes (কারণ)', d.causes),
                  if (d.details.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _infoBlock(context, Icons.info_outline_rounded, 'Care & Precautions (সতর্কতা)', d.details),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    'Recommended Medicines (${d.remedies.length})',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryHeading(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (d.remedies.isEmpty)
                    Text(
                      'No medicines attached yet. Tap Edit to attach remedies.',
                      style: TextStyle(color: AppTheme.mutedText(context), fontSize: 13),
                    )
                  else
                    ...d.remedies.map((r) => Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.panelBg(context),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppTheme.borderColor(context)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      r.medicineName,
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.bodyText(context),
                                      ),
                                    ),
                                  ),
                                  AppBadge.amber(r.potency, fontSize: 10.5),
                                  const SizedBox(width: 6),
                                  AppBadge.route(r.route, fontSize: 10),
                                ],
                              ),
                              if (r.whenToUse.isNotEmpty) ...[
                                const SizedBox(height: 5),
                                Text(
                                  'When to use: ${r.whenToUse}',
                                  style: TextStyle(fontSize: 12.5, color: AppTheme.subText(context), height: 1.35),
                                ),
                              ],
                              if (r.usageNote.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'How to use: ${r.usageNote}',
                                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppTheme.primaryHeading(context)),
                                ),
                              ],
                              const SizedBox(height: 6),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    minimumSize: const Size(0, 30),
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () => c.openMedicineByName(r.medicineName),
                                  icon: const Icon(Icons.menu_book_outlined, size: 14),
                                  label: const Text('Full Details', style: TextStyle(fontSize: 12)),
                                ),
                              ),
                            ],
                          ),
                        )),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Icon(Icons.biotech_outlined, size: 19, color: AppTheme.primaryHeading(context)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Recommended Tests & Diagnosis (${d.tests.length})',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryHeading(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'প্রয়োজনীয় মেডিকেল টেস্ট ও চেকআপ (ডাক্তারের পরামর্শ অনুযায়ী)',
                    style: TextStyle(fontSize: 11.5, color: AppTheme.mutedText(context)),
                  ),
                  const SizedBox(height: 8),
                  if (d.tests.isEmpty)
                    Text(
                      'No diagnostic tests attached yet. Tap Edit to add tests.',
                      style: TextStyle(color: AppTheme.mutedText(context), fontSize: 13),
                    )
                  else
                    ...d.tests.map((t) => Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.panelBg(context),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppTheme.borderColor(context)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      t.testName,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.bodyText(context),
                                      ),
                                    ),
                                  ),
                                  t.urgency == 'Essential'
                                      ? AppBadge.red(t.urgency, fontSize: 10)
                                      : t.urgency == 'Recommended'
                                          ? AppBadge.amber(t.urgency, fontSize: 10)
                                          : AppBadge.teal(t.urgency, fontSize: 10),
                                ],
                              ),
                              if (t.bengaliName.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  t.bengaliName,
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primaryHeading(context)),
                                ),
                              ],
                              if (t.purpose.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  t.purpose,
                                  style: TextStyle(fontSize: 12.5, color: AppTheme.subText(context), height: 1.35),
                                ),
                              ],
                              const SizedBox(height: 5),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  AppBadge.teal(t.category, fontSize: 9.5),
                                  if (t.preparation.isNotEmpty)
                                    Text(
                                      'Prep: ${t.preparation}',
                                      style: TextStyle(fontSize: 11.5, color: AppTheme.mutedText(context)),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        )),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoBlock(BuildContext context, IconData icon, String title, String content) {
    if (content.trim().isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.softBox(context),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.softBoxBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppTheme.primaryHeading(context)),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryHeading(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            content,
            style: TextStyle(fontSize: 13, color: AppTheme.bodyText(context), height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _buildFormView(HomeoController c, {required bool isMobile}) {
    final cats = AppConstants.diseaseCategoryOptions.where((e) => e != 'All').toList();
    if (!cats.contains(_category)) cats.add(_category);

    return Card(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 14 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _editingId != null ? 'Edit Disease Guide' : 'Add New Disease Guide',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryHeading(context),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => setState(() => _showForm = false),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Disease Name (English) *')),
            const SizedBox(height: 10),
            TextField(controller: _bnNameCtrl, decoration: const InputDecoration(labelText: 'Disease Name (Bengali / বাংলা)')),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              isExpanded: true,
              value: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: cats.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
              onChanged: (v) => v != null ? setState(() => _category = v) : null,
            ),
            const SizedBox(height: 10),
            TextField(controller: _symptomsCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Symptoms (উপসর্গ)')),
            const SizedBox(height: 10),
            TextField(controller: _causesCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Causes (কারণ)')),
            const SizedBox(height: 10),
            TextField(controller: _detailsCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Care & Precautions (বিস্তারিত ও সতর্কতা)')),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Attached Medicines (${_remedies.length})',
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: AppTheme.primaryHeading(context)),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _addRemedyRow,
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('Attach Med'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ..._remedies.asMap().entries.map((entry) {
              final idx = entry.key;
              final item = entry.value;
              final matchedMed = c.allMedicines.where((m) => m.name == item.medicineName).toList();
              final currentMedId = matchedMed.isNotEmpty ? matchedMed.first.id : null;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.panelBg(context),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.borderColor(context)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                            ),
                            onPressed: () async {
                              final med = await showSearchableMedicinePicker(
                                context: context,
                                medicines: c.allMedicines,
                                selectedId: currentMedId,
                                isMobile: isMobile,
                              );
                              if (med == null || !mounted) return;
                              setState(() {
                                _remedies[idx] = DiseaseRemedy(
                                  medicineName: med.name,
                                  potency: item.potency,
                                  route: med.usageRoute.contains('External') ? 'External' : 'Oral',
                                  whenToUse: item.whenToUse,
                                  usageNote: item.usageNote,
                                );
                              });
                            },
                            icon: const Icon(Icons.medication_outlined, size: 17),
                            label: Text(
                              item.medicineName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        IconButton(
                          color: Colors.red.shade400,
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            final ok = await showDeleteConfirmation(
                              context,
                              title: 'Remove Medicine?',
                              itemName: item.medicineName,
                            );
                            if (!ok || !mounted) return;
                            setState(() => _remedies.removeAt(idx));
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: AppConstants.potencyOptions.contains(item.potency)
                                ? item.potency
                                : AppConstants.potencyOptions.first,
                            decoration: const InputDecoration(labelText: 'Potency'),
                            items: AppConstants.potencyOptions.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                            onChanged: (v) {
                              if (v == null) return;
                              setState(() {
                                _remedies[idx] = DiseaseRemedy(
                                  medicineName: item.medicineName,
                                  potency: v,
                                  route: item.route,
                                  whenToUse: item.whenToUse,
                                  usageNote: item.usageNote,
                                );
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: AppConstants.routeOptions.contains(item.route) ? item.route : 'Oral',
                            decoration: const InputDecoration(labelText: 'Route'),
                            items: AppConstants.routeOptions.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                            onChanged: (v) {
                              if (v == null) return;
                              setState(() {
                                _remedies[idx] = DiseaseRemedy(
                                  medicineName: item.medicineName,
                                  potency: item.potency,
                                  route: v,
                                  whenToUse: item.whenToUse,
                                  usageNote: item.usageNote,
                                );
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      initialValue: item.whenToUse,
                      decoration: const InputDecoration(labelText: 'When to Use'),
                      onChanged: (v) => _remedies[idx] = DiseaseRemedy(
                        medicineName: item.medicineName,
                        potency: item.potency,
                        route: item.route,
                        whenToUse: v,
                        usageNote: _remedies[idx].usageNote,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      initialValue: item.usageNote,
                      decoration: const InputDecoration(labelText: 'How to Use / Dosage'),
                      onChanged: (v) => _remedies[idx] = DiseaseRemedy(
                        medicineName: item.medicineName,
                        potency: item.potency,
                        route: item.route,
                        whenToUse: _remedies[idx].whenToUse,
                        usageNote: v,
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Diagnostic Tests (${_tests.length})',
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: AppTheme.primaryHeading(context)),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => setState(() => _tests.add(const DiseaseTest(testName: '', urgency: 'Recommended'))),
                  icon: const Icon(Icons.biotech_outlined, size: 16),
                  label: const Text('Add Test'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ..._tests.asMap().entries.map((entry) {
              final idx = entry.key;
              final item = entry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.panelBg(context),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.borderColor(context)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            initialValue: item.testName,
                            decoration: const InputDecoration(labelText: 'Test Name (e.g. CBC, HbA1c, ECG)'),
                            onChanged: (v) => _tests[idx] = DiseaseTest(
                              testName: v,
                              bengaliName: _tests[idx].bengaliName,
                              category: _tests[idx].category,
                              urgency: _tests[idx].urgency,
                              purpose: _tests[idx].purpose,
                              preparation: _tests[idx].preparation,
                            ),
                          ),
                        ),
                        IconButton(
                          color: Colors.red.shade400,
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            final ok = await showDeleteConfirmation(
                              context,
                              title: 'Remove Test?',
                              itemName: item.testName.isEmpty ? 'this test' : item.testName,
                            );
                            if (!ok || !mounted) return;
                            setState(() => _tests.removeAt(idx));
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      value: const ['Essential', 'Recommended', 'If Persistent'].contains(item.urgency)
                          ? item.urgency
                          : 'Recommended',
                      decoration: const InputDecoration(labelText: 'Priority / Urgency'),
                      items: const ['Essential', 'Recommended', 'If Persistent']
                          .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                          .toList(),
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() => _tests[idx] = DiseaseTest(
                              testName: _tests[idx].testName,
                              bengaliName: _tests[idx].bengaliName,
                              category: _tests[idx].category,
                              urgency: v,
                              purpose: _tests[idx].purpose,
                              preparation: _tests[idx].preparation,
                            ));
                      },
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      initialValue: item.purpose,
                      decoration: const InputDecoration(labelText: 'Purpose / Why Needed'),
                      onChanged: (v) => _tests[idx] = DiseaseTest(
                        testName: _tests[idx].testName,
                        bengaliName: _tests[idx].bengaliName,
                        category: _tests[idx].category,
                        urgency: _tests[idx].urgency,
                        purpose: v,
                        preparation: _tests[idx].preparation,
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: _saveDisease,
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: const Text('Save Disease'),
                ),
                OutlinedButton(
                  onPressed: () => setState(() => _showForm = false),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
