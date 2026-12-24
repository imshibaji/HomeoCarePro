import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/homeo_models.dart';

/// Cross-platform PDF export and printing service (Android, iOS, Desktop, Web).
class PdfService {
  static Future<void> printMedicineSheet(MedicineDetails details, AppSettings settings) async {
    final doc = pw.Document();
    final m = details.medicine;
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(settings.clinicName,
                    style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.teal900)),
                pw.Text('${m.name} — ${m.latinName}', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                if (m.bengaliName.isNotEmpty) pw.Text('Local Name: ${m.bengaliName}'),
                pw.Text('Source: ${m.source} | Route: ${m.usageRoute}'),
              ],
            ),
          ),
          if (m.description.isNotEmpty) _section('Description', m.description),
          if (m.actionSummary.isNotEmpty) _section('Primary Action', m.actionSummary),
          if (m.usageMethod.isNotEmpty) _section('Usage Method', m.usageMethod),
          if (m.keynotes.isNotEmpty) _section('Keynotes', m.keynotes),
          if (m.diseases.isNotEmpty) _section('Indicated Conditions', m.diseases),
          if (m.aggravation.isNotEmpty) _section('Aggravation (<)', m.aggravation),
          if (m.amelioration.isNotEmpty) _section('Amelioration (>)', m.amelioration),
          if (details.dosages.isNotEmpty) ...[
            pw.SizedBox(height: 10),
            pw.Text('Dosage & Potency Guide', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 13)),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headers: ['Condition', 'Potency', 'Dosage', 'Frequency', 'Notes'],
              data: details.dosages
                  .map((d) => [d.conditionType, d.potency, d.dosageText, d.frequency, d.effectivenessNotes])
                  .toList(),
            ),
          ],
        ],
      ),
    );
    await Printing.layoutPdf(name: '${m.name}.pdf', onLayout: (_) async => doc.save());
  }

  static Future<void> printInvoice({
    required Patient patient,
    required Prescription rx,
    required AppSettings settings,
  }) async {
    final doc = pw.Document();
    final cur = settings.currencySymbol;
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(settings.clinicName,
                        style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.teal900)),
                    if (settings.doctorName.isNotEmpty) pw.Text(settings.doctorName),
                    if (settings.clinicAddress.isNotEmpty) pw.Text(settings.clinicAddress),
                    if (settings.clinicPhone.isNotEmpty || settings.clinicEmail.isNotEmpty)
                      pw.Text('${settings.clinicPhone}  ${settings.clinicEmail}'.trim()),
                    if (settings.invoiceHeaderNote.isNotEmpty)
                      pw.Text(settings.invoiceHeaderNote, style: const pw.TextStyle(fontSize: 10, color: PdfColors.blue800)),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('INVOICE', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                    pw.Text('No: ${rx.invoiceNo}'),
                    pw.Text('Date: ${rx.visitDate}'),
                    pw.SizedBox(height: 6),
                    pw.Text('Patient: ${patient.name}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text('Age/Gender: ${patient.age.isEmpty ? '-' : patient.age} / ${patient.gender}'),
                    if (patient.phone.isNotEmpty) pw.Text('Phone: ${patient.phone}'),
                  ],
                ),
              ],
            ),
            pw.Divider(thickness: 1.5, color: PdfColors.teal900),
            pw.SizedBox(height: 8),
            pw.Text('Chief Complaints: ${rx.chiefComplaints}'),
            pw.SizedBox(height: 12),
            pw.TableHelper.fromTextArray(
              headers: ['Medicine', 'Potency', 'Dosage & Duration', 'Price ($cur)'],
              data: [
                ...rx.medicines.map((m) => [
                      m.medicineName,
                      m.potency,
                      '${m.dosage} (${m.durationDays})',
                      '$cur${m.price.toStringAsFixed(0)}',
                    ]),
                ['Doctor Consultation / Visiting Fee', '-', '-', '$cur${rx.visitingFee.toStringAsFixed(0)}'],
                if (rx.discount > 0) ['Discount', '-', '-', '- $cur${rx.discount.toStringAsFixed(0)}'],
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                'Grand Total (${rx.paymentStatus}): $cur${rx.grandTotal.toStringAsFixed(0)}',
                style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColors.teal900),
              ),
            ),
            if (rx.doctorNotes.isNotEmpty) ...[
              pw.SizedBox(height: 14),
              pw.Text('Doctor Notes: ${rx.doctorNotes}'),
            ],
            if (rx.nextPlan.isNotEmpty) pw.Text('Next Plan: ${rx.nextPlan}'),
            pw.Spacer(),
            if (settings.invoiceFooterNote.isNotEmpty) ...[
              pw.Divider(color: PdfColors.grey400),
              pw.Center(child: pw.Text(settings.invoiceFooterNote, style: const pw.TextStyle(fontSize: 10))),
            ],
          ],
        ),
      ),
    );
    await Printing.layoutPdf(name: '${rx.invoiceNo}.pdf', onLayout: (_) async => doc.save());
  }

  static Future<void> printPatientTrackReport({
    required PatientHistory history,
    required AppSettings settings,
  }) async {
    final doc = pw.Document();
    final p = history.patient;
    final cur = settings.currencySymbol;
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('${settings.clinicName} — Patient Track Report',
                    style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.teal900)),
                pw.Text('Patient: ${p.name} | Age: ${p.age} | Gender: ${p.gender} | Phone: ${p.phone}'),
                if (p.medicalHistory.isNotEmpty) pw.Text('Medical History: ${p.medicalHistory}'),
              ],
            ),
          ),
          ...history.prescriptions.map((rx) => pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 12),
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400)),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Visit #${rx.visitNumber} | ${rx.visitDate} | Status: ${rx.outcomeStatus} | Total: $cur${rx.grandTotal.toStringAsFixed(0)} (${rx.paymentStatus})',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                    pw.Text('Complaints: ${rx.chiefComplaints}'),
                    pw.SizedBox(height: 4),
                    ...rx.medicines.map((m) => pw.Text('• ${m.medicineName} ${m.potency} (${m.usageRoute}) — ${m.dosage} for ${m.durationDays}')),
                    if (rx.outcomeNotes.isNotEmpty) pw.Text('Outcome Notes: ${rx.outcomeNotes}'),
                    if (rx.nextPlan.isNotEmpty) pw.Text('Next Plan: ${rx.nextPlan}'),
                  ],
                ),
              )),
        ],
      ),
    );
    await Printing.layoutPdf(name: '${p.name}-track-report.pdf', onLayout: (_) async => doc.save());
  }

  static Future<void> printPurchaseReport({
    required List<MedicinePurchase> purchases,
    required AppSettings settings,
  }) async {
    final doc = pw.Document();
    final cur = settings.currencySymbol;
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Text('${settings.clinicName} — Purchase & Stock Report',
                style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          ),
          pw.TableHelper.fromTextArray(
            headers: ['Date', 'Medicine', 'Potency', 'Qty & Unit', 'Supplier', 'Buy', 'Sell', 'Days', 'Status'],
            data: purchases
                .map((p) => [
                      p.purchaseDate,
                      p.medicineName,
                      p.potency,
                      '${p.quantity.toStringAsFixed(0)} × ${p.unitType}',
                      p.supplierName,
                      '$cur${p.purchasePrice.toStringAsFixed(0)}',
                      '$cur${p.sellingPrice.toStringAsFixed(0)}',
                      '${p.daysRunning}d',
                      p.status,
                    ])
                .toList(),
          ),
        ],
      ),
    );
    await Printing.layoutPdf(name: 'medicine-purchase-history.pdf', onLayout: (_) async => doc.save());
  }

  static pw.Widget _section(String title, String body) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 8),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
            pw.Text(body, style: const pw.TextStyle(fontSize: 11)),
          ],
        ),
      );
}
