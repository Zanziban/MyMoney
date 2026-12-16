import '../../data/models/transaction_model.dart';
import '../repositories/finance_repository.dart';

class AddTransactionUseCase {
  final FinanceRepository repository;

  AddTransactionUseCase(this.repository);

  Future<void> call(TransactionModel transaction) {
    return repository.insertTransaction(transaction);
  }
}
