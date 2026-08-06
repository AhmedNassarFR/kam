import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../transactions/data/models/transaction_model.dart';
import '../../domain/services/export_service.dart';

class ExportBottomSheet extends StatefulWidget {
  const ExportBottomSheet({
    super.key,
    required this.transactions,
  });

  final List<TransactionModel> transactions;

  @override
  State<ExportBottomSheet> createState() => _ExportBottomSheetState();
}

class _ExportBottomSheetState extends State<ExportBottomSheet> {
  bool _isExporting = false;

  Future<void> _handleExport(Future<void> Function() exportFn) async {
    setState(() => _isExporting = true);
    try {
      await exportFn();
    } catch (e) {
      if (mounted) {
        final localizations = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizations.exportFailed(e)),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: AppRadius.bottomSheet,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
                Text(
                  localizations.exportData,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            if (_isExporting)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Column(
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: AppSpacing.md),
                      Text(localizations.exporting),
                    ],
                  ),
                ),
              )
            else ...[
              ListTile(
                trailing: const Icon(Icons.picture_as_pdf_rounded, color: Colors.red),
                title: Text(localizations.exportPdfReport, textAlign: TextAlign.right),
                subtitle: Text(localizations.exportPdfDesc, textAlign: TextAlign.right),
                onTap: () => _handleExport(
                  () => ExportService.exportToPdf(widget.transactions),
                ),
              ),
              const Divider(),

              ListTile(
                trailing: const Icon(Icons.table_view_rounded, color: Colors.green),
                title: Text(localizations.exportExcelReport, textAlign: TextAlign.right),
                subtitle: Text(localizations.exportExcelDesc, textAlign: TextAlign.right),
                onTap: () => _handleExport(
                  () => ExportService.exportToExcel(widget.transactions),
                ),
              ),
              const Divider(),

              ListTile(
                trailing: const Icon(Icons.description_rounded, color: Colors.blue),
                title: Text(localizations.exportCSVReport, textAlign: TextAlign.right),
                subtitle: Text(localizations.exportCsvDesc, textAlign: TextAlign.right),
                onTap: () => _handleExport(
                  () => ExportService.exportToCsv(widget.transactions),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
