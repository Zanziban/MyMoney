import 'package:equatable/equatable.dart';

class StatistikState extends Equatable {
  final bool isLoading;
  final DateTime selectedMonth;
  final double totalIncome;
  final double totalExpense;
  final Map<String, double> expenseByCategory;

  const StatistikState({
    this.isLoading = true,
    required this.selectedMonth,
    this.totalIncome = 0,
    this.totalExpense = 0,
    this.expenseByCategory = const {},
  });

  double get netCashflow => totalIncome - totalExpense;

  StatistikState copyWith({
    bool? isLoading,
    DateTime? selectedMonth,
    double? totalIncome,
    double? totalExpense,
    Map<String, double>? expenseByCategory,
  }) {
    return StatistikState(
      isLoading: isLoading ?? this.isLoading,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      totalIncome: totalIncome ?? this.totalIncome,
      totalExpense: totalExpense ?? this.totalExpense,
      expenseByCategory: expenseByCategory ?? this.expenseByCategory,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        selectedMonth,
        totalIncome,
        totalExpense,
        expenseByCategory,
      ];
}
