import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/finance_repository.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final FinanceRepository repository;

  HomeBloc(this.repository) : super(const HomeState()) {
    on<LoadHomeData>(_onLoadHomeData);
    on<ToggleBalanceVisibility>(_onToggleBalanceVisibility);
  }

  Future<void> _onLoadHomeData(
      LoadHomeData event, Emitter<HomeState> emit) async {
    emit(state.copyWith(isLoading: true));
    final now = DateTime.now();
    final monthKey = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    final balance = await repository.getTotalBalance();
    final wallets = await repository.getWallets();
    final budget = await repository.getMonthlyBudgetSummary(monthKey);
    final recent = await repository.getRecentTransactions(limit: 4);

    emit(state.copyWith(
      isLoading: false,
      totalBalance: balance,
      wallets: wallets,
      budgetLimit: budget['limit'] ?? 5000000,
      budgetSpent: budget['spent'] ?? 0,
      recentTransactions: recent,
    ));
  }

  void _onToggleBalanceVisibility(
    ToggleBalanceVisibility event,
    Emitter<HomeState> emit,
  ) {
    emit(state.copyWith(isBalanceHidden: !state.isBalanceHidden));
  }
}
