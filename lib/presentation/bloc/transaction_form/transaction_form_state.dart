import 'package:equatable/equatable.dart';
import '../../../data/models/wallet_model.dart';

class TransactionFormState extends Equatable {
  final String type; // 'expense' | 'income'
  final String selectedCategory;
  final List<WalletModel> wallets;
  final int? selectedWalletId;
  final DateTime selectedDate;
  final bool isSubmitting;
  final bool isSuccess;
  final String? errorMessage;

  const TransactionFormState({
    this.type = 'expense',
    this.selectedCategory = 'Makan',
    this.wallets = const [],
    this.selectedWalletId,
    required this.selectedDate,
    this.isSubmitting = false,
    this.isSuccess = false,
    this.errorMessage,
  });

  TransactionFormState copyWith({
    String? type,
    String? selectedCategory,
    List<WalletModel>? wallets,
    int? selectedWalletId,
    DateTime? selectedDate,
    bool? isSubmitting,
    bool? isSuccess,
    String? errorMessage,
  }) {
    return TransactionFormState(
      type: type ?? this.type,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      wallets: wallets ?? this.wallets,
      selectedWalletId: selectedWalletId ?? this.selectedWalletId,
      selectedDate: selectedDate ?? this.selectedDate,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isSuccess: isSuccess ?? this.isSuccess,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        type,
        selectedCategory,
        wallets,
        selectedWalletId,
        selectedDate,
        isSubmitting,
        isSuccess,
        errorMessage,
      ];
}
