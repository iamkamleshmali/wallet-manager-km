class BudgetModel {
  final String id;
  final String categoryId;
  final double monthlyLimit;
  final int year;
  final int month;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Joined fields for UI display
  final String? categoryName;
  final int? categoryIconCodePoint;
  final int? categoryColorValue;

  const BudgetModel({
    required this.id,
    required this.categoryId,
    required this.monthlyLimit,
    required this.year,
    required this.month,
    required this.createdAt,
    required this.updatedAt,
    this.categoryName,
    this.categoryIconCodePoint,
    this.categoryColorValue,
  });

  BudgetModel copyWith({
    String? id,
    String? categoryId,
    double? monthlyLimit,
    int? year,
    int? month,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? categoryName,
    int? categoryIconCodePoint,
    int? categoryColorValue,
  }) {
    return BudgetModel(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      year: year ?? this.year,
      month: month ?? this.month,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      categoryName: categoryName ?? this.categoryName,
      categoryIconCodePoint: categoryIconCodePoint ?? this.categoryIconCodePoint,
      categoryColorValue: categoryColorValue ?? this.categoryColorValue,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'monthly_limit': monthlyLimit,
      'year': year,
      'month': month,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory BudgetModel.fromMap(Map<String, dynamic> map) {
    return BudgetModel(
      id: map['id'] as String,
      categoryId: map['category_id'] as String,
      monthlyLimit: (map['monthly_limit'] as num).toDouble(),
      year: map['year'] as int,
      month: map['month'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      categoryName: map['category_name'] as String?,
      categoryIconCodePoint: map['category_icon_code_point'] as int?,
      categoryColorValue: map['category_color_value'] as int?,
    );
  }
}

class BudgetProgress {
  final BudgetModel budget;
  final double spent;

  const BudgetProgress({
    required this.budget,
    required this.spent,
  });

  double get remaining => budget.monthlyLimit - spent;
  double get ratio => budget.monthlyLimit > 0 ? (spent / budget.monthlyLimit) : 0.0;
  double get clampedRatio => ratio.clamp(0.0, 1.0);
  bool get isOverBudget => spent > budget.monthlyLimit;
  bool get isNearLimit => !isOverBudget && ratio >= 0.8;
}
