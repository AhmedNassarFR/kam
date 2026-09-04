import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/services/sms_service.dart';
import '../../../../core/services/sms_transaction_parser.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../features/home/presentation/providers/home_provider.dart';

class SmsSettingsScreen extends ConsumerStatefulWidget {
  const SmsSettingsScreen({super.key});

  @override
  ConsumerState<SmsSettingsScreen> createState() => _SmsSettingsScreenState();
}

class _SmsSettingsScreenState extends ConsumerState<SmsSettingsScreen> {
  final SmsService _smsService = getIt<SmsService>();

  late bool _isEnabled;
  late List<String> _senders;

  bool _isScanning = false;
  bool _isImporting = false;
  List<ParsedBankTransaction> _scannedTransactions = [];

  @override
  void initState() {
    super.initState();
    _isEnabled = _smsService.isEnabled;
    _senders = List<String>.from(_smsService.selectedSenders);
  }

  Future<void> _toggleEnabled(bool value) async {
    if (value) {
      final granted = await _smsService.requestPermissions();
      if (!granted && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('يرجى منح إذن قراءة الرسائل (SMS) لتفعيل الميزة'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    }
    await _smsService.setEnabled(value);
    setState(() => _isEnabled = value);
  }

  Future<void> _addSenderDialog() async {
    final controller = TextEditingController();
    final added = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة اسم بنك / مرسل', textAlign: TextAlign.right),
        content: TextField(
          controller: controller,
          autofocus: true,
          textDirection: TextDirection.ltr,
          decoration: const InputDecoration(
            hintText: 'مثال: CIB, NBE, QNB, InstaPay',
            labelText: 'اسم المرسل كما يظهر في الرسائل',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('إضافة', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (added != null && added.isNotEmpty) {
      await _smsService.addSender(added);
      setState(() => _senders = List<String>.from(_smsService.selectedSenders));
    }
  }

  Future<void> _pickFromPhoneSenders() async {
    setState(() => _isScanning = true);
    final phoneSenders = await _smsService.getPhoneSmsSenders();
    setState(() => _isScanning = false);

    if (!mounted) return;

    if (phoneSenders.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لم يتم العثور على رسائل في صندوق الوارد أو لم يتم منح الإذن'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: AppRadius.bottomSheet,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text(
                    'اختر من مرسلي الرسائل في هاتفك',
                    style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'اختر جهة الإرسال الخاصة بحسابك البنكي أو المحفظة الإلكترونية',
                style: AppTextStyles.labelSmall.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: ListView.separated(
                  itemCount: phoneSenders.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final sender = phoneSenders[index];
                    final isAlreadyAdded = _senders.any((s) => s.toLowerCase() == sender.toLowerCase());

                    return ListTile(
                      title: Text(sender, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                      trailing: isAlreadyAdded
                          ? const Icon(Icons.check_circle, color: AppColors.success, size: 20)
                          : const Icon(Icons.add_circle_outline, size: 20),
                      onTap: () async {
                        if (!isAlreadyAdded) {
                          await _smsService.addSender(sender);
                          setState(() => _senders = List<String>.from(_smsService.selectedSenders));
                        }
                        if (context.mounted) Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _scanPastSms() async {
    setState(() {
      _isScanning = true;
      _scannedTransactions = [];
    });

    try {
      final results = await _smsService.scanBankTransactions(senders: _senders, limit: 150);
      setState(() => _scannedTransactions = results);

      if (mounted) {
        if (results.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('لم يتم العثور على معاملات بنكية تطابق جهات الإرسال المحددة'),
              backgroundColor: AppColors.warning,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('تم رصد ${results.length} معاملة بنكية جاهزة للاستيراد'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل فحص الرسائل: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isScanning = false);
      }
    }
  }

  Future<void> _importAllScanned() async {
    if (_scannedTransactions.isEmpty) return;

    setState(() => _isImporting = true);
    try {
      final count = await _smsService.importTransactions(_scannedTransactions);
      ref.invalidate(transactionsStreamProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم استيراد $count معاملة بنكية بنجاح إلى التطبيق!'),
            backgroundColor: AppColors.success,
          ),
        );
        setState(() => _scannedTransactions = []);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل استيراد المعاملات: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isImporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentLocale = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الرسائل البنكية (SMS)'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Master Toggle Card ─────────────────────────────────────────
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Switch.adaptive(
                      value: _isEnabled,
                      onChanged: _toggleEnabled,
                      activeTrackColor: AppColors.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'تفعيل الرصد التلقائي للرسائل',
                            style: AppTextStyles.titleMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'تسجيل المصروف أو الدخل تلقائياً فور استلام رسالة بنكية',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.end,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _isEnabled
                            ? AppColors.primary.withValues(alpha: 0.15)
                            : Theme.of(context).colorScheme.surfaceContainerLow,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.sms_rounded,
                        color: _isEnabled ? AppColors.primary : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // ── Senders Config Section ─────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: _pickFromPhoneSenders,
                    icon: const Icon(Icons.phone_android_rounded, size: 16),
                    label: const Text('من هاتفي'),
                  ),
                  TextButton.icon(
                    onPressed: _addSenderDialog,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('إضافة بنك'),
                  ),
                  const Spacer(),
                  Text(
                    'الجهات والبنوك المعتمدة',
                    style: AppTextStyles.titleSmall.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'يقوم التطبيق بالاستماع للرسائل الواردة من هذه الجهات فقط:',
                style: AppTextStyles.labelSmall.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.end,
              ),
              const SizedBox(height: AppSpacing.sm),

              AppCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: _senders.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Text(
                            'لم يتم تحديد أي بنوك. أضف أسماء البنوك مثل CIB, NBE أو اختر من هاتفك.',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        alignment: WrapAlignment.end,
                        children: _senders.map((sender) {
                          return Chip(
                            label: Text(sender, style: const TextStyle(fontWeight: FontWeight.bold)),
                            deleteIcon: const Icon(Icons.close, size: 16),
                            onDeleted: () async {
                              await _smsService.removeSender(sender);
                              setState(() => _senders = List<String>.from(_smsService.selectedSenders));
                            },
                          );
                        }).toList(),
                      ),
              ),
              const SizedBox(height: AppSpacing.xl2),

              // ── Scan Past SMS Section ──────────────────────────────────────
              Text(
                'استيراد المعاملات السابقة',
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
                textAlign: TextAlign.end,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'يمكنك فحص رسائل البنوك السابقة واستيرادها بضغطة واحدة دون الحاجة لإدخالها يدوياً',
                style: AppTextStyles.labelSmall.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.end,
              ),
              const SizedBox(height: AppSpacing.md),

              AppButton(
                label: _isScanning ? 'جاري فحص الرسائل...' : 'فحص رسائل البنوك السابقة',
                icon: Icons.manage_search_rounded,
                variant: AppButtonVariant.primary,
                onPressed: _isScanning ? null : _scanPastSms,
              ),
              const SizedBox(height: AppSpacing.md),

              // ── Scanned Transactions Results ───────────────────────────────
              if (_scannedTransactions.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppButton(
                      label: _isImporting
                          ? 'جاري الاستيراد...'
                          : 'استيراد الكل (${_scannedTransactions.length})',
                      icon: Icons.download_rounded,
                      variant: AppButtonVariant.secondary,
                      height: 40,
                      onPressed: _isImporting ? null : _importAllScanned,
                    ),
                    Text(
                      'المعاملات التي تم رصدها',
                      style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _scannedTransactions.length,
                  itemBuilder: (context, index) {
                    final tx = _scannedTransactions[index];
                    final isExpense = tx.kind == TransactionKind.expense;
                    final color = isExpense ? AppColors.expense : AppColors.income;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: AppCard(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          children: [
                            Text(
                              '${isExpense ? '-' : '+'} ${CurrencyFormatter.format(tx.amount)}',
                              style: AppTextStyles.titleMedium.copyWith(
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                              textDirection: TextDirection.ltr,
                            ),
                            const Spacer(),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  tx.displayTitle,
                                  style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.end,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  [
                                    if (tx.merchant != null &&
                                        tx.merchant!.isNotEmpty)
                                      tx.merchant!,
                                    if (tx.cardOrAccount != null &&
                                        tx.cardOrAccount!.isNotEmpty)
                                      tx.cardOrAccount!,
                                    '${DateFormatter.formatDate(tx.date, locale: currentLocale)} • ${tx.rawSender}',
                                  ].join(' • '),
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isExpense ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                                color: color,
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
