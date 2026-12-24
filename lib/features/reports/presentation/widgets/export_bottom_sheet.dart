import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../transactions/data/models/transaction_model.dart';
import '../../domain/services/export_service.dart';

class ExportBottomSheet extends StatefulWidget {
  const ExportBottomSheet({super.key, required this.transactions});

  final List<TransactionModel> transactions;

  @override
  State<ExportBottomSheet> createState() => _ExportBottomSheetState();
}

class _ExportBottomSheetState extends State<ExportBottomSheet> {
  bool _isExporting = false;

  Future<void> _export(Future<void> Function() run) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _isExporting = true);
    try {
      await run();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed(e))));
    }
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.kam;

    return AppSheet(
      title: l10n.exportData,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.lg),
        child: _isExporting
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl3),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: AppSpacing.md),
                    Text(l10n.exporting),
                  ],
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: Icon(
                      Icons.picture_as_pdf_outlined,
                      color: p.expense,
                    ),
                    title: Text(l10n.exportPdfReport),
                    subtitle: Text(l10n.exportPdfDesc),
                    onTap: () => _export(
                      () => ExportService.exportToPdf(widget.transactions),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.table_chart_outlined, color: p.income),
                    title: Text(l10n.exportExcelReport),
                    subtitle: Text(l10n.exportExcelDesc),
                    onTap: () => _export(
                      () => ExportService.exportToExcel(widget.transactions),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.description_outlined, color: p.accent),
                    title: Text(l10n.exportCSVReport),
                    subtitle: Text(l10n.exportCsvDesc),
                    onTap: () => _export(
                      () => ExportService.exportToCsv(widget.transactions),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
