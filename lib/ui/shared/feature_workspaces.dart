import 'package:flutter/material.dart';
import '../../config/app_constants.dart';
import '../../state/homeo_controller.dart';
import 'add_edit_medicine_workspace.dart';
import 'composition_workspace.dart';
import 'disease_workspace.dart';
import 'medicine_workspace.dart';
import 'prescription_workspace.dart';
import 'purchases_workspace.dart';
import 'repertory_workspace.dart';
import 'settings_workspace.dart';

enum LayoutVariant { mobile, desktop, web }

class FeatureWorkspaceRouter extends StatelessWidget {
  final HomeoController controller;
  final LayoutVariant variant;

  const FeatureWorkspaceRouter({
    super.key,
    required this.controller,
    required this.variant,
  });

  @override
  Widget build(BuildContext context) {
    return switch (controller.activeTab) {
      HomeoTab.diseases => DiseaseWorkspace(controller: controller, variant: variant),
      HomeoTab.search => MedicineWorkspace(controller: controller, variant: variant),
      HomeoTab.repertory => RepertoryWorkspace(controller: controller, variant: variant),
      HomeoTab.composition => CompositionWorkspace(controller: controller, variant: variant),
      HomeoTab.prescription => PrescriptionWorkspace(controller: controller, variant: variant),
      HomeoTab.purchases => PurchasesWorkspace(controller: controller, variant: variant),
      HomeoTab.addEdit => AddEditMedicineWorkspace(controller: controller, variant: variant),
      HomeoTab.settings => SettingsWorkspace(controller: controller, variant: variant),
    };
  }
}
