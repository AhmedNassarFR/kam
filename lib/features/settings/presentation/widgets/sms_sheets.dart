import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/services/sms_transaction_parser.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// Type a sender name. Pops with the name.
class AddSenderSheet extends StatefulWidget {
  const AddSenderSheet({super.key});

  @override
  State<AddSenderSheet> createState() => _AddSenderSheetState();
}

class _AddSenderSheetState extends State<AddSenderSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isNotEmpty) Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onSave = _controller.text.trim().isEmpty ? null : _submit;

    return AppSheet(
      title: l10n.smsAddSender,
      hasConfirm: true,
      onConfirm: onSave,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              controller: _controller,
              label: l10n.smsSenderName,
              hint: 'CIB, NBE, QNB, InstaPay',
              autofocus: true,
              textDirection: TextDirection.ltr,
              textCapitalization: TextCapitalization.none,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(label: l10n.smsAddSender, onPressed: onSave),
          ],
        ),
      ),
    );
  }
}

/// Senders found in the phone's inbox. Pops with the one tapped.
class PhoneSendersSheet extends StatelessWidget {
  const PhoneSendersSheet({
    super.key,
    required this.senders,
    required this.added,
  });

  final List<String> senders;
  final List<String> added;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.kam;
    final addedLower = {for (final s in added) s.toLowerCase()};

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.7,
      child: AppSheet(
        title: l10n.smsFromPhone,
        child: ListView.builder(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          itemCount: senders.length,
          itemBuilder: (context, index) {
            final sender = senders[index];
            final isAdded = addedLower.contains(sender.toLowerCase());
            return ListTile(
              title: Text(sender, textDirection: TextDirection.ltr),
              trailing: Icon(
                isAdded ? Icons.check_rounded : Icons.add_rounded,
                color: isAdded ? p.income : p.textSecondary,
              ),
              enabled: !isAdded,
              onTap: () => Navigator.pop(context, sender),
            );
          },
        ),
      ),
    );
  }
}

/// Paste a bank message and say whether it is spending or income. Saving
/// unlocks once the amount in the text is known; if it can't be read, the
/// user types it. Pops with the example.
class AddExampleSheet extends StatefulWidget {
  const AddExampleSheet({super.key});

  @override
  State<AddExampleSheet> createState() => _AddExampleSheetState();
}

class _AddExampleSheetState extends State<AddExampleSheet> {
  final _bodyController = TextEditingController();
  final _amountController = TextEditingController();
  TransactionKind _kind = TransactionKind.expense;

  @override
  void dispose() {
    _bodyController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || !mounted) return;
    setState(() => _bodyController.text = text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.kam;
    final body = _bodyController.text.trim();

    final read = body.isEmpty
        ? null
        : SmsTransactionParser.buildExample(body, _kind);
    final typed = double.tryParse(_amountController.text);
    final needsAmount = body.isNotEmpty && read == null;
    final example =
        read ??
        (needsAmount && typed != null
            ? SmsTransactionParser.buildExample(body, _kind, amount: typed)
            : null);
    final onSave = example == null
        ? null
        : () => Navigator.pop(context, example);

    return AppSheet(
      title: l10n.smsAddExample,
      hasConfirm: true,
      onConfirm: onSave,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSegmented<TransactionKind>(
              segments: {
                TransactionKind.expense: l10n.smsSpending,
                TransactionKind.income: l10n.income,
              },
              selected: _kind,
              onChanged: (kind) => setState(() => _kind = kind),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _bodyController,
              label: l10n.smsExampleMessage,
              hint: l10n.smsExampleHint,
              maxLines: 5,
              autofocus: true,
              textCapitalization: TextCapitalization.none,
              onChanged: (_) => setState(() {}),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _paste,
                icon: const Icon(Icons.content_paste_rounded, size: 18),
                label: Text(l10n.smsPaste),
              ),
            ),
            if (read != null)
              _AmountCheck(
                icon: Icons.check_circle_rounded,
                color: p.income,
                text: l10n.smsAmountRead(_format(read.amount)),
              ),
            if (needsAmount) ...[
              _AmountCheck(
                icon: Icons.info_outline_rounded,
                color: p.textSecondary,
                text: l10n.smsAmountNotFound,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _amountController,
                label: l10n.amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textDirection: TextDirection.ltr,
                onChanged: (_) => setState(() {}),
              ),
              if (typed != null && example == null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: _AmountCheck(
                    icon: Icons.error_outline_rounded,
                    color: p.expense,
                    text: l10n.smsAmountNotInText,
                  ),
                ),
            ],
            const SizedBox(height: AppSpacing.lg),
            AppButton(label: l10n.save, onPressed: onSave),
          ],
        ),
      ),
    );
  }

  String _format(double amount) =>
      amount == amount.roundToDouble() ? amount.toInt().toString() : '$amount';
}

class _AmountCheck extends StatelessWidget {
  const _AmountCheck({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.labelLarge.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
