import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/homeo_models.dart';
import '../../services/pdf_service.dart';
import '../../state/homeo_controller.dart';
import 'app_badges.dart';
import 'feature_workspaces.dart';

class MedicineWorkspace extends StatefulWidget {
  final HomeoController controller;
  final LayoutVariant variant;

  const MedicineWorkspace({
    super.key,
    required this.controller,
    required this.variant,
  });

  @override
  State<MedicineWorkspace> createState() => _MedicineWorkspaceState();
}

class _MedicineWorkspaceState extends State<MedicineWorkspace> {
  final _searchCtrl = TextEditingController();
  bool _mobileShowDetail = false;

  @override
  void initState() {
    super.initState();
    _searchCtrl.text = widget.controller.medQuery;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final details = c.selectedMedDetails;

    if (widget.variant == LayoutVariant.mobile) {
      if (_mobileShowDetail && details != null) {
        return Column(
          children: [
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => setState(() => _mobileShowDetail = false),
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('Back to Remedies'),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Export PDF',
                  onPressed: () => PdfService.printMedicineSheet(details, c.settings),
                  icon: const Icon(Icons.print_rounded),
                ),
              ],
            ),
            Expanded(child: SingleChildScrollView(child: _buildDetailCard(details, isMobile: true))),
          ],
        );
      }

      return Column(
        children: [
          TextField(
            controller: _searchCtrl,
            decoration: const InputDecoration(
              hintText: 'Search medicine, disease, keynotes...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
            onChanged: c.searchMedicines,
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final entry in [('ALL', 'All Routes'), ('Oral', 'Oral'), ('External', 'External'), ('Both', 'Oral + External')])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(entry.$2),
                      selected: c.routeFilter == entry.$1,
                      onSelected: (_) => c.setRouteFilter(entry.$1),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: c.medicines.length,
              itemBuilder: (_, idx) {
                final m = c.medicines[idx];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      title: Row(
                        children: [
                          Expanded(child: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w700))),
                          AppBadge.route(m.usageRoute),
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (m.bengaliName.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Text(m.bengaliName, style: const TextStyle(color: AppTheme.mobilePrimary, fontWeight: FontWeight.w600)),
                            ),
                          if (m.diseases.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(m.diseases, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                            ),
                        ],
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        c.selectMedicine(m.id);
                        setState(() => _mobileShowDetail = true);
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    }

    // WEB PORTAL: Card Grid Header + Split Detail
    if (widget.variant == LayoutVariant.web) {
      return Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final searchField = TextField(
                    controller: _searchCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Search Materia Medica by remedy name, Bengali name, disease, or keynote...',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                    onChanged: c.searchMedicines,
                  );
                  final routeDropdown = DropdownButtonHideUnderline(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppTheme.borderColor(context)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: DropdownButton<String>(
                        value: c.routeFilter,
                        items: const [
                          DropdownMenuItem(value: 'ALL', child: Text('All Routes')),
                          DropdownMenuItem(value: 'Oral', child: Text('Oral Only')),
                          DropdownMenuItem(value: 'External', child: Text('External Only')),
                          DropdownMenuItem(value: 'Both', child: Text('Both')),
                        ],
                        onChanged: (v) => v != null ? c.setRouteFilter(v) : null,
                      ),
                    ),
                  );
                  final exportBtn = details == null
                      ? const SizedBox.shrink()
                      : OutlinedButton.icon(
                          onPressed: () => PdfService.printMedicineSheet(details, c.settings),
                          icon: const Icon(Icons.print_outlined, size: 17),
                          label: const Text('Export PDF'),
                        );

                  if (constraints.maxWidth < 640) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        searchField,
                        const SizedBox(height: 8),
                        Wrap(spacing: 8, runSpacing: 8, children: [routeDropdown, exportBtn]),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: searchField),
                      const SizedBox(width: 12),
                      routeDropdown,
                      const SizedBox(width: 10),
                      exportBtn,
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 760) {
                  return Column(
                    children: [
                      SizedBox(height: 240, child: _buildMedicineListCard(c)),
                      const SizedBox(height: 12),
                      Expanded(
                        child: SingleChildScrollView(
                          child: details == null
                              ? const Card(child: Padding(padding: EdgeInsets.all(24), child: Text('Select a remedy to view details.')))
                              : _buildDetailCard(details, isMobile: true),
                        ),
                      ),
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: constraints.maxWidth < 960 ? 300 : 390, child: _buildMedicineListCard(c)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: SingleChildScrollView(
                        child: details == null
                            ? const Card(child: Padding(padding: EdgeInsets.all(24), child: Text('Select a remedy to view details.')))
                            : _buildDetailCard(details, isMobile: false),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      );
    }

    // DESKTOP STUDIO: Classic Search Bar + Dense 340px Sidebar List + Full Clinical Sheet
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final searchField = TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(
                hintText: 'Search by medicine name, disease, or keynotes...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: c.searchMedicines,
            );
            final routeDropdown = DropdownButtonFormField<String>(
              isExpanded: true,
              value: c.routeFilter,
              decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
              items: const [
                DropdownMenuItem(value: 'ALL', child: Text('All Routes (Oral & Ext)', overflow: TextOverflow.ellipsis)),
                DropdownMenuItem(value: 'Oral', child: Text('Oral Only')),
                DropdownMenuItem(value: 'External', child: Text('External Only')),
                DropdownMenuItem(value: 'Both', child: Text('Both (Oral & Ext)')),
              ],
              onChanged: (v) => v != null ? c.setRouteFilter(v) : null,
            );
            final exportBtn = OutlinedButton.icon(
              onPressed: details == null ? null : () => PdfService.printMedicineSheet(details, c.settings),
              icon: const Icon(Icons.print, size: 17),
              label: const Text('Export PDF'),
            );

            if (constraints.maxWidth < 620) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  searchField,
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(width: 210, child: routeDropdown),
                      exportBtn,
                    ],
                  ),
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: searchField),
                const SizedBox(width: 10),
                SizedBox(width: 220, child: routeDropdown),
                const SizedBox(width: 10),
                exportBtn,
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 720) {
                return Column(
                  children: [
                    SizedBox(height: 240, child: _buildMedicineListCard(c)),
                    const SizedBox(height: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        child: details == null
                            ? const Card(child: Padding(padding: EdgeInsets.all(24), child: Text('Select a medicine from the list.')))
                            : _buildDetailCard(details, isMobile: true),
                      ),
                    ),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: constraints.maxWidth < 900 ? 280 : 340, child: _buildMedicineListCard(c)),
                  const SizedBox(width: 18),
                  Expanded(
                    child: SingleChildScrollView(
                      child: details == null
                          ? const Card(child: Padding(padding: EdgeInsets.all(24), child: Text('Select a medicine from the list on the left.')))
                          : _buildDetailCard(details, isMobile: false),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMedicineListCard(HomeoController c) {
    final selId = c.selectedMedDetails?.medicine.id;
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Text(
              'Medicines (${c.medicines.length})',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: c.medicines.length,
              itemBuilder: (_, idx) {
                final m = c.medicines[idx];
                final isSel = m.id == selId;
                return InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => c.selectMedicine(m.id),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 7),
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: isSel ? AppTheme.softBox(context) : AppTheme.cardSurface(context),
                      borderRadius: BorderRadius.circular(8),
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
                              child: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                            ),
                            AppBadge.route(m.usageRoute),
                          ],
                        ),
                        if (m.bengaliName.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(m.bengaliName, style: TextStyle(fontSize: 12.5, color: AppTheme.primaryHeading(context))),
                          ),
                        if (m.diseases.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(
                              m.diseases,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 11.5, color: AppTheme.mutedText(context)),
                            ),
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
    );
  }

  Widget _buildDetailCard(MedicineDetails details, {required bool isMobile}) {
    final m = details.medicine;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 20),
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
                        m.name,
                        style: TextStyle(
                          fontSize: isMobile ? 20 : 24,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryHeading(context),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${m.bengaliName}${m.latinName.isNotEmpty ? ' — ${m.latinName}' : ''}',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.subText(context),
                        ),
                      ),
                      const SizedBox(height: 8),
                      AppBadge.teal(m.source, fontSize: 11),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => widget.controller.startEditMedicine(details),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.softBox(context),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.softBoxBorder(context), width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.edit_outlined, size: 14, color: AppTheme.primaryHeading(context)),
                        const SizedBox(width: 5),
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
              ],
            ),
            if (m.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(m.description, style: TextStyle(fontSize: 14, color: AppTheme.bodyText(context), height: 1.45)),
            ],
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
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
                      AppBadge.route(m.usageRoute, fontSize: 11),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('Action & Route of Administration',
                            style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primaryHeading(context))),
                      ),
                    ],
                  ),
                  if (m.actionSummary.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text('Primary Action: ${m.actionSummary}', style: TextStyle(fontSize: 13.5, color: AppTheme.bodyText(context), height: 1.4)),
                  ],
                  if (m.usageMethod.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text('How to Use: ${m.usageMethod}', style: TextStyle(fontSize: 13.5, color: AppTheme.subText(context), height: 1.4)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (m.keynotes.isNotEmpty) ...[
              const Text('Keynotes:', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(m.keynotes, style: const TextStyle(fontSize: 13.5)),
              const SizedBox(height: 12),
            ],
            if (m.diseases.isNotEmpty) ...[
              const Text('Indicated Conditions:', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(m.diseases, style: const TextStyle(fontSize: 13.5)),
              const SizedBox(height: 12),
            ],
            if (isMobile) ...[
              AlertBanner(level: 'danger', title: 'Aggravation (<)', message: m.aggravation),
              AlertBanner(level: 'info', title: 'Amelioration (>)', message: m.amelioration),
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: AlertBanner(level: 'danger', title: 'Aggravation (<)', message: m.aggravation)),
                  const SizedBox(width: 10),
                  Expanded(child: AlertBanner(level: 'info', title: 'Amelioration (>)', message: m.amelioration)),
                ],
              ),
            if (details.dosages.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Text('Dosage & Potency Guide', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(AppTheme.panelBg(context)),
                  columns: const [
                    DataColumn(label: Text('Condition')),
                    DataColumn(label: Text('Potency')),
                    DataColumn(label: Text('Dosage')),
                    DataColumn(label: Text('Frequency')),
                    DataColumn(label: Text('Clinical Notes')),
                  ],
                  rows: details.dosages
                      .map((d) => DataRow(cells: [
                            DataCell(AppBadge.amber(d.conditionType)),
                            DataCell(Text(d.potency, style: const TextStyle(fontWeight: FontWeight.w700))),
                            DataCell(Text(d.dosageText)),
                            DataCell(Text(d.frequency)),
                            DataCell(ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 260),
                              child: Text(d.effectivenessNotes, style: const TextStyle(fontSize: 12.5)),
                            )),
                          ]))
                      .toList(),
                ),
              ),
            ],
            if (details.relationships.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Remedy Relationships', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ...details.relationships.map((r) => AlertBanner(
                    level: r.relationType == 'inimical'
                        ? 'danger'
                        : r.relationType == 'antidote'
                            ? 'warning'
                            : 'info',
                    title: '${r.relatedName} (${r.relationType})',
                    message: r.note,
                  )),
            ],
          ],
        ),
      ),
    );
  }
}
