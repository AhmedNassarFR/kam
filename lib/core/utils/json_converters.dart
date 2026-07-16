import 'package:json_annotation/json_annotation.dart';
import '../constants/app_enums.dart';

/// JSON converter for [AppThemeMode].
class AppThemeModeConverter implements JsonConverter<AppThemeMode, String> {
  const AppThemeModeConverter();

  @override
  AppThemeMode fromJson(String json) {
    return AppThemeMode.values.firstWhere(
      (e) => e.name == json,
      orElse: () => AppThemeMode.dark,
    );
  }

  @override
  String toJson(AppThemeMode object) => object.name;
}

/// JSON converter for [AppLanguage].
class AppLanguageConverter implements JsonConverter<AppLanguage, String> {
  const AppLanguageConverter();

  @override
  AppLanguage fromJson(String json) {
    return AppLanguage.values.firstWhere(
      (e) => e.name == json,
      orElse: () => AppLanguage.arabic,
    );
  }

  @override
  String toJson(AppLanguage object) => object.name;
}

/// JSON converter for [TransactionKind].
class TransactionKindConverter
    implements JsonConverter<TransactionKind, String> {
  const TransactionKindConverter();

  @override
  TransactionKind fromJson(String json) {
    return TransactionKind.values.firstWhere(
      (e) => e.name == json,
      orElse: () => TransactionKind.expense,
    );
  }

  @override
  String toJson(TransactionKind object) => object.name;
}

/// JSON converter for [CategoryKind].
class CategoryKindConverter implements JsonConverter<CategoryKind, String> {
  const CategoryKindConverter();

  @override
  CategoryKind fromJson(String json) {
    return CategoryKind.values.firstWhere(
      (e) => e.name == json,
      orElse: () => CategoryKind.expense,
    );
  }

  @override
  String toJson(CategoryKind object) => object.name;
}
