import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/finance_repository.dart';
import 'anggaran_event.dart';
import 'anggaran_state.dart';

class AnggaranBloc extends Bloc<AnggaranEvent, AnggaranState> {
  final FinanceRepository repository;

  AnggaranBloc(this.repository)
      : super(AnggaranState(
          selectedMonth: DateTime(DateTime.now().year, DateTime.now().month, 1),
        )) {
    on<LoadAnggaran>((event, emit) => _fetch(emit));
    on<ChangeAnggaranMonth>((event, emit) async {
      emit(state.copyWith(selectedMonth: event.month));
      await _fetch(emit);
    });
    on<SaveAnggaranSettings>((event, emit) async {
      final m = state.selectedMonth;
      final monthKey = '${m.year}-${m.month.toString().padLeft(2, '0')}';
      await repository.saveBudgets(
        monthYear: monthKey,
        totalLimit: event.totalLimit,
        categoryLimits: event.categoryLimits,
      );
      await _fetch(emit);
    });
  }

  Future<void> _fetch(Emitter<AnggaranState> emit) async {
    emit(state.copyWith(isLoading: true));
    final m = state.selectedMonth;
    final monthKey = '${m.year}-${m.month.toString().padLeft(2, '0')}';

    final summary = await repository.getMonthlyBudgetSummary(monthKey);
    final catBudgets = await repository.getCategoryBudgets(monthKey);

    emit(state.copyWith(
      isLoading: false,
      totalLimit: summary['limit'] ?? 0,
      totalSpent: summary['spent'] ?? 0,
      categoryBudgets: catBudgets,
    ));
  }
}
