import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/sms_service.dart';
import '../../../../core/sync/sync_queue_helper.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../categories/data/models/category_model.dart';
import '../../../categories/presentation/providers/categories_provider.dart';
import '../../../categories/presentation/widgets/category_display.dart';
import '../../../categories/presentation/widgets/category_picker_sheet.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../../data/models/transaction_model.dart';
import '../../domain/repositories/i_transaction_repository.dart';
import '../transaction_actions.dart';
import '../widgets/receipt_picker_widget.dart';

class TransactionFormScreen extends ConsumerStatefulWidget {
  const TransactionFormScreen({
    super.key,
    required this.isExpense,
    this.transactionId,
  });

  final bool isExpense;
  final String? transactionId;

  @override
  ConsumerState<TransactionFormScreen> createState() =>
      _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  final _amountController = TextEditingController();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  late bool _isExpense = widget.isExpense;
  CategoryModel? _pickedCategory;
  DateTime _date = DateTime.now();
  TimeOfDay _time = TimeOfDay.now();
  String? _receiptLocalPath;
  bool _dateChanged = false;
  bool _canSave = false;
  bool _saving = false;
  TransactionModel? _existing;

  bool get _isEditing => widget.transactionId != null;

  @override
  void initState() {
    super.initState();
    _amountController.addListener(_onAmountChanged);
    if (_isEditing) _loadExisting();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  double get _amount => double.tryParse(_amountController.text) ?? 0;

  void _onAmountChanged() {
    final valid = _amount > 0;
    if (valid != _canSave) setState(() => _canSave = valid);
  }

  Future<void> _loadExisting() async {
    final tx = await getIt<ITransactionRepository>().getById(
      widget.transactionId!,
    );
    if (tx == null || !mounted) return;

    final isExpense = tx.kind.isExpense;
    setState(() {
      _existing = tx;
      _isExpense = isExpense;
      _amountController.text = tx.amount.toStringAsFixed(2);
      _titleController.text = tx.title;
      _descriptionController.text = tx.description ?? '';
      _date = tx.date;
      _time = TimeOfDay.fromDateTime(tx.date);
      _receiptLocalPath = tx.receiptLocalPath;
      // Kept even if the category was deleted since, so saving doesn't
      // silently move the transaction to another one.
      _pickedCategory = CategoryModel(
        id: tx.categoryId,
        name: tx.categoryName ?? '',
        nameAr: tx.categoryName ?? '',
        colorValue:
            tx.categoryColor ?? AppColors.categoryPalette.first.toARGB32(),
        icon: tx.categoryIcon ?? '',
        kind: isExpense ? CategoryKind.expense : CategoryKind.income,
        sortOrder: 0,
        updatedAt: tx.updatedAt,
      );
    });
  }

  /// "Other" is the default until the user picks something.
  CategoryModel? _fallbackCategory(List<CategoryModel> categories) {
    if (categories.isEmpty) return null;
    return categories.firstWhere(
      (c) =>
          c.nameAr == 'أخرى' ||
          c.name.toLowerCase() == 'other' ||
          c.name.toLowerCase() == 'others',
      orElse: () => categories.last,
    );
  }

  CategoryModel? _currentCategory(List<CategoryModel> categories) {
    final picked = _pickedCategory;
    if (picked == null) return _fallbackCategory(categories);
    return categories.firstWhere(
      (c) => c.id == picked.id,
      orElse: () => picked,
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      _date = picked;
      _dateChanged = true;
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked == null) return;
    setState(() {
      _time = picked;
      _dateChanged = true;
    });
  }

  void _openCategoryPicker(CategoryModel? current) {
    showAppSheet<void>(
      context,
      builder: (_) => CategoryPickerSheet(
        kind: _isExpense ? CategoryKind.expense : CategoryKind.income,
        selectedCategoryId: current?.id,
        onSelected: (category) => setState(() => _pickedCategory = category),
      ),
    );
  }

  void _setKind(bool isExpense) {
    if (isExpense == _isExpense) return;
    setState(() {
      _isExpense = isExpense;
      _pickedCategory = null;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);

    final categories =
        ref
            .read(
              _isExpense ? expenseCategoriesProvider : incomeCategoriesProvider,
            )
            .valueOrNull ??
        const <CategoryModel>[];
    final category = _currentCategory(categories);

    if (_amount <= 0) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.enterValidAmount)));
      return;
    }
    if (category == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.selectCategory)));
      return;
    }

    setState(() => _saving = true);

    final existing = _existing;
    final id = existing?.id ?? const Uuid().v4();
    final now = DateTime.now();
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    final transaction = TransactionModel(
      id: id,
      title: title.isEmpty ? category.nameAr : title,
      description: description.isEmpty ? null : description,
      amount: _amount,
      kind: _isExpense ? TransactionKind.expense : TransactionKind.income,
      categoryId: category.id,
      categoryName: category.nameAr,
      categoryColor: category.colorValue,
      categoryIcon: category.icon,
      // An edit that never touched the date keeps the original to the second.
      date: existing != null && !_dateChanged
          ? existing.date
          : DateTime(
              _date.year,
              _date.month,
              _date.day,
              _time.hour,
              _time.minute,
            ),
      receiptLocalPath: _receiptLocalPath,
      receiptUrl: existing?.receiptUrl,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    final repo = getIt<ITransactionRepository>();
    if (existing != null) {
      await repo.update(transaction);
    } else {
      await repo.create(transaction);
    }
    await SyncQueueHelper.queue(
      operation: existing != null ? SyncOperation.update : SyncOperation.create,
      collection: AppConstants.transactionsCollection,
      documentId: id,
      payload: transaction.toJson(),
    );

    if (existing == null) {
      getIt<AnalyticsService>().logTransactionAdded(
        id: id,
        amount: transaction.amount,
        kind: _isExpense ? 'expense' : 'income',
        category: category.name,
      );
      final settings = ref.read(settingsNotifierProvider);
      final arabic = settings.language == AppLanguage.arabic;
      final categoryName = arabic ? category.nameAr : category.name;
      await getIt<SmsService>().showTransactionPushNotification(
        amount: transaction.amount,
        currency: settings.currency,
        isExpense: _isExpense,
        details: '$categoryName • ${transaction.title}',
        language: arabic ? 'ar' : 'en',
      );
    }

    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    final existing = _existing;
    if (existing == null) return;
    final deleted = await deleteTransactionWithUndo(context, existing);
    if (deleted && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.kam;
    final locale = Localizations.localeOf(context).languageCode;
    final currency = ref.watch(settingsNotifierProvider).currency;
    final categoriesAsync = ref.watch(
      _isExpense ? expenseCategoriesProvider : incomeCategoriesProvider,
    );
    final kindColor = _isExpense ? p.expense : p.income;
    final onSave = _canSave && !_saving ? _save : null;

    return AppScaffold(
      appBar: ScreenHeader(
        closes: true,
        title: _isEditing
            ? l10n.editTransaction
            : (_isExpense ? l10n.newExpense : l10n.newIncome),
        actions: [
          if (_existing != null)
            AppIconButton(
              icon: Icons.delete_outline_rounded,
              tooltip: l10n.delete,
              color: p.expense,
              onPressed: _delete,
            ),
          AppIconButton(
            icon: Icons.check_rounded,
            tooltip: l10n.save,
            filled: true,
            onPressed: onSave,
          ),
        ],
      ),
      body: categoriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(l10n.errorLoadingData(err))),
        data: (categories) {
          final category = _currentCategory(categories);
          final quick = [
            if (category != null) category,
            ...categories.where((c) => c.id != category?.id).take(5),
          ];

          return SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.sm,
                AppSpacing.screenPadding,
                AppSpacing.xl2,
              ),
              children: [
                AppSegmented<bool>(
                  segments: {
                    true: l10n.expensesFilter,
                    false: l10n.incomeFilter,
                  },
                  selected: _isExpense,
                  onChanged: _setKind,
                ),
                const SizedBox(height: AppSpacing.xl3),
                AppAmountField(
                  controller: _amountController,
                  currencyLabel: currency,
                  color: kindColor,
                  autofocus: !_isEditing,
                ),
                const SizedBox(height: AppSpacing.xl3),
                AppTextField(
                  controller: _titleController,
                  label: l10n.transactionDescription,
                  hint: _isExpense ? l10n.expenseHint : l10n.incomeHint,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _descriptionController,
                  label: l10n.optionalDetails,
                  hint: l10n.detailsHint,
                  maxLines: 3,
                ),
                SectionLabel(l10n.category),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  onTap: () => _openCategoryPicker(category),
                  child: Row(
                    children: [
                      CategoryAvatar(
                        icon: category?.icon,
                        colorValue: category?.colorValue,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          category?.label(context) ?? l10n.selectCategory,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleLarge.copyWith(
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.unfold_more_rounded,
                        color: p.textMuted,
                        size: 20,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: quick.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final item = quick[index];
                      final selected = item.id == category?.id;
                      return _CategoryChip(
                        label: item.label(context),
                        selected: selected,
                        onTap: () => setState(() => _pickedCategory = item),
                      );
                    },
                  ),
                ),
                SectionLabel(l10n.date),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: _PickerCard(
                        icon: Icons.calendar_today_outlined,
                        label: DateFormatter.formatDate(_date, locale: locale),
                        onTap: _pickDate,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      flex: 2,
                      child: _PickerCard(
                        icon: Icons.schedule_rounded,
                        label: _time.format(context),
                        onTap: _pickTime,
                      ),
                    ),
                  ],
                ),
                SectionLabel(l10n.receiptAndAttachments),
                ReceiptPickerWidget(
                  initialImagePath: _receiptLocalPath,
                  onChanged: (path) => _receiptLocalPath = path,
                ),
                const SizedBox(height: AppSpacing.xl3),
                AppButton(
                  label: _isEditing
                      ? l10n.saveChanges
                      : (_isExpense ? l10n.saveExpense : l10n.saveIncome),
                  isLoading: _saving,
                  onPressed: _canSave ? _save : null,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.kam;
    return Material(
      color: selected ? p.textPrimary : p.glass,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? Colors.transparent : p.glassBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Center(
            child: Text(
              label,
              style: AppTextStyles.labelLarge.copyWith(
                color: selected ? p.bg : p.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PickerCard extends StatelessWidget {
  const _PickerCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.kam;
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 18, color: p.textSecondary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.titleMedium.copyWith(color: p.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
