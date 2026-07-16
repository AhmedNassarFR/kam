import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:go_router/go_router.dart';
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

  // Form State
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
      setState(() {
        _existingTransaction = tx;
        _amountController.text = tx.amount.toStringAsFixed(2);
        _titleController.text = tx.title;
        _descriptionController.text = tx.description ?? '';
        _selectedDate = tx.date;
        _selectedTime = TimeOfDay.fromDateTime(tx.date);
        _receiptLocalPath = tx.receiptLocalPath;
        // Construct a temporary category model to show until fully matched
        _selectedCategory = CategoryModel(
          id: tx.categoryId,
          name: tx.categoryName ?? 'Other',
          nameAr: tx.categoryName ?? 'أخرى',
          colorValue: tx.categoryColor ?? 0xFF6C63FF,
          icon: tx.categoryIcon ?? Icons.category.codePoint.toString(),
          kind: widget.isExpense ? CategoryKind.expense : CategoryKind.income,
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
      locale: const Locale('ar'),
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
        kind: widget.isExpense ? CategoryKind.expense : CategoryKind.income,
        selectedCategoryId: _selectedCategory?.id,
        onSelected: (cat) => setState(() => _selectedCategory = cat),
      ),
    );
  }

  Future<void> _saveTransaction() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء اختيار تصنيف المعاملة'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    final amountValue = double.tryParse(_amountController.text) ?? 0.0;
    if (amountValue <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء إدخال مبلغ صحيح أكبر من الصفر'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    final repo = getIt<ITransactionRepository>();
    final txId = _existingTransaction?.id ?? const Uuid().v4();
    final now = DateTime.now();

    // Construct full DateTime from selected Date and Time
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
      kind: widget.isExpense ? TransactionKind.expense : TransactionKind.income,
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

      // Track added event in analytics
      getIt<AnalyticsService>().logTransactionAdded(
        id: txId,
        amount: amountValue,
        kind: widget.isExpense ? 'expense' : 'income',
        category: _selectedCategory!.name,
      );
    }

    if (mounted) {
      context.pop();
    }
  }

  Future<void> _deleteTransaction() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف المعاملة', textAlign: TextAlign.right),
        content: const Text(
          'هل أنت متأكد من حذف هذه المعاملة؟ لا يمكن التراجع عن هذا الإجراء.',
          textAlign: TextAlign.right,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف', style: TextStyle(color: AppColors.error)),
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
    final categoriesAsync = widget.isExpense
        ? ref.watch(expenseCategoriesProvider)
        : ref.watch(incomeCategoriesProvider);

    final submitLabel = _isEditMode
        ? 'حفظ التعديلات'
        : (widget.isExpense ? 'حفظ المصروف ✓' : 'حفظ الدخل ✓');


    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: Text(
          _isEditMode
              ? 'تعديل المعاملة'
              : (widget.isExpense ? 'تسجيل مصروف' : 'تسجيل دخل'),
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
          // Pre-select first category if none chosen
          if (_selectedCategory == null && categories.isNotEmpty) {
            _selectedCategory = categories.first;
          }

          // Sublist of top 4 categories for horizontal chips
          final topCategories = categories.take(4).toList();

          return SafeArea(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // ── Centered Large Amount Field ──────────────────────────
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'المبلغ',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    AppAmountField(
                      controller: _amountController,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'الرجاء إدخال المبلغ';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.xl2),

                    // ── Title Input ──────────────────────────────────────────
                    AppTextField(
                      controller: _titleController,
                      label: 'الوصف أو عنوان المعاملة',
                      hint: widget.isExpense ? 'مثال: قهوة الصباح' : 'مثال: راتب شهري',
                      prefixIcon: Icons.edit_note_rounded,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // ── Description Input (Optional) ──────────────────────────
                    AppTextField(
                      controller: _descriptionController,
                      label: 'تفاصيل إضافية (اختياري)',
                      hint: 'أضف ملاحظات أو تفاصيل أكثر هنا...',
                      prefixIcon: Icons.notes_rounded,
                      maxLines: 2,
                    ),
                    const SizedBox(height: AppSpacing.xl2),

                    // ── Category selection Row ───────────────────────────────
                    Text(
                      'التصنيف',
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true, // RTL flow
                      child: Row(
                        children: [
                          // Trailing "More" chip
                          Padding(
                            padding: const EdgeInsets.only(left: AppSpacing.sm),
                            child: ChoiceChip(
                              label: const Text('المزيد...'),
                              selected: _selectedCategory != null &&
                                  !topCategories.contains(_selectedCategory),
                              onSelected: (_) => _showCategoryPicker(categories),
                            ),
                          ),

                          // Top category chips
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

                    // ── Date and Time Pickers ─────────────────────────────────
                    Row(
                      children: [
                        // Time selector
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

                        // Date selector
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
                                    DateFormatter.formatDate(_selectedDate, locale: 'ar'),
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

                    // ── Receipt Picker Widget ────────────────────────────────
                    Text(
                      'الإيصال والمرفقات',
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

                    // ── Submit Button ────────────────────────────────────────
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
          child: Text('خطأ في تحميل البيانات: $err'),
        ),
      ),
    );
  }
}
