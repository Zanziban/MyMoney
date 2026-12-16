import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/finance_repository.dart';
import 'statistik_event.dart';
import 'statistik_state.dart';

class StatistikBloc extends Bloc<StatistikEvent, StatistikState> {
  final FinanceRepository repository;

  StatistikBloc(this.repository)
      : super(StatistikState(
          selectedMonth: DateTime(DateTime.now().year, DateTime.now().month, 1),
        )) {
    on<LoadStatistik>((event, emit) => _fetch(emit));
    on<ChangeStatistikMonth>((event, emit) async {
      emit(state.copyWith(selectedMonth: event.month));
      await _fetch(emit);
    });
  }

  Future<void> _fetch(Emitter<StatistikState> emit) async {
    emit(state.copyWith(isLoading: true));
    final m = state.selectedMonth;
    final monthKey = '${m.year}-${m.month.toString().padLeft(2, '0')}';


    final cashflow = await repository.getMonthlyCashflowSummary(monthKey);
    final breakdown = await repository.getExpenseBreakdownByCategory(monthKey);

    emit(state.copyWith(
      isLoading: false,
      totalIncome: cashflow['income'] ?? 0,
      totalExpense: cashflow['expense'] ?? 0,
      expenseByCategory: breakdown,
    ));
  }
}
