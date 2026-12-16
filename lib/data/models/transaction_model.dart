import '../../domain/entities/transaction_entity.dart';

class TransactionModel extends TransactionEntity {
  const TransactionModel({
    super.id,
    required super.type,
    required super.amount,
    required super.category,
    required super.walletId,
    super.targetWalletId,
    required super.date,
    super.note,
    super.walletName,
    super.targetWalletName,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      type: map['type'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] as String,
      walletId: map['wallet_id'] as int,
      targetWalletId: map['target_wallet_id'] as int?,
      date: map['date'] as String,
      note: map['note'] as String?,
      walletName: map['wallet_name'] as String?,
      targetWalletName: map['target_wallet_name'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'type': type,
      'amount': amount,
      'category': category,
      'wallet_id': walletId,
      'target_wallet_id': targetWalletId,
      'date': date,
      'note': note,
    };
  }
}
