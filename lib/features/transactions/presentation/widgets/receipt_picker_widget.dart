import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// Attaches a receipt photo from the camera or the gallery.
class ReceiptPickerWidget extends StatefulWidget {
  const ReceiptPickerWidget({
    super.key,
    this.initialImagePath,
    required this.onChanged,
  });

  final String? initialImagePath;
  final ValueChanged<String?> onChanged;

  @override
  State<ReceiptPickerWidget> createState() => _ReceiptPickerWidgetState();
}

class _ReceiptPickerWidgetState extends State<ReceiptPickerWidget> {
  final ImagePicker _picker = ImagePicker();
  late String? _imagePath = widget.initialImagePath;

  @override
  void didUpdateWidget(ReceiptPickerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The form fills this in once the edited transaction has loaded.
    if (widget.initialImagePath != oldWidget.initialImagePath) {
      _imagePath = widget.initialImagePath;
    }
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1000,
        maxHeight: 1000,
        imageQuality: 85,
      );
      if (file == null || !mounted) return;
      setState(() => _imagePath = file.path);
      widget.onChanged(file.path);
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  void _clear() {
    setState(() => _imagePath = null);
    widget.onChanged(null);
  }

  Future<void> _chooseSource() async {
    final l10n = AppLocalizations.of(context)!;
    final source = await showAppSheet<ImageSource>(
      context,
      builder: (context) => AppSheet(
        title: l10n.addReceiptTitle,
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text(l10n.camera),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(l10n.gallery),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );
    if (source != null) await _pick(source);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.kam;
    final path = _imagePath;

    if (path == null) {
      return AppCard(
        onTap: _chooseSource,
        child: Row(
          children: [
            Icon(Icons.add_a_photo_outlined, color: p.textSecondary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                l10n.addReceiptHint,
                style: AppTextStyles.titleMedium.copyWith(
                  color: p.textSecondary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: AppRadius.card,
      child: SizedBox(
        height: 140,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.file(
              File(path),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => ColoredBox(
                color: p.surface2,
                child: Icon(Icons.receipt_long_rounded, color: p.textMuted),
              ),
            ),
            PositionedDirectional(
              top: AppSpacing.sm,
              end: AppSpacing.sm,
              child: Material(
                color: const Color(0x99000000),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _clear,
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
