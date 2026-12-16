import 'package:equatable/equatable.dart';
import '../../../data/models/transaction_model.dart';

abstract class TransaksiEvent extends Equatable {
  const TransaksiEvent();

  @override
  List<Object?> get props => [];
}

class LoadTransaksi extends TransaksiEvent {}

class ChangeTransaksiMonth extends TransaksiEvent {
  final DateTime month;
  const ChangeTransaksiMonth(this.month);

  @override
  List<Object?> get props => [month];
}

class ChangeTransaksiFilter extends TransaksiEvent {
  final String filterType; // 'all' | 'income' | 'expense'
  const ChangeTransaksiFilter(this.filterType);

  @override
  List<Object?> get props => [filterType];
}

class SearchTransaksi extends TransaksiEvent {
  final String query;
  const SearchTransaksi(this.query);

  @override
  List<Object?> get props => [query];
}

class DeleteTransaksiItem extends TransaksiEvent {
  final TransactionModel transaction;
  const DeleteTransaksiItem(this.transaction);

  @override
  List<Object?> get props => [transaction];
}
