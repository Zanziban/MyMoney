import 'package:equatable/equatable.dart';

abstract class TransactionFormEvent extends Equatable {
  const TransactionFormEvent();

  @override
  List<Object?> get props => [];
}

class InitTransactionForm extends TransactionFormEvent {
  final String initialType;
  const InitTransactionForm(this.initialType);

  @override
  List<Object?> get props => [initialType];
}

class ChangeTransactionType extends TransactionFormEvent {
  final String type; // 'expense' | 'income'
  const ChangeTransactionType(this.type);

  @override
  List<Object?> get props => [type];
}

class SelectCategory extends TransactionFormEvent {
  final String category;
  const SelectCategory(this.category);

  @override
  List<Object?> get props => [category];
}

class SelectWallet extends TransactionFormEvent {
  final int walletId;
  const SelectWallet(this.walletId);

  @override
  List<Object?> get props => [walletId];
}

class ChangeDate extends TransactionFormEvent {
  final DateTime date;
  const ChangeDate(this.date);

  @override
  List<Object?> get props => [date];
}

class SubmitTransaction extends TransactionFormEvent {
  final double amount;
  final String? note;

  const SubmitTransaction({required this.amount, this.note});

  @override
  List<Object?> get props => [amount, note];
}
