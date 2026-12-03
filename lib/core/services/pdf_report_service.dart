import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/app_models.dart';

class PdfReportService {
  static Future<Uint8List> buildCashReportPdf({
    required String orgName,
    required String periodLabel,
    required int totalKas,
    required int mandiriBalance,
    required int cashBalance,
    required List<TransactionItem> transactions,
  }) async {
    final doc = pw.Document();
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    final totalIn = transactions
        .where((t) => t.type == 'in' || t.type == 'dues')
        .fold<int>(0, (sum, t) => sum + t.amount);
    final totalOut = transactions
        .where((t) => t.type == 'out' || t.type == 'reimburse')
        .fold<int>(0, (sum, t) => sum + t.amount);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'LAPORAN KAS ORGANISASI - ORVIAN',
                    style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text('$orgName - Rentang: $periodLabel', style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
              pw.Text(
                'Dicetak: ${DateFormat('dd MMM yyyy HH:mm').format(DateTime.now())}',
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
              ),
            ],
          ),
          pw.Divider(height: 20),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: PdfColors.blue50,
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                _summaryCol('Total Saldo Kas', currency.format(totalKas)),
                _summaryCol('Bank Mandiri', currency.format(mandiriBalance)),
                _summaryCol('Kas Tunai', currency.format(cashBalance)),
                _summaryCol('Pemasukan', currency.format(totalIn)),
                _summaryCol('Pengeluaran', currency.format(totalOut)),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Text('Rincian Transaksi (${transactions.length})', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.blue900),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            headers: const ['ID', 'Tanggal', 'Uraian', 'Kategori', 'Akun', 'Tipe', 'Nominal'],
            data: transactions.map((tx) {
              final isCredit = tx.type == 'in' || tx.type == 'dues';
              return [
                tx.id,
                tx.date,
                tx.title,
                tx.category,
                tx.account,
                isCredit ? 'Masuk' : 'Keluar',
                '${isCredit ? '+' : '-'}${currency.format(tx.amount)}',
              ];
            }).toList(),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _summaryCol(String label, String value) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
        pw.SizedBox(height: 2),
        pw.Text(value, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
      ],
    );
  }

  static Future<void> previewOrSharePdf({
    required String orgName,
    required String periodLabel,
    required int totalKas,
    required int mandiriBalance,
    required int cashBalance,
    required List<TransactionItem> transactions,
  }) async {
    final bytes = await buildCashReportPdf(
      orgName: orgName,
      periodLabel: periodLabel,
      totalKas: totalKas,
      mandiriBalance: mandiriBalance,
      cashBalance: cashBalance,
      transactions: transactions,
    );
    await Printing.layoutPdf(
      name: 'Laporan_Kas_${orgName.replaceAll(' ', '_')}.pdf',
      onLayout: (_) async => bytes,
    );
  }
}
