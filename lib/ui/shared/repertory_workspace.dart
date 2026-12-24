import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/homeo_models.dart';
import '../../state/homeo_controller.dart';
import 'app_badges.dart';
import 'feature_workspaces.dart';

class RepertoryWorkspace extends StatefulWidget {
  final HomeoController controller;
  final LayoutVariant variant;

  const RepertoryWorkspace({
    super.key,
    required this.controller,
    required this.variant,
  });

  @override
  State<RepertoryWorkspace> createState() => _RepertoryWorkspaceState();
}

class _RepertoryWorkspaceState extends State<RepertoryWorkspace> {
  // 0 = Remedies, 1 = Possible Diseases, 2 = Recommended Tests
  int _resultTab = 0;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final isMobile = widget.variant == LayoutVariant.mobile;
    final chapters = c.repository.getSymptomChapters();

    final header = Card(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 14 : 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Symptom Repertorization & Diagnosis',
                    style: TextStyle(
                      fontSize: isMobile ? 16 : 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryHeading(context),
                    ),
                  ),
                ),
                if (c.selectedSymptomIds.isNotEmpty)
                  TextButton.icon(
                    onPressed: c.clearSelectedSymptoms,
                    icon: const Icon(Icons.clear_all, size: 17),
                    label: Text('Clear (${c.selectedSymptomIds.length})'),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Select patient symptoms to get ranked Homeopathic remedies, possible diseases, and recommended diagnostic tests.',
              style: TextStyle(fontSize: 13, color: AppTheme.mutedText(context)),
            ),
            const SizedBox(height: 10),
            TextField(
              decoration: const InputDecoration(
                hintText: 'Filter symptoms (e.g., fever, headache, gas, joint, itching)...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: c.searchSymptoms,
            ),
            if (chapters.length > 1) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: chapters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, idx) {
                    final ch = chapters[idx];
                    final selected = c.symptomChapter == ch;
                    return ChoiceChip(
                      label: Text(ch, style: const TextStyle(fontSize: 12)),
                      selected: selected,
                      onSelected: (_) => c.filterSymptomChapter(ch),
                      visualDensity: VisualDensity.compact,
                      selectedColor: AppTheme.tealPrimary.withOpacity(0.18),
                      side: BorderSide(
                        color: selected ? AppTheme.tealPrimary : AppTheme.borderColor(context),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );

    final symptomList = Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Symptoms (${c.symptoms.length})',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryHeading(context),
                    ),
                  ),
                ),
                if (c.selectedSymptomIds.isNotEmpty)
                  AppBadge.teal('${c.selectedSymptomIds.length} selected', fontSize: 11),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: c.symptoms.isEmpty
                ? Center(
                    child: Text(
                      'No symptoms match your filter.',
                      style: TextStyle(color: AppTheme.mutedText(context)),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: c.symptoms.length,
                    itemBuilder: (_, idx) {
                      final s = c.symptoms[idx];
                      final checked = c.selectedSymptomIds.contains(s.id);
                      return CheckboxListTile(
                        value: checked,
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: AppTheme.tealPrimary,
                        tileColor: checked ? AppTheme.softBox(context) : null,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        onChanged: (_) => c.toggleSymptom(s.id),
                        title: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppBadge.teal(s.chapter, fontSize: 10),
                            const SizedBox(height: 4),
                            Text(
                              s.symptomBn,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.bodyText(context),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Text(
                          s.symptomEn,
                          style: TextStyle(fontSize: 12, color: AppTheme.mutedText(context)),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );

    final resultsPanel = Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Clinical Aid (Selected: ${c.selectedSymptomIds.length})',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryHeading(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _resultTabChip(
                    context,
                    index: 0,
                    icon: Icons.medication_outlined,
                    label: 'Remedies (${c.repertoryResults.length})',
                  ),
                  const SizedBox(width: 8),
                  _resultTabChip(
                    context,
                    index: 1,
                    icon: Icons.coronavirus_outlined,
                    label: 'Diseases (${c.repertoryDiagnoses.length})',
                  ),
                  const SizedBox(width: 8),
                  _resultTabChip(
                    context,
                    index: 2,
                    icon: Icons.biotech_outlined,
                    label: 'Tests (${c.repertoryTests.length})',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: c.selectedSymptomIds.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Select one or more symptoms to view ranked Homeopathic remedies, possible diseases, and recommended diagnostic tests.',
                          style: TextStyle(color: AppTheme.mutedText(context)),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : _buildActiveResultList(context, c),
            ),
          ],
        ),
      ),
    );

    if (isMobile) {
      return DefaultTabController(
        length: 2,
        child: Column(
          children: [
            header,
            const SizedBox(height: 8),
            TabBar(
              tabs: [
                const Tab(text: 'Select Symptoms'),
                Tab(
                  text: c.selectedSymptomIds.isEmpty
                      ? 'Clinical Aid'
                      : 'Aid (${c.repertoryResults.length}R·${c.repertoryDiagnoses.length}D)',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: TabBarView(children: [symptomList, resultsPanel]),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        header,
        const SizedBox(height: 14),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 720) {
                return Column(
                  children: [
                    Expanded(flex: 5, child: symptomList),
                    const SizedBox(height: 12),
                    Expanded(flex: 5, child: resultsPanel),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(flex: 5, child: symptomList),
                  const SizedBox(width: 14),
                  Expanded(flex: 6, child: resultsPanel),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _resultTabChip(
    BuildContext context, {
    required int index,
    required IconData icon,
    required String label,
  }) {
    final selected = _resultTab == index;
    return ChoiceChip(
      avatar: Icon(
        icon,
        size: 16,
        color: selected ? AppTheme.tealPrimary : AppTheme.mutedText(context),
      ),
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      selected: selected,
      onSelected: (_) => setState(() => _resultTab = index),
      selectedColor: AppTheme.tealPrimary.withOpacity(0.16),
      side: BorderSide(
        color: selected ? AppTheme.tealPrimary : AppTheme.borderColor(context),
      ),
    );
  }

  Widget _buildActiveResultList(BuildContext context, HomeoController c) {
    if (_resultTab == 0) {
      return _buildRemediesList(context, c);
    } else if (_resultTab == 1) {
      return _buildDiseasesList(context, c);
    } else {
      return _buildTestsList(context, c);
    }
  }

  Widget _buildRemediesList(BuildContext context, HomeoController c) {
    if (c.repertoryResults.isEmpty) {
      return Center(
        child: Text(
          'No remedies mapped directly to the selected symptom combination.',
          style: TextStyle(color: AppTheme.mutedText(context)),
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      itemCount: c.repertoryResults.length,
      itemBuilder: (_, idx) {
        final r = c.repertoryResults[idx];
        return Container(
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
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${r.medicine.name} (${r.medicine.bengaliName})',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryHeading(context),
                    ),
                  ),
                  AppBadge.green('Match: ${r.matchedCount}/${c.selectedSymptomIds.length}'),
                  AppBadge.amber('Score: ${r.totalScore}'),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Matched: ${r.matchedSymptoms}',
                style: TextStyle(fontSize: 12.5, color: AppTheme.bodyText(context)),
              ),
              if (r.dosages.isNotEmpty) ...[
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.softBox(context),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppTheme.softBoxBorder(context)),
                  ),
                  child: Text(
                    'Suggested Dosage: ${r.dosages.first.potency} — ${r.dosages.first.dosageText} (${r.dosages.first.frequency})',
                    style: TextStyle(fontSize: 12.5, color: AppTheme.bodyText(context)),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => c.jumpToMedicineDetails(r.medicine.id),
                icon: const Icon(Icons.menu_book_outlined, size: 15),
                label: const Text('View Details'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDiseasesList(BuildContext context, HomeoController c) {
    if (c.repertoryDiagnoses.isEmpty) {
      return Center(
        child: Text(
          'No matching diseases found for the selected symptoms.',
          style: TextStyle(color: AppTheme.mutedText(context)),
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      itemCount: c.repertoryDiagnoses.length,
      itemBuilder: (_, idx) {
        final m = c.repertoryDiagnoses[idx];
        final d = m.disease;
        return Container(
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
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    d.name,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryHeading(context),
                    ),
                  ),
                  AppBadge.teal(d.category, fontSize: 10.5),
                  AppBadge.green('Score: ${m.matchScore}', fontSize: 10.5),
                  if (d.tests.isNotEmpty)
                    AppBadge.amber('${d.tests.length} Tests', fontSize: 10.5),
                ],
              ),
              if (d.bengaliName.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  d.bengaliName,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.subText(context),
                  ),
                ),
              ],
              if (m.matchedReasons.isNotEmpty) ...[
                const SizedBox(height: 6),
                for (final reason in m.matchedReasons)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      '• $reason',
                      style: TextStyle(fontSize: 12, color: AppTheme.mutedText(context)),
                    ),
                  ),
              ],
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => c.jumpToDiseaseDetails(d.id),
                    icon: const Icon(Icons.open_in_new, size: 15),
                    label: const Text('View Disease & Tests'),
                  ),
                  if (d.tests.isNotEmpty)
                    TextButton.icon(
                      onPressed: () => setState(() => _resultTab = 2),
                      icon: const Icon(Icons.biotech_outlined, size: 15),
                      label: const Text('See All Tests'),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTestsList(BuildContext context, HomeoController c) {
    if (c.repertoryTests.isEmpty) {
      return Center(
        child: Text(
          'No diagnostic tests linked to the currently matched diseases.',
          style: TextStyle(color: AppTheme.mutedText(context)),
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      itemCount: c.repertoryTests.length,
      itemBuilder: (_, idx) {
        final rec = c.repertoryTests[idx];
        final t = rec.test;
        final urgencyLow = t.urgency.toLowerCase();
        Widget urgencyBadge;
        if (urgencyLow == 'essential') {
          urgencyBadge = AppBadge.red('Essential', fontSize: 10.5);
        } else if (urgencyLow == 'recommended') {
          urgencyBadge = AppBadge.amber('Recommended', fontSize: 10.5);
        } else {
          urgencyBadge = AppBadge.teal(
            t.urgency.isEmpty ? 'If Persistent' : t.urgency,
            fontSize: 10.5,
          );
        }

        return Container(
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
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    t.testName,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryHeading(context),
                    ),
                  ),
                  urgencyBadge,
                  if (t.category.isNotEmpty) AppBadge.teal(t.category, fontSize: 10),
                ],
              ),
              if (t.bengaliName.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  t.bengaliName,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.subText(context),
                  ),
                ),
              ],
              if (t.purpose.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  'Purpose: ${t.purpose}',
                  style: TextStyle(fontSize: 12.5, color: AppTheme.bodyText(context)),
                ),
              ],
              if (t.preparation.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  'Prep: ${t.preparation}',
                  style: TextStyle(fontSize: 12, color: AppTheme.mutedText(context)),
                ),
              ],
              if (rec.relatedDiseases.isNotEmpty) ...[
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.softBox(context),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppTheme.softBoxBorder(context)),
                  ),
                  child: Text(
                    'Suggested for: ${rec.relatedDiseases.join(', ')}',
                    style: TextStyle(fontSize: 11.5, color: AppTheme.subText(context)),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
