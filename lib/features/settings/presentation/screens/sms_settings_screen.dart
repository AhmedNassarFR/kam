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

class _SmsSettingsScreenState extends ConsumerState<SmsSettingsScreen> with WidgetsBindingObserver {
  final SmsService _smsService = getIt<SmsService>();

  late bool _isEnabled;
  late bool _isBackgroundServiceEnabled;
  bool _isServiceRunning = false;
  bool _isSyncingRecent = false;
  late List<String> _senders;

  bool _isScanning = false;
  bool _isImporting = false;
  List<ParsedBankTransaction> _scannedTransactions = [];
  bool _hasNotificationPermission = true;
  bool _isNotificationListenerGranted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _isEnabled = _smsService.isEnabled;
    _isBackgroundServiceEnabled = _smsService.isBackgroundServiceEnabled;
    _senders = List<String>.from(_smsService.selectedSenders);
    _checkServiceRunning();
    _checkNotificationPermission();
    _checkNotificationListenerPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkNotificationPermission();
      _checkNotificationListenerPermission();
      _checkServiceRunning();
    }
  }

  Future<void> _checkNotificationPermission() async {
    final granted = await _smsService.isNotificationPermissionGranted();
    if (mounted) {
      setState(() => _hasNotificationPermission = granted);
    }
  }

  Future<void> _checkNotificationListenerPermission() async {
    final granted = await _smsService.isNotificationListenerGranted();
    if (mounted) {
      setState(() => _isNotificationListenerGranted = granted);
    }
  }

  Future<void> _checkServiceRunning() async {
    final running = await _smsService.isBackgroundServiceRunning();
    if (mounted) {
      setState(() => _isServiceRunning = running);
    }
  }

  Future<void> _toggleBackgroundService(bool value) async {
    await _smsService.setBackgroundServiceEnabled(value);
    if (mounted) {
      setState(() {
        _isBackgroundServiceEnabled = value;
        if (value) _isEnabled = true;
      });
    }
    await Future.delayed(const Duration(milliseconds: 400));
    await _checkServiceRunning();
  }

  Future<void> _testPushNotification(bool isExpense) async {
    final hasNotifPermission = await _smsService.isNotificationPermissionGranted();
    if (!hasNotifPermission) {
      final granted = await _smsService.requestNotificationPermission();
      await _checkNotificationPermission();
      if (!granted && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('يرجى تفعيل إذن الإشعارات من إعدادات الهاتف لتصلك التنبيهات'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    }

    if (!mounted) return;
    final currentLocale = Localizations.localeOf(context).languageCode;
    await _smsService.showTransactionPushNotification(
      amount: isExpense ? 250.00 : 1500.00,
      currency: 'EGP',
      isExpense: isExpense,
      details: isExpense
          ? (currentLocale == 'ar' ? 'مشتريات • CIB' : 'Purchase • CIB')
          : (currentLocale == 'ar' ? 'استلام إنستاباي • InstaPay' : 'InstaPay Received • InstaPay'),
      language: currentLocale,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            currentLocale == 'ar'
                ? 'تم إرسال إشعار تجريبي للمعاملة!'
                : 'Test transaction notification sent!',
          ),
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _testInstaPayNotification() async {
    final currentLocale = Localizations.localeOf(context).languageCode;
    await _smsService.showTransactionPushNotification(
      amount: 150.00,
      currency: 'EGP',
      isExpense: false,
      details: currentLocale == 'ar'
          ? 'استلام نقود • heba.abdo80@instapay'
          : 'InstaPay Received • heba.abdo80@instapay',
      language: currentLocale,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            currentLocale == 'ar'
                ? 'تم إرسال إشعار تجريبي لإنستاباي (استلام نقود 150.00 جم)!'
                : 'InstaPay test notification sent (150.00 EGP Received)!',
          ),
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _syncRecentNow() async {
    setState(() => _isSyncingRecent = true);
    try {
      final pendingCount = await _smsService.fetchAndProcessPendingBackgroundSms();
      final recentCount = await _smsService.autoSyncRecentBankSms();
      final total = pendingCount + recentCount;

      if (mounted) {
        if (total > 0) {
          ref.invalidate(transactionsStreamProvider);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('تم استيراد $total معاملة جديدة بنجاح!'),
              backgroundColor: AppColors.success,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('لا توجد رسائل مصرفية جديدة غير مسجلة'),
              backgroundColor: AppColors.info,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في المزامنة: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSyncingRecent = false);
      }
    }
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
    await _checkServiceRunning();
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
              // ── Notification Permission Prompt (if missing) ───────────────
              if (!_hasNotificationPermission) ...[
                AppCard(
                  color: AppColors.error.withValues(alpha: 0.08),
                  border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      ElevatedButton(
                        onPressed: () async {
                          await _smsService.requestNotificationPermission();
                          await _checkNotificationPermission();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error,
                          foregroundColor: Colors.white,
                          visualDensity: VisualDensity.compact,
                        ),
                        child: const Text('تفعيل الآن'),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'إذن الإشعارات غير مفعل',
                              style: AppTextStyles.labelLarge.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.error,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'لتصلك إشعارات المعاملات الفورية كرسائل واتساب عند إغلاق التطبيق، يرجى تفعيل الإذن',
                              style: AppTextStyles.labelSmall.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.end,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const Icon(Icons.notifications_off_outlined, color: AppColors.error),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],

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
              const SizedBox(height: AppSpacing.md),

              // ── InstaPay Live Notifications Card ──────────────────────────
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                color: const Color(0xFF6B21A8).withValues(alpha: 0.05),
                border: Border.all(
                  color: _isNotificationListenerGranted
                      ? const Color(0xFF6B21A8).withValues(alpha: 0.4)
                      : AppColors.warning.withValues(alpha: 0.5),
                  width: 1.2,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: _isNotificationListenerGranted
                                ? AppColors.success.withValues(alpha: 0.15)
                                : AppColors.warning.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _isNotificationListenerGranted ? 'نشط ومفعّل' : 'بحاجة لإذن',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: _isNotificationListenerGranted
                                  ? AppColors.success
                                  : AppColors.warning,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'إشعارات تطبيق إنستاباي (InstaPay)',
                                style: AppTextStyles.titleMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF6B21A8),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'رصد فوري لعمليات (استلام نقود / إرسال نقود) فور ظهور إشعار إنستاباي',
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
                            color: const Color(0xFF6B21A8).withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.bolt_rounded,
                            color: Color(0xFF6B21A8),
                            size: 26,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Divider(height: 1),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        if (!_isNotificationListenerGranted)
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                await _smsService.requestNotificationListenerPermission();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF6B21A8),
                                foregroundColor: Colors.white,
                                visualDensity: VisualDensity.compact,
                              ),
                              icon: const Icon(Icons.security_update_good_rounded, size: 16),
                              label: const Text('تفعيل إذن إنستاباي', style: TextStyle(fontSize: 12)),
                            ),
                          )
                        else
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                await _smsService.requestNotificationListenerPermission();
                              },
                              icon: const Icon(Icons.settings_suggest_rounded, size: 16),
                              label: const Text('إعدادات الإذن', style: TextStyle(fontSize: 12)),
                            ),
                          ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _testInstaPayNotification,
                            icon: const Icon(Icons.notifications_active_outlined, size: 16),
                            label: const Text('تجربة إشعار إنستاباي', style: TextStyle(fontSize: 12)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_isEnabled) ...[
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Switch.adaptive(
                            value: _isBackgroundServiceEnabled,
                            onChanged: _toggleBackgroundService,
                            activeTrackColor: AppColors.success,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: (_isBackgroundServiceEnabled && _isServiceRunning)
                                            ? AppColors.success.withValues(alpha: 0.15)
                                            : AppColors.warning.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        (_isBackgroundServiceEnabled && _isServiceRunning)
                                            ? 'نشط بالخلفية'
                                            : 'متوقف',
                                        style: AppTextStyles.labelSmall.copyWith(
                                          color: (_isBackgroundServiceEnabled && _isServiceRunning)
                                              ? AppColors.success
                                              : AppColors.warning,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Text(
                                      'المتابعة في الخلفية دائماً',
                                      style: AppTextStyles.titleMedium.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'يراقب الرسائل المصرفية ويرصد النفقات حتى عند إغلاق التطبيق تماماً مع إشعار فوري',
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                  textAlign: TextAlign.end,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.success.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.notifications_active_rounded,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      const Divider(height: 1),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _isSyncingRecent ? null : _syncRecentNow,
                              icon: _isSyncingRecent
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Icon(Icons.sync_rounded, size: 16),
                              label: const Text('مزامنة الآن', style: TextStyle(fontSize: 12)),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _testPushNotification(true),
                              icon: const Icon(Icons.send_rounded, size: 16),
                              label: const Text('إشعار مصروف 💸', style: TextStyle(fontSize: 12)),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _testPushNotification(false),
                              icon: const Icon(Icons.savings_outlined, size: 16),
                              label: const Text('إشعار دخل 💰', style: TextStyle(fontSize: 12)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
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
