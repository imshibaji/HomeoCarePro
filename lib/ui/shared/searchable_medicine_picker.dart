import '../../config/app_theme.dart';
import 'package:flutter/material.dart';
import '../../models/homeo_models.dart';

/// Opens a fast searchable picker for medicines (works cleanly as bottom sheet on Mobile
/// and centered dialog on Desktop/Web).
Future<Medicine?> showSearchableMedicinePicker({
  required BuildContext context,
  required List<Medicine> medicines,
  int? selectedId,
  bool isMobile = false,
  String title = 'Select Medicine',
}) {
  if (isMobile) {
    return showModalBottomSheet<Medicine>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardSurface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.5,
        maxChildSize: 0.94,
        builder: (ctx, scrollCtrl) => _PickerBody(
          medicines: medicines,
          selectedId: selectedId,
          title: title,
          scrollController: scrollCtrl,
        ),
      ),
    );
  }

  return showDialog<Medicine>(
    context: context,
    builder: (_) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 560),
        child: _PickerBody(
          medicines: medicines,
          selectedId: selectedId,
          title: title,
        ),
      ),
    ),
  );
}

class _PickerBody extends StatefulWidget {
  final List<Medicine> medicines;
  final int? selectedId;
  final String title;
  final ScrollController? scrollController;

  const _PickerBody({
    required this.medicines,
    required this.selectedId,
    required this.title,
    this.scrollController,
  });

  @override
  State<_PickerBody> createState() => _PickerBodyState();
}

class _PickerBodyState extends State<_PickerBody> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = widget.medicines.where((m) {
      if (q.isEmpty) return true;
      return m.name.toLowerCase().contains(q) ||
          m.bengaliName.toLowerCase().contains(q) ||
          m.diseases.toLowerCase().contains(q);
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Search by English name, Bengali name, or disease...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('No medicines found'))
                : ListView.separated(
                    controller: widget.scrollController,
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, idx) {
                      final m = filtered[idx];
                      final isSel = m.id == widget.selectedId;
                      return ListTile(
                        selected: isSel,
                        selectedTileColor: const Color(0xFFF0F9FB),
                        title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          '${m.bengaliName}${m.diseases.isNotEmpty ? ' • ${m.diseases}' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: isSel ? const Icon(Icons.check_circle, color: Color(0xFF0F4C5C)) : null,
                        onTap: () => Navigator.of(context).pop(m),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
