import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/finance_repository.dart';
import 'transaksi_event.dart';
import 'transaksi_state.dart';

class TransaksiBloc extends Bloc<TransaksiEvent, TransaksiState> {
  final FinanceRepository repository;

  TransaksiBloc(this.repository)
      : super(TransaksiState(
          selectedMonth: DateTime(DateTime.now().year, DateTime.now().month, 1),
        )) {
    on<LoadTransaksi>(_onLoad);
    on<ChangeTransaksiMonth>((event, emit) async {
      emit(state.copyWith(selectedMonth: event.month));
      await _fetch(emit);
    });
    on<ChangeTransaksiFilter>((event, emit) async {
      emit(state.copyWith(filterType: event.filterType));
      await _fetch(emit);
    });
    on<SearchTransaksi>((event, emit) async {
      emit(state.copyWith(searchQuery: event.query));
      await _fetch(emit);
    });
    on<DeleteTransaksiItem>((event, emit) async {
      await repository.deleteTransaction(event.transaction);
      await _fetch(emit);
    });
  }

  Future<void> _onLoad(
      LoadTransaksi event, Emitter<TransaksiState> emit) async {
    await _fetch(emit);
  }

  Future<void> _fetch(Emitter<TransaksiState> emit) async {
    emit(state.copyWith(isLoading: true));
    final m = state.selectedMonth;
   final monthKey = '${m.year}-${m.month.toString().padLeft(2, '0')}';


    final list = await repository.getTransactionsByMonth(
      monthYear: monthKey,
      typeFilter: state.filterType,
      searchQuery: state.searchQuery,
    );

    emit(state.copyWith(
      isLoading: false,
      transactions: list,
    ));
  }
}
