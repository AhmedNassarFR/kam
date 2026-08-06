import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:go_router/go_router.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/constants/app_enums.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/radius.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/sync/sync_queue_helper.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../categories/data/models/category_model.dart';
import '../../../categories/presentation/providers/categories_provider.dart';
import '../../../categories/presentation/widgets/category_picker_sheet.dart';
import '../../data/models/transaction_model.dart';
import '../../domain/repositories/i_transaction_repository.dart';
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
  ConsumerState<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  late bool _isExpense;
  CategoryModel? _selectedCategory;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  String? _receiptLocalPath;
  bool _isEditMode = false;
  TransactionModel? _existingTransaction;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _selectedDate = DateTime.now();
    _selectedTime = TimeOfDay.now();
    _isExpense = widget.isExpense;
    _isEditMode = widget.transactionId != null;

    if (_isEditMode) {
      _loadTransactionData();
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadTransactionData() async {
    final repo = getIt<ITransactionRepository>();
    final tx = await repo.getById(widget.transactionId!);
    if (tx != null && mounted) {
      final isTxExpense = tx.kind == TransactionKind.expense;
      setState(() {
        _existingTransaction = tx;
        _isExpense = isTxExpense;
        _amountController.text = tx.amount.toStringAsFixed(2);
        _titleController.text = tx.title;
        _descriptionController.text = tx.description ?? '';
        _selectedDate = tx.date;
        _selectedTime = TimeOfDay.fromDateTime(tx.date);
        _receiptLocalPath = tx.receiptLocalPath;
        _selectedCategory = CategoryModel(
          id: tx.categoryId,
          name: tx.categoryName ?? 'Other',
          nameAr: tx.categoryName ?? 'Other',
          colorValue: tx.categoryColor ?? 0xFF6C63FF,
          icon: tx.categoryIcon ?? Icons.category.codePoint.toString(),
          kind: isTxExpense ? CategoryKind.expense : CategoryKind.income,
          sortOrder: 0,
          updatedAt: DateTime.now(),
        );
      });
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: Localizations.localeOf(context),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _showCategoryPicker(List<CategoryModel> categories) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CategoryPickerSheet(
        kind: _isExpense ? CategoryKind.expense : CategoryKind.income,
        selectedCategoryId: _selectedCategory?.id,
        onSelected: (cat) => setState(() => _selectedCategory = cat),
      ),
    );
  }

  Future<void> _saveTransaction() async {
    if (!_formKey.currentState!.validate()) return;
    final localizations = AppLocalizations.of(context)!;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.selectCategory),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    final amountValue = double.tryParse(_amountController.text) ?? 0.0;
    if (amountValue <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.enterValidAmount),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    final repo = getIt<ITransactionRepository>();
    final txId = _existingTransaction?.id ?? const Uuid().v4();
    final now = DateTime.now();

    final transactionDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final transaction = TransactionModel(
      id: txId,
      title: _titleController.text.trim().isEmpty
          ? _selectedCategory!.nameAr
          : _titleController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      amount: amountValue,
      kind: _isExpense ? TransactionKind.expense : TransactionKind.income,
      categoryId: _selectedCategory!.id,
      categoryName: _selectedCategory!.nameAr,
      categoryColor: _selectedCategory!.colorValue,
      categoryIcon: _selectedCategory!.icon,
      date: transactionDateTime,
      receiptLocalPath: _receiptLocalPath,
      receiptUrl: _existingTransaction?.receiptUrl,
      createdAt: _existingTransaction?.createdAt ?? now,
      updatedAt: now,
    );

    if (_isEditMode) {
      await repo.update(transaction);
      await SyncQueueHelper.queue(
        operation: SyncOperation.update,
        collection: AppConstants.transactionsCollection,
        documentId: txId,
        payload: transaction.toJson(),
      );
    } else {
      await repo.create(transaction);
      await SyncQueueHelper.queue(
        operation: SyncOperation.create,
        collection: AppConstants.transactionsCollection,
        documentId: txId,
        payload: transaction.toJson(),
      );

      getIt<AnalyticsService>().logTransactionAdded(
        id: txId,
        amount: amountValue,
        kind: _isExpense ? 'expense' : 'income',
        category: _selectedCategory!.name,
      );
    }

    if (mounted) {
      context.pop();
    }
  }

  Future<void> _deleteTransaction() async {
    final localizations = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizations.deleteTransaction, textAlign: TextAlign.right),
        content: Text(
          localizations.deleteTransactionConfirm,
          textAlign: TextAlign.right,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(localizations.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(localizations.delete, style: const TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final repo = getIt<ITransactionRepository>();
      await repo.delete(widget.transactionId!);
      await SyncQueueHelper.queueDelete(
        collection: AppConstants.transactionsCollection,
        documentId: widget.transactionId!,
      );

      if (mounted) {
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final currentLocale = Localizations.localeOf(context).languageCode;
    final categoriesAsync = _isExpense
        ? ref.watch(expenseCategoriesProvider)
        : ref.watch(incomeCategoriesProvider);

    final submitLabel = _isEditMode
        ? localizations.saveChanges
        : (_isExpense ? localizations.saveExpense : localizations.saveIncome);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: Text(
          _isEditMode
              ? localizations.editTransaction
              : (_isExpense ? localizations.newExpense : localizations.newIncome),
        ),
        actions: [
          if (_isEditMode)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
              onPressed: _deleteTransaction,
            ),
        ],
      ),
      body: categoriesAsync.when(
        data: (categories) {
          if (_selectedCategory == null && categories.isNotEmpty) {
            _selectedCategory = categories.first;
          } else if (_selectedCategory != null &&
              !categories.any((c) => c.id == _selectedCategory!.id)) {
            _selectedCategory = categories.isNotEmpty ? categories.first : null;
          }

          final topCategories = categories.take(4).toList();

          return SafeArea(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // ── Transaction Type Selector (Expense vs Income) ───────
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerLow,
                        borderRadius: AppRadius.card,
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                if (!_isExpense) {
                                  setState(() {
                                    _isExpense = true;
                                    _selectedCategory = null;
                                  });
                                }
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                                decoration: BoxDecoration(
                                  color: _isExpense
                                      ? AppColors.expense
                                      : Colors.transparent,
                                  borderRadius: AppRadius.button,
                                ),
                                alignment: Alignment.center,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.arrow_downward_rounded,
                                      size: 18,
                                      color: _isExpense
                                          ? Colors.white
                                          : Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Text(
                                      localizations.expensesFilter,
                                      style: AppTextStyles.titleMedium.copyWith(
                                        color: _isExpense
                                            ? Colors.white
                                            : Theme.of(context).colorScheme.onSurfaceVariant,
                                        fontWeight: _isExpense ? FontWeight.bold : FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                if (_isExpense) {
                                  setState(() {
                                    _isExpense = false;
                                    _selectedCategory = null;
                                  });
                                }
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                                decoration: BoxDecoration(
                                  color: !_isExpense
                                      ? AppColors.income
                                      : Colors.transparent,
                                  borderRadius: AppRadius.button,
                                ),
                                alignment: Alignment.center,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.arrow_upward_rounded,
                                      size: 18,
                                      color: !_isExpense
                                          ? Colors.white
                                          : Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Text(
                                      localizations.incomeFilter,
                                      style: AppTextStyles.titleMedium.copyWith(
                                        color: !_isExpense
                                            ? Colors.white
                                            : Theme.of(context).colorScheme.onSurfaceVariant,
                                        fontWeight: !_isExpense ? FontWeight.bold : FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    Text(
                      localizations.amount,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppAmountField(
                      controller: _amountController,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return localizations.enterAmount;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.xl2),

                    AppTextField(
                      controller: _titleController,
                      label: localizations.transactionDescription,
                      hint: _isExpense ? localizations.expenseHint : localizations.incomeHint,
                      prefixIcon: Icons.edit_note_rounded,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    AppTextField(
                      controller: _descriptionController,
                      label: localizations.optionalDetails,
                      hint: localizations.detailsHint,
                      prefixIcon: Icons.notes_rounded,
                      maxLines: 2,
                    ),
                    const SizedBox(height: AppSpacing.xl2),

                    Text(
                      localizations.category,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: AppSpacing.sm),
                            child: ChoiceChip(
                              label: Text(localizations.more),
                              selected: _selectedCategory != null &&
                                  !topCategories.contains(_selectedCategory),
                              onSelected: (_) => _showCategoryPicker(categories),
                            ),
                          ),

                          ...topCategories.map((cat) {
                            final isSelected = _selectedCategory?.id == cat.id;
                            final color = Color(cat.colorValue);
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: ChoiceChip(
                                label: Text(cat.nameAr),
                                selected: isSelected,
                                selectedColor: color.withValues(alpha: 0.2),
                                labelStyle: TextStyle(
                                  color: isSelected ? color : null,
                                  fontWeight: isSelected ? FontWeight.bold : null,
                                ),
                                onSelected: (selected) {
                                  if (selected) {
                                    setState(() => _selectedCategory = cat);
                                  }
                                },
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl2),

                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: _selectTime,
                            borderRadius: AppRadius.card,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.md,
                                horizontal: AppSpacing.md,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Theme.of(context).colorScheme.outlineVariant,
                                ),
                                borderRadius: AppRadius.card,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Icon(Icons.access_time_rounded, size: 20),
                                  Text(
                                    _selectedTime.format(context),
                                    style: AppTextStyles.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),

                        Expanded(
                          child: InkWell(
                            onTap: _selectDate,
                            borderRadius: AppRadius.card,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.md,
                                horizontal: AppSpacing.md,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Theme.of(context).colorScheme.outlineVariant,
                                ),
                                borderRadius: AppRadius.card,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Icon(Icons.calendar_today_rounded, size: 18),
                                  Text(
                                    DateFormatter.formatDate(_selectedDate, locale: currentLocale),
                                    style: AppTextStyles.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl2),

                    Text(
                      localizations.receiptAndAttachments,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ReceiptPickerWidget(
                      initialImagePath: _receiptLocalPath,
                      onChanged: (path) => _receiptLocalPath = path,
                    ),

                    const SizedBox(height: AppSpacing.xl3),

                    AppButton(
                      label: submitLabel,
                      variant: AppButtonVariant.primary,
                      height: 54,
                      onPressed: _saveTransaction,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (err, _) => Center(
          child: Text(localizations.errorLoadingData(err)),
        ),
      ),
    );
  }
}
