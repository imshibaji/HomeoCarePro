import '../../config/app_theme.dart';
import 'package:flutter/material.dart';
import '../../models/homeo_models.dart';
import '../../services/pdf_service.dart';
import 'app_badges.dart';

Future<void> showInvoicePreviewDialog({
  required BuildContext context,
  required Patient patient,
  required Prescription rx,
  required AppSettings settings,
}) {
  final cur = settings.currencySymbol;
  return showDialog(
    context: context,
    builder: (ctx) => Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (settings.appLogoBase64.isNotEmpty) ...[
                    BrandLogoAvatar(logoBase64: settings.appLogoBase64, size: 52, borderRadius: 8),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          settings.clinicName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F4C5C),
                          ),
                        ),
                        if (settings.doctorName.isNotEmpty)
                          Text(settings.doctorName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        if (settings.clinicAddress.isNotEmpty)
                          Text(settings.clinicAddress, style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
                        if (settings.clinicPhone.isNotEmpty || settings.clinicEmail.isNotEmpty)
                          Text(
                            [
                              if (settings.clinicPhone.isNotEmpty) 'Phone: ${settings.clinicPhone}',
                              if (settings.clinicEmail.isNotEmpty) settings.clinicEmail,
                            ].join(' | '),
                            style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                          ),
                        if (settings.invoiceHeaderNote.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(
                              settings.invoiceHeaderNote,
                              style: const TextStyle(fontSize: 12, color: Color(0xFF0369A1)),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('INVOICE',
                          style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF0F4C5C), fontSize: 15)),
                      Text('No: ${rx.invoiceNo}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      Text('Date: ${rx.visitDate}', style: const TextStyle(fontSize: 12)),
                      const SizedBox(height: 6),
                      Text(patient.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                      Text('${patient.age.isEmpty ? '-' : patient.age} / ${patient.gender}',
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),
              const Divider(height: 24, thickness: 2, color: Color(0xFF0F4C5C)),
              Table(
                columnWidths: const {
                  0: FlexColumnWidth(2.2),
                  1: FlexColumnWidth(1.0),
                  2: FlexColumnWidth(2.0),
                  3: FlexColumnWidth(1.0),
                },
                border: TableBorder(horizontalInside: BorderSide(color: Colors.grey.shade200)),
                children: [
                  TableRow(
                    decoration: BoxDecoration(color: AppTheme.panelBg(context)),
                    children: [
                      Padding(padding: EdgeInsets.all(8), child: Text('Medicine', style: TextStyle(fontWeight: FontWeight.w700))),
                      Padding(padding: EdgeInsets.all(8), child: Text('Potency', style: TextStyle(fontWeight: FontWeight.w700))),
                      Padding(padding: EdgeInsets.all(8), child: Text('Dosage & Duration', style: TextStyle(fontWeight: FontWeight.w700))),
                      Padding(padding: EdgeInsets.all(8), child: Text('Price', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.w700))),
                    ],
                  ),
                  ...rx.medicines.map((m) => TableRow(
                        children: [
                          Padding(padding: const EdgeInsets.all(8), child: Text(m.medicineName, style: const TextStyle(fontWeight: FontWeight.w600))),
                          Padding(padding: const EdgeInsets.all(8), child: Text(m.potency)),
                          Padding(padding: const EdgeInsets.all(8), child: Text('${m.dosage} (${m.durationDays})')),
                          Padding(padding: const EdgeInsets.all(8), child: Text('$cur${m.price.toStringAsFixed(0)}', textAlign: TextAlign.right)),
                        ],
                      )),
                  TableRow(
                    children: [
                      const Padding(padding: EdgeInsets.all(8), child: Text('Doctor Consultation / Visiting Fee', style: TextStyle(fontWeight: FontWeight.w600))),
                      const SizedBox(),
                      const SizedBox(),
                      Padding(padding: const EdgeInsets.all(8), child: Text('$cur${rx.visitingFee.toStringAsFixed(0)}', textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600))),
                    ],
                  ),
                  if (rx.discount > 0)
                    TableRow(
                      children: [
                        const Padding(padding: EdgeInsets.all(8), child: Text('Discount')),
                        const SizedBox(),
                        const SizedBox(),
                        Padding(padding: const EdgeInsets.all(8), child: Text('- $cur${rx.discount.toStringAsFixed(0)}', textAlign: TextAlign.right)),
                      ],
                    ),
                ],
              ),
              Container(
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F9FB),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Grand Total — ${rx.paymentStatus}',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF0F4C5C)),
                    ),
                    Text(
                      '$cur${rx.grandTotal.toStringAsFixed(0)}',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Color(0xFF0F4C5C)),
                    ),
                  ],
                ),
              ),
              if (settings.invoiceFooterNote.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  settings.invoiceFooterNote,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                ),
              ],
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Close'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => PdfService.printInvoice(patient: patient, rx: rx, settings: settings),
                    icon: const Icon(Icons.print, size: 18),
                    label: const Text('Print / Save Invoice PDF'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
