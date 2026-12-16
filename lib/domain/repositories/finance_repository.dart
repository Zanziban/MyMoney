import '../../data/models/budget_model.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/wallet_model.dart';

typedef AmountMap = Map<String, double>;

abstract class FinanceRepository {
  Future<double> getTotalBalance();
  Future<List<WalletModel>> getWallets();
  Future<void> insertWallet({
    required String name,
    required double balance,
    String icon = 'account_balance_wallet',
  });
  Future<void> updateWallet({
    required int id,
    required String name,
    required double balance,
    String? icon,
  });
  Future<void> deleteWallet(int id);
  Future<List<TransactionModel>> getRecentTransactions({int limit = 4});
  Future<List<TransactionModel>> getTransactionsByMonth({
    required String monthYear,
    String? typeFilter,
    String? searchQuery,
  });
  Future<void> insertTransaction(TransactionModel tx);
  Future<void> deleteTransaction(TransactionModel tx);
  Future<void> transferBetweenWallets({
    required int fromWalletId,
    required int toWalletId,
    required double amount,
    String? note,
  });
  Future<AmountMap> getMonthlyCashflowSummary(String monthYear);
  Future<AmountMap> getExpenseBreakdownByCategory(String monthYear);
  Future<AmountMap> getMonthlyBudgetSummary(String monthYear);
  Future<List<BudgetModel>> getCategoryBudgets(String monthYear);
  Future<void> saveBudgets({
    required String monthYear,
    required double totalLimit,
    required AmountMap categoryLimits,
  });
}
