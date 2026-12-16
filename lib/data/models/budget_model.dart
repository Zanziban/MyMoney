import '../../domain/entities/budget_entity.dart';

class BudgetModel extends BudgetEntity {
  const BudgetModel({
    super.id,
    required super.category,
    required super.limitAmount,
    required super.monthYear,
    super.spentAmount = 0,
  });

  factory BudgetModel.fromMap(Map<String, dynamic> map, {double spent = 0}) {
    return BudgetModel(
      id: map['id'] as int?,
      category: map['category'] as String,
      limitAmount: (map['limit_amount'] as num).toDouble(),
      monthYear: map['month_year'] as String,
      spentAmount: spent,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'category': category,
      'limit_amount': limitAmount,
      'month_year': monthYear,
    };
  }
}
