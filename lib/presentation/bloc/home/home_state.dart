import 'package:equatable/equatable.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/models/wallet_model.dart';

class HomeState extends Equatable {
  final bool isLoading;
  final bool isBalanceHidden;
  final double totalBalance;
  final double budgetLimit;
  final double budgetSpent;
  final List<WalletModel> wallets;
  final List<TransactionModel> recentTransactions;

  const HomeState({
    this.isLoading = true,
    this.isBalanceHidden = false,
    this.totalBalance = 0,
    this.budgetLimit = 5000000,
    this.budgetSpent = 0,
    this.wallets = const [],
    this.recentTransactions = const [],
  });

  double get remainingBudget =>
      (budgetLimit - budgetSpent).clamp(0, double.infinity);
  double get usageRatio =>
      budgetLimit <= 0 ? 0 : (budgetSpent / budgetLimit).clamp(0.0, 1.0);

  HomeState copyWith({
    bool? isLoading,
    bool? isBalanceHidden,
    double? totalBalance,
    double? budgetLimit,
    double? budgetSpent,
    List<WalletModel>? wallets,
    List<TransactionModel>? recentTransactions,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      isBalanceHidden: isBalanceHidden ?? this.isBalanceHidden,
      totalBalance: totalBalance ?? this.totalBalance,
      budgetLimit: budgetLimit ?? this.budgetLimit,
      budgetSpent: budgetSpent ?? this.budgetSpent,
      wallets: wallets ?? this.wallets,
      recentTransactions: recentTransactions ?? this.recentTransactions,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isBalanceHidden,
        totalBalance,
        budgetLimit,
        budgetSpent,
        wallets,
        recentTransactions,
      ];
}
