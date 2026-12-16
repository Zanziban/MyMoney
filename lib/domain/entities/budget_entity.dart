import 'package:equatable/equatable.dart';

class BudgetEntity extends Equatable {
  final int? id;
  final String category;
  final double limitAmount;
  final String monthYear;
  final double spentAmount;

  const BudgetEntity({
    this.id,
    required this.category,
    required this.limitAmount,
    required this.monthYear,
    this.spentAmount = 0,
  });

  double get remainingAmount =>
      (limitAmount - spentAmount).clamp(0.0, double.infinity);

  double get usageRatio =>
      limitAmount <= 0 ? 0.0 : (spentAmount / limitAmount).clamp(0.0, 1.0);

  bool get isOverBudget => limitAmount > 0 && spentAmount > limitAmount;

  @override
  List<Object?> get props => [
        id,
        category,
        limitAmount,
        monthYear,
        spentAmount,
      ];
}
