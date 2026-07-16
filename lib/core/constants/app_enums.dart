/// Transaction type: expense or income.
enum TransactionKind {
  expense,
  income;

  bool get isExpense => this == TransactionKind.expense;
  bool get isIncome => this == TransactionKind.income;
}

/// Category type: expense or income.
enum CategoryKind {
  expense,
  income;

  bool get isExpense => this == CategoryKind.expense;
}

/// Sync queue operation type.
enum SyncOperation {
  create,
  update,
  delete,
}

/// App-wide theme mode preference.
enum AppThemeMode { dark, light, system }

/// App language preference.
enum AppLanguage { arabic, english }
