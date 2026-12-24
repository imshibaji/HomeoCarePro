import 'package:flutter/material.dart';
import '../../config/app_constants.dart';
import '../../config/app_theme.dart';
import '../../models/homeo_models.dart';
import '../../services/pdf_service.dart';
import '../../state/homeo_controller.dart';
import 'app_badges.dart';
import 'feature_workspaces.dart';
import 'searchable_medicine_picker.dart';

class PurchasesWorkspace extends StatefulWidget {
  final HomeoController controller;
  final LayoutVariant variant;

  const PurchasesWorkspace({
    super.key,
    required this.controller,
    required this.variant,
  });

  @override
  State<PurchasesWorkspace> createState() => _PurchasesWorkspaceState();
}

class _PurchasesWorkspaceState extends State<PurchasesWorkspace> {
  int? _selectedMedId;
  final _medNameCtrl = TextEditingController();
  String _potency = '30C';
  final _dateCtrl = TextEditingController(text: DateTime.now().toIso8601String().substring(0, 10));
  String _unitType = AppConstants.unitTypeOptions.first;
  final _qtyCtrl = TextEditingController(text: '1');
  final _supplierCtrl = TextEditingController();
  final _buyPriceCtrl = TextEditingController();
  final _sellPriceCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _medNameCtrl.dispose();
    _dateCtrl.dispose();
    _qtyCtrl.dispose();
    _supplierCtrl.dispose();
    _buyPriceCtrl.dispose();
    _sellPriceCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _savePurchase() async {
    final name = _medNameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or enter a medicine name.')),
      );
      return;
    }
    await widget.controller.addPurchase(MedicinePurchase(
      id: 0,
      medicineId: _selectedMedId,
      medicineName: name,
      potency: _potency,
      purchaseDate: _dateCtrl.text.trim(),
      supplierName: _supplierCtrl.text.trim(),
      unitType: _unitType,
      quantity: double.tryParse(_qtyCtrl.text) ?? 1,
      purchasePrice: double.tryParse(_buyPriceCtrl.text) ?? 0,
      sellingPrice: double.tryParse(_sellPriceCtrl.text) ?? 0,
      notes: _notesCtrl.text.trim(),
    ));
    _supplierCtrl.clear();
    _buyPriceCtrl.clear();
    _sellPriceCtrl.clear();
    _notesCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Purchase entry saved!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final cur = c.settings.currencySymbol;
    final isMobile = widget.variant == LayoutVariant.mobile;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 14 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'New Medicine Purchase & Stock Entry',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.tealPrimary),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      SizedBox(
                        width: isMobile ? double.infinity : 260,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final med = await showSearchableMedicinePicker(
                              context: context,
                              medicines: c.allMedicines,
                              selectedId: _selectedMedId,
                              isMobile: isMobile,
                            );
                            if (med != null) {
                              setState(() {
                                _selectedMedId = med.id;
                                _medNameCtrl.text = med.name;
                              });
                            }
                          },
                          icon: const Icon(Icons.search, size: 17),
                          label: const Text('Pick from Database'),
                        ),
                      ),
                      SizedBox(
                        width: isMobile ? double.infinity : 260,
                        child: TextField(controller: _medNameCtrl, decoration: const InputDecoration(labelText: 'Medicine Name *')),
                      ),
                      SizedBox(
                        width: isMobile ? double.infinity : 190,
                        child: DropdownButtonFormField<String>(
                isExpanded: true,
                          value: _potency,
                          decoration: const InputDecoration(labelText: 'Potency'),
                          items: AppConstants.potencyOptions.map((p) => DropdownMenuItem(value: p, child: Text(p, overflow: TextOverflow.ellipsis))).toList(),
                          onChanged: (v) => v != null ? setState(() => _potency = v) : null,
                        ),
                      ),
                      SizedBox(
                        width: isMobile ? double.infinity : 170,
                        child: TextField(controller: _dateCtrl, decoration: const InputDecoration(labelText: 'Purchase Date')),
                      ),
                      SizedBox(
                        width: isMobile ? double.infinity : 210,
                        child: DropdownButtonFormField<String>(
                isExpanded: true,
                          value: _unitType,
                          decoration: const InputDecoration(labelText: 'Unit / Pack'),
                          items: AppConstants.unitTypeOptions.map((u) => DropdownMenuItem(value: u, child: Text(u, overflow: TextOverflow.ellipsis))).toList(),
                          onChanged: (v) => v != null ? setState(() => _unitType = v) : null,
                        ),
                      ),
                      SizedBox(
                        width: isMobile ? 140 : 120,
                        child: TextField(controller: _qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity')),
                      ),
                      SizedBox(
                        width: isMobile ? double.infinity : 220,
                        child: TextField(controller: _supplierCtrl, decoration: const InputDecoration(labelText: 'Supplier / Manufacturer')),
                      ),
                      SizedBox(
                        width: isMobile ? 160 : 150,
                        child: TextField(controller: _buyPriceCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Buy Price ($cur)')),
                      ),
                      SizedBox(
                        width: isMobile ? 160 : 150,
                        child: TextField(controller: _sellPriceCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Sell Price ($cur)')),
                      ),
                      SizedBox(
                        width: isMobile ? double.infinity : 280,
                        child: TextField(controller: _notesCtrl, decoration: const InputDecoration(labelText: 'Batch No / Notes')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: _savePurchase,
                    icon: const Icon(Icons.add_circle_outline, size: 18),
                    label: const Text('Save Purchase Entry'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 14 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      Text('Purchase & Stock History (${c.purchases.length})',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: isMobile ? 180 : 240,
                            child: TextField(
                              decoration: const InputDecoration(hintText: 'Search stock...', prefixIcon: Icon(Icons.search, size: 18)),
                              onChanged: c.searchPurchases,
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: () => PdfService.printPurchaseReport(purchases: c.purchases, settings: c.settings),
                            icon: const Icon(Icons.print, size: 16),
                            label: const Text('PDF'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (c.purchases.isEmpty)
                    const Text('No purchase entries recorded yet.', style: TextStyle(color: AppTheme.textMuted))
                  else
                    ...c.purchases.map((p) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppTheme.borderLight),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 6,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(p.medicineName, style: const TextStyle(fontWeight: FontWeight.w700)),
                                      const SizedBox(width: 8),
                                      AppBadge.teal(p.potency),
                                    ],
                                  ),
                                  Text(
                                    '${p.purchaseDate} • ${p.quantity.toStringAsFixed(0)} × ${p.unitType} • Supplier: ${p.supplierName.isEmpty ? '-' : p.supplierName}',
                                    style: TextStyle(fontSize: 12.5, color: AppTheme.mutedText(context)),
                                  ),
                                  Text(
                                    'Buy: $cur${p.purchasePrice.toStringAsFixed(0)} | Sell: $cur${p.sellingPrice.toStringAsFixed(0)} | Running: ${p.daysRunning} days',
                                    style: const TextStyle(fontSize: 12.5),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  p.isFinished ? AppBadge.red('Finished') : AppBadge.green('In Stock'),
                                  if (!p.isFinished) ...[
                                    const SizedBox(width: 8),
                                    OutlinedButton(
                                      onPressed: () => c.markPurchaseFinished(
                                        p.id,
                                        DateTime.now().toIso8601String().substring(0, 10),
                                      ),
                                      child: const Text('Mark Finished'),
                                    ),
                                  ],
                                  IconButton(
                                    color: Colors.red.shade400,
                                    onPressed: () async {
                                      final confirmed = await showDeleteConfirmation(
                                        context,
                                        title: 'Delete Stock Entry?',
                                        itemName: p.medicineName,
                                      );
                                      if (!confirmed || !mounted) return;
                                      await c.deletePurchase(p.id);
                                    },
                                    icon: const Icon(Icons.delete_outline, size: 19),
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
        ],
      ),
    );
  }
}
