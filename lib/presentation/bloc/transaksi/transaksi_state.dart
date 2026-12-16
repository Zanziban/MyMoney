import 'package:equatable/equatable.dart';
import '../../../data/models/transaction_model.dart';

class TransaksiState extends Equatable {
  final bool isLoading;
  final DateTime selectedMonth;
  final String filterType; // 'all' | 'income' | 'expense'
  final String searchQuery;
  final List<TransactionModel> transactions;

  const TransaksiState({
    this.isLoading = true,
    required this.selectedMonth,
    this.filterType = 'all',
    this.searchQuery = '',
    this.transactions = const [],
  });

  TransaksiState copyWith({
    bool? isLoading,
    DateTime? selectedMonth,
    String? filterType,
    String? searchQuery,
    List<TransactionModel>? transactions,
  }) {
    return TransaksiState(
      isLoading: isLoading ?? this.isLoading,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      filterType: filterType ?? this.filterType,
      searchQuery: searchQuery ?? this.searchQuery,
      transactions: transactions ?? this.transactions,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        selectedMonth,
        filterType,
        searchQuery,
        transactions,
      ];
}
