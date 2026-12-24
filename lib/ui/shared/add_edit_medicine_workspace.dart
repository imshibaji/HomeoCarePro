import 'package:flutter/material.dart';
import '../../config/app_constants.dart';
import '../../config/app_theme.dart';
import '../../models/homeo_models.dart';
import '../../state/homeo_controller.dart';
import 'feature_workspaces.dart';

class AddEditMedicineWorkspace extends StatefulWidget {
  final HomeoController controller;
  final LayoutVariant variant;

  const AddEditMedicineWorkspace({
    super.key,
    required this.controller,
    required this.variant,
  });

  @override
  State<AddEditMedicineWorkspace> createState() => _AddEditMedicineWorkspaceState();
}

class _AddEditMedicineWorkspaceState extends State<AddEditMedicineWorkspace> {
  final _name = TextEditingController();
  final _bengaliName = TextEditingController();
  final _latinName = TextEditingController();
  final _source = TextEditingController(text: 'Plant');
  final _diseases = TextEditingController();
  final _keynotes = TextEditingController();
  final _aggravation = TextEditingController();
  final _amelioration = TextEditingController();
  final _actionSummary = TextEditingController();
  final _usageMethod = TextEditingController();
  final _description = TextEditingController();
  String _usageRoute = 'Oral';
  final _potency = TextEditingController(text: '30C');
  final _dosage = TextEditingController(text: '2 drops or 4 globules');
  final _frequency = TextEditingController(text: '3 times daily');

  int? _loadedId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncFromEditing();
  }

  @override
  void didUpdateWidget(covariant AddEditMedicineWorkspace oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncFromEditing();
  }

  void _syncFromEditing() {
    final editing = widget.controller.editingMedicineDetails;
    if (editing != null && editing.medicine.id != _loadedId) {
      _loadedId = editing.medicine.id;
      final m = editing.medicine;
      final d = editing.dosages.isNotEmpty ? editing.dosages.first : null;
      _name.text = m.name;
      _bengaliName.text = m.bengaliName;
      _latinName.text = m.latinName;
      _source.text = m.source;
      _diseases.text = m.diseases;
      _keynotes.text = m.keynotes;
      _aggravation.text = m.aggravation;
      _amelioration.text = m.amelioration;
      _actionSummary.text = m.actionSummary;
      _usageMethod.text = m.usageMethod;
      _description.text = m.description;
      _usageRoute = m.usageRoute.contains('External') && !m.usageRoute.contains('Both')
          ? 'External'
          : m.usageRoute.contains('Both')
              ? 'Both'
              : 'Oral';
      _potency.text = d?.potency ?? '30C';
      _dosage.text = d?.dosageText ?? '2 drops or 4 globules';
      _frequency.text = d?.frequency ?? '3 times daily';
    } else if (editing == null && _loadedId != null) {
      _clearFields();
    }
  }

  void _clearFields() {
    _loadedId = null;
    _name.clear();
    _bengaliName.clear();
    _latinName.clear();
    _source.text = 'Plant';
    _diseases.clear();
    _keynotes.clear();
    _aggravation.clear();
    _amelioration.clear();
    _actionSummary.clear();
    _usageMethod.clear();
    _description.clear();
    _usageRoute = 'Oral';
    _potency.text = '30C';
    _dosage.text = '2 drops or 4 globules';
    _frequency.text = '3 times daily';
  }

  Future<void> _submit() async {
    if (_name.text.trim().isEmpty) return;
    final editing = widget.controller.editingMedicineDetails;
    final med = Medicine(
      id: editing?.medicine.id ?? 0,
      name: _name.text.trim(),
      bengaliName: _bengaliName.text.trim(),
      latinName: _latinName.text.trim(),
      source: _source.text.trim(),
      diseases: _diseases.text.trim(),
      keynotes: _keynotes.text.trim(),
      aggravation: _aggravation.text.trim(),
      amelioration: _amelioration.text.trim(),
      actionSummary: _actionSummary.text.trim(),
      usageMethod: _usageMethod.text.trim(),
      description: _description.text.trim(),
      usageRoute: _usageRoute,
    );
    final dosage = DosageRule(
      id: 0,
      medicineId: med.id,
      conditionType: 'Acute',
      potency: _potency.text.trim(),
      dosageText: _dosage.text.trim(),
      frequency: _frequency.text.trim(),
    );
    try {
      if (editing != null) {
        await widget.controller.updateMedicine(med, dosage);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Medicine updated successfully!')));
      } else {
        await widget.controller.addMedicine(med, dosage);
        _clearFields();
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('New medicine added!')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _bengaliName.dispose();
    _latinName.dispose();
    _source.dispose();
    _diseases.dispose();
    _keynotes.dispose();
    _aggravation.dispose();
    _amelioration.dispose();
    _actionSummary.dispose();
    _usageMethod.dispose();
    _description.dispose();
    _potency.dispose();
    _dosage.dispose();
    _frequency.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.controller.editingMedicineDetails != null;
    final isMobile = widget.variant == LayoutVariant.mobile;

    return SingleChildScrollView(
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 14 : 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isEdit ? 'Edit Medicine: ${_name.text}' : 'Add New Homeopathic Medicine',
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: AppTheme.tealPrimary),
                    ),
                  ),
                  if (isEdit)
                    OutlinedButton(
                      onPressed: () {
                        widget.controller.cancelEditMedicine();
                        setState(_clearFields);
                      },
                      child: const Text('Switch to Add Mode'),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(width: isMobile ? double.infinity : 300, child: TextField(controller: _name, decoration: const InputDecoration(labelText: 'Medicine Name *'))),
                  SizedBox(width: isMobile ? double.infinity : 300, child: TextField(controller: _bengaliName, decoration: const InputDecoration(labelText: 'Common / Bengali Name'))),
                  SizedBox(width: isMobile ? double.infinity : 300, child: TextField(controller: _latinName, decoration: const InputDecoration(labelText: 'Latin / Botanical Name'))),
                  SizedBox(width: isMobile ? double.infinity : 300, child: TextField(controller: _source, decoration: const InputDecoration(labelText: 'Source (Plant/Mineral/Animal)'))),
                ],
              ),
              const SizedBox(height: 12),
              TextField(controller: _diseases, decoration: const InputDecoration(labelText: 'Indicated Diseases')),
              const SizedBox(height: 12),
              TextField(controller: _keynotes, maxLines: 2, decoration: const InputDecoration(labelText: 'Keynotes & Guiding Symptoms')),
              const SizedBox(height: 12),
              TextField(controller: _description, maxLines: 2, decoration: const InputDecoration(labelText: 'Clinical Description')),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: TextField(controller: _aggravation, decoration: const InputDecoration(labelText: 'Aggravation (<)'))),
                  const SizedBox(width: 12),
                  Expanded(child: TextField(controller: _amelioration, decoration: const InputDecoration(labelText: 'Amelioration (>)'))),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: isMobile ? double.infinity : 200,
                    child: DropdownButtonFormField<String>(
                isExpanded: true,
                      value: _usageRoute,
                      decoration: const InputDecoration(labelText: 'Usage Route'),
                      items: AppConstants.routeOptions.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                      onChanged: (v) => v != null ? setState(() => _usageRoute = v) : null,
                    ),
                  ),
                  SizedBox(width: isMobile ? double.infinity : 400, child: TextField(controller: _actionSummary, decoration: const InputDecoration(labelText: 'Primary Action'))),
                ],
              ),
              const SizedBox(height: 12),
              TextField(controller: _usageMethod, decoration: const InputDecoration(labelText: 'Usage Method (How to take or apply)')),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(width: isMobile ? double.infinity : 190, child: TextField(controller: _potency, decoration: const InputDecoration(labelText: 'Potency'))),
                  SizedBox(width: isMobile ? double.infinity : 210, child: TextField(controller: _dosage, decoration: const InputDecoration(labelText: 'Dosage'))),
                  SizedBox(width: isMobile ? double.infinity : 210, child: TextField(controller: _frequency, decoration: const InputDecoration(labelText: 'Frequency'))),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.save_outlined, size: 18),
                label: Text(isEdit ? 'Save Changes' : 'Save Medicine'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
