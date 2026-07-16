import 'dart:convert';
import 'dart:io';
import 'package:excel/excel.dart';
import 'package:csv/csv.dart';
import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../transactions/data/models/transaction_model.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/utils/date_formatter.dart';

abstract final class ExportService {
  /// Font download URL for Cairo Arabic font.
  static const _cairoFontUrl =
      'https://github.com/google/fonts/raw/main/ofl/cairo/Cairo-Regular.ttf';

  /// Helper to fetch and cache Arabic Cairo font for PDF generation.
  static Future<pw.Font> _loadArabicFont() async {
    try {
      final cacheDir = await getTemporaryDirectory();
      final fontFile = File('${cacheDir.path}/Cairo-Regular.ttf');

      if (await fontFile.exists()) {
        final bytes = await fontFile.readAsBytes();
        return pw.Font.ttf(bytes.buffer.asByteData());
      }

      // Download font via HttpClient
      final client = HttpClient();
      final request = await client.getUrl(Uri.parse(_cairoFontUrl));
      final response = await request.close();

      if (response.statusCode == 200) {
        final bytes = await consolidateHttpClientResponseBytes(response);
        await fontFile.writeAsBytes(bytes);
        return pw.Font.ttf(bytes.buffer.asByteData());
      }
    } catch (e) {
      // Fallback log
      debugPrint('Failed to download Cairo font: $e. Falling back to Helvetica.');
    }
    return pw.Font.helvetica();
  }

  /// Export transactions to CSV and share.
  static Future<void> exportToCsv(List<TransactionModel> transactions) async {
    final List<List<dynamic>> rows = [
      ['Date', 'Title', 'Description', 'Amount', 'Type', 'Category'],
    ];

    for (final tx in transactions) {
      rows.add([
        tx.date.toIso8601String(),
        tx.title,
        tx.description ?? '',
        tx.amount,
        tx.kind == TransactionKind.expense ? 'Expense' : 'Income',
        tx.categoryName ?? '',
      ]);
    }

    final csvString = const ListToCsvConverter().convert(rows);
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/kam_transactions_export.csv');
    await file.writeAsString(csvString, encoding: utf8);

    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'تقرير معاملات تطبيق كام Financial Report',
    );
  }

  /// Export transactions to Excel (.xlsx) and share.
  static Future<void> exportToExcel(List<TransactionModel> transactions) async {
    final excel = Excel.createExcel();
    final Sheet sheetObject = excel['Sheet1'];

    // Headers
    sheetObject.appendRow([
      'التاريخ (Date)',
      'العنوان (Title)',
      'الوصف (Description)',
      'القيمة (Amount)',
      'النوع (Type)',
      'التصنيف (Category)',
    ]);

    for (final tx in transactions) {
      sheetObject.appendRow([
        tx.date.toString(),
        tx.title,
        tx.description ?? '',
        tx.amount,
        tx.kind == TransactionKind.expense ? 'مصروف (Expense)' : 'دخل (Income)',
        tx.categoryName ?? '',
      ]);
    }

    final directory = await getTemporaryDirectory();
    final filePath = '${directory.path}/kam_financial_report.xlsx';
    final fileBytes = excel.save();

    if (fileBytes != null) {
      final file = File(filePath);
      await file.writeAsBytes(fileBytes);
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'تقرير معاملات تطبيق كام Financial Report',
      );
    }
  }

  /// Export transactions to PDF and print/preview.
  static Future<void> exportToPdf(List<TransactionModel> transactions) async {
    final pdf = pw.Document();
    final arabicFont = await _loadArabicFont();

    // Summary calculations
    double income = 0.0;
    double expense = 0.0;
    for (final tx in transactions) {
      if (tx.kind == TransactionKind.expense) {
        expense += tx.amount;
      } else {
        income += tx.amount;
      }
    }
    final balance = income - expense;

    pdf.addPage(
      pw.MultiPage(
        theme: pw.ThemeData.withFont(
          base: arabicFont,
        ),
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            // Header Title
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Kam App Financial Report',
                    style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text(
                    'تطبيق كام - تقرير مالي',
                    style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 15),

            // Summary Info cards
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                _buildPdfSummaryCard('Total Income (الدخل)', income, PdfColors.green),
                _buildPdfSummaryCard('Total Expense (المصروفات)', expense, PdfColors.red),
                _buildPdfSummaryCard('Balance (الرصيد)', balance, PdfColors.blue),
              ],
            ),
            pw.SizedBox(height: 25),

            // Transactions Table
            pw.TableHelper.fromTextArray(
              headers: ['Date', 'Title', 'Category', 'Type', 'Amount'],
              data: transactions.map((tx) {
                return [
                  DateFormatter.formatDate(tx.date, locale: 'en'),
                  tx.title,
                  tx.categoryName ?? 'Other',
                  tx.kind == TransactionKind.expense ? 'Expense' : 'Income',
                  '${tx.amount.toStringAsFixed(2)} EGP',
                ];
              }).toList(),
            ),
          ];
        },
      ),
    );

    // Show PDF preview / print layout
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'kam_report.pdf',
    );
  }

  static pw.Widget _buildPdfSummaryCard(String title, double value, PdfColor color) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: color, width: 1.5),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title, style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 5),
          pw.Text(
            '${value.toStringAsFixed(2)} EGP',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}
