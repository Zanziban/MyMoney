import 'package:equatable/equatable.dart';

class TransactionEntity extends Equatable {
  final int? id;
  final String type; // 'income' | 'expense' | 'transfer'
  final double amount;
  final String category;
  final int walletId;
  final int? targetWalletId;
  final String date; // ISO8601
  final String? note;
  final String? walletName;
  final String? targetWalletName;

  const TransactionEntity({
    this.id,
    required this.type,
    required this.amount,
    required this.category,
    required this.walletId,
    this.targetWalletId,
    required this.date,
    this.note,
    this.walletName,
    this.targetWalletName,
  });

  @override
  List<Object?> get props => [
        id,
        type,
        amount,
        category,
        walletId,
        targetWalletId,
        date,
        note,
        walletName,
        targetWalletName,
      ];
}
