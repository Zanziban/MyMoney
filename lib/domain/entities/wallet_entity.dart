import 'package:equatable/equatable.dart';

class WalletEntity extends Equatable {
  final int? id;
  final String name;
  final double balance;
  final String icon;

  const WalletEntity({
    this.id,
    required this.name,
    required this.balance,
    required this.icon,
  });

  @override
  List<Object?> get props => [id, name, balance, icon];
}
