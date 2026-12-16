import 'package:equatable/equatable.dart';
import '../../../data/models/budget_model.dart';

class AnggaranState extends Equatable {
  final bool isLoading;
  final DateTime selectedMonth;
  final double totalLimit;
  final double totalSpent;
  final List<BudgetModel> categoryBudgets;

  const AnggaranState({
    this.isLoading = true,
    required this.selectedMonth,
    this.totalLimit = 0,
    this.totalSpent = 0,
    this.categoryBudgets = const [],
  });

  double get totalRemaining =>
      (totalLimit - totalSpent).clamp(0.0, double.infinity);

  double get totalRatio =>
      totalLimit <= 0 ? 0.0 : (totalSpent / totalLimit).clamp(0.0, 1.0);

  AnggaranState copyWith({
    bool? isLoading,
    DateTime? selectedMonth,
    double? totalLimit,
    double? totalSpent,
    List<BudgetModel>? categoryBudgets,
  }) {
    return AnggaranState(
      isLoading: isLoading ?? this.isLoading,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      totalLimit: totalLimit ?? this.totalLimit,
      totalSpent: totalSpent ?? this.totalSpent,
      categoryBudgets: categoryBudgets ?? this.categoryBudgets,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        selectedMonth,
        totalLimit,
        totalSpent,
        categoryBudgets,
      ];
}
