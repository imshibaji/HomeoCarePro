import 'package:flutter/material.dart';
import '../../config/app_constants.dart';
import '../../config/app_theme.dart';
import '../../models/homeo_models.dart';
import '../../state/homeo_controller.dart';
import 'app_badges.dart';
import 'feature_workspaces.dart';
import 'searchable_medicine_picker.dart';

class CompositionWorkspace extends StatefulWidget {
  final HomeoController controller;
  final LayoutVariant variant;

  const CompositionWorkspace({
    super.key,
    required this.controller,
    required this.variant,
  });

  @override
  State<CompositionWorkspace> createState() => _CompositionWorkspaceState();
}

class _CompositionWorkspaceState extends State<CompositionWorkspace> {
  final _titleCtrl = TextEditingController();
  final _conditionCtrl = TextEditingController();
  final _instructionsCtrl = TextEditingController(
    text: 'Take 10 drops in half a cup of water 3 times daily.',
  );

  List<CompositionIngredient> _items = [];
  List<CompositionWarning> _warnings = [];
  int? _editingId;
  bool _showForm = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _conditionCtrl.dispose();
    _instructionsCtrl.dispose();
    super.dispose();
  }

  void _recheck() {
    _warnings = widget.controller.checkComposition(
      _items.map((e) => (medicineId: e.medicineId, potency: e.potency)).toList(),
    );
  }

  void _addIngredient() {
    final meds = widget.controller.allMedicines;
    if (meds.isEmpty) return;
    setState(() {
      _items.add(CompositionIngredient(
        medicineId: meds.first.id,
        medicineName: meds.first.name,
        potency: '30C',
        ratio: '1 Part (10 ml)',
      ));
      _recheck();
    });
  }

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty || _items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title and add at least 1 remedy.')),
      );
      return;
    }
    if (_editingId != null) {
      await widget.controller.updateComposition(Composition(
        id: _editingId!,
        title: _titleCtrl.text.trim(),
        targetCondition: _conditionCtrl.text.trim(),
        ingredients: List.from(_items),
        instructions: _instructionsCtrl.text.trim(),
        warnings: List.from(_warnings),
        createdAt: DateTime.now().toIso8601String(),
      ));
    } else {
      await widget.controller.saveComposition(
        title: _titleCtrl.text.trim(),
        targetCondition: _conditionCtrl.text.trim(),
        ingredients: List.from(_items),
        instructions: _instructionsCtrl.text.trim(),
        warnings: List.from(_warnings),
      );
    }
    setState(() {
      _editingId = null;
      _showForm = false;
      _titleCtrl.clear();
      _conditionCtrl.clear();
      _items = [];
      _warnings = [];
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Composition saved successfully!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = widget.variant == LayoutVariant.mobile;
    final c = widget.controller;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_showForm) ...[
          Card(
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 14 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _editingId != null ? 'Edit Remedy Composition' : 'Create Remedy Composition',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.primaryHeading(context)),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        icon: const Icon(Icons.close_rounded, size: 20),
                        onPressed: () => setState(() {
                          _showForm = false;
                          _editingId = null;
                          _titleCtrl.clear();
                          _conditionCtrl.clear();
                          _items = [];
                          _warnings = [];
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (isMobile) ...[
                    TextField(
                      controller: _titleCtrl,
                      decoration: const InputDecoration(labelText: 'Composition Title'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _conditionCtrl,
                      decoration: const InputDecoration(labelText: 'Target Condition'),
                    ),
                  ] else
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _titleCtrl,
                            decoration: const InputDecoration(labelText: 'Composition Title (e.g., Gastric Support Mix)'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _conditionCtrl,
                            decoration: const InputDecoration(labelText: 'Target Condition (e.g., Chronic Acidity)'),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _addIngredient,
                    icon: const Icon(Icons.add_circle_outline, size: 18),
                    label: const Text('Add Remedy'),
                  ),
                  const SizedBox(height: 12),
                  ..._items.asMap().entries.map((entry) {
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
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SizedBox(
                            width: isMobile ? double.infinity : 260,
                            child: OutlinedButton(
                              onPressed: () async {
                                final picked = await showSearchableMedicinePicker(
                                  context: context,
                                  medicines: c.allMedicines,
                                  selectedId: item.medicineId,
                                  isMobile: isMobile,
                                );
                                if (picked != null) {
                                  setState(() {
                                    _items[idx] = item.copyWith(medicineId: picked.id, medicineName: picked.name);
                                    _recheck();
                                  });
                                }
                              },
                              child: Row(
                                children: [
                                  Expanded(child: Text(item.medicineName, overflow: TextOverflow.ellipsis)),
                                  const Icon(Icons.arrow_drop_down),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(
                            width: isMobile ? 190 : 210,
                            child: DropdownButtonFormField<String>(
                isExpanded: true,
                              value: AppConstants.potencyOptions.contains(item.potency)
                                  ? item.potency
                                  : AppConstants.potencyOptions[3],
                              decoration: const InputDecoration(labelText: 'Potency'),
                              items: AppConstants.potencyOptions
                                  .map((p) => DropdownMenuItem(value: p, child: Text(p, overflow: TextOverflow.ellipsis)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() {
                                    _items[idx] = item.copyWith(potency: v);
                                    _recheck();
                                  });
                                }
                              },
                            ),
                          ),
                          SizedBox(
                            width: isMobile ? 150 : 180,
                            child: TextFormField(
                              initialValue: item.ratio,
                              decoration: const InputDecoration(labelText: 'Ratio / Qty'),
                              onChanged: (v) => _items[idx] = item.copyWith(ratio: v),
                            ),
                          ),
                          IconButton(
                            color: Colors.red.shade400,
                            onPressed: () async {
                              final confirmed = await showDeleteConfirmation(
                                context,
                                title: 'Remove Remedy?',
                                itemName: _items[idx].medicineName,
                              );
                              if (!confirmed || !mounted) return;
                              setState(() {
                                _items.removeAt(idx);
                                _recheck();
                              });
                            },
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    );
                  }),
                  if (_warnings.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    const Text('Interaction & Compatibility Check:', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    WarningListView(warnings: _warnings),
                  ],
                  const SizedBox(height: 10),
                  TextField(
                    controller: _instructionsCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Dosage & Instructions'),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _save,
                        icon: const Icon(Icons.check_circle_outline, size: 18),
                        label: Text(_editingId != null ? 'Update Composition' : 'Save Composition'),
                      ),
                      if (_editingId != null)
                        OutlinedButton(
                          onPressed: () => setState(() {
                            _editingId = null;
                            _titleCtrl.clear();
                            _conditionCtrl.clear();
                            _items = [];
                            _warnings = [];
                          }),
                          child: const Text('Cancel'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ],
          Card(
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 14 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Saved Compositions (${c.savedCompositions.length})',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.primaryHeading(context)),
                        ),
                      ),
                      if (!_showForm)
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            minimumSize: const Size(0, 36),
                          ),
                          onPressed: () => setState(() {
                            _showForm = true;
                            _editingId = null;
                            _titleCtrl.clear();
                            _conditionCtrl.clear();
                            _items = [];
                            _warnings = [];
                          }),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('New'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...c.savedCompositions.map((comp) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppTheme.borderColor(context)),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text(comp.title, style: const TextStyle(fontWeight: FontWeight.w700))),
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, size: 18),
                                  onPressed: () => setState(() {
                                    _showForm = true;
                                    _editingId = comp.id;
                                    _titleCtrl.text = comp.title;
                                    _conditionCtrl.text = comp.targetCondition;
                                    _instructionsCtrl.text = comp.instructions;
                                    _items = List.from(comp.ingredients);
                                    _warnings = List.from(comp.warnings);
                                  }),
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete_outline, size: 18, color: Colors.red.shade400),
                                  onPressed: () async {
                                    final confirmed = await showDeleteConfirmation(
                                      context,
                                      title: 'Delete Composition?',
                                      itemName: comp.title,
                                    );
                                    if (!confirmed || !mounted) return;
                                    await c.deleteComposition(comp.id);
                                  },
                                ),
                              ],
                            ),
                            Text('Condition: ${comp.targetCondition}', style: TextStyle(color: AppTheme.primaryHeading(context), fontSize: 13)),
                            const SizedBox(height: 4),
                            Text(
                              'Ingredients: ${comp.ingredients.map((i) => '${i.medicineName} (${i.potency} - ${i.ratio})').join(', ')}',
                              style: const TextStyle(fontSize: 13),
                            ),
                            if (comp.instructions.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text('Instructions: ${comp.instructions}', style: TextStyle(fontSize: 12, color: AppTheme.mutedText(context))),
                            ],
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
