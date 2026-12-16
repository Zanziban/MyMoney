import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/transaction_model.dart';
import '../../../domain/repositories/finance_repository.dart';
import '../../../domain/usecases/add_transaction.dart';
import 'transaction_form_event.dart';
import 'transaction_form_state.dart';

class TransactionFormBloc
    extends Bloc<TransactionFormEvent, TransactionFormState> {
  final FinanceRepository repository;
  final AddTransactionUseCase addTransactionUseCase;

  TransactionFormBloc({
    required this.repository,
    required this.addTransactionUseCase,
  }) : super(TransactionFormState(selectedDate: DateTime.now())) {
    on<InitTransactionForm>(_onInit);
    on<ChangeTransactionType>(
      (event, emit) => emit(state.copyWith(type: event.type)),
    );
    on<SelectCategory>(
      (event, emit) => emit(state.copyWith(selectedCategory: event.category)),
    );
    on<SelectWallet>(
      (event, emit) => emit(state.copyWith(selectedWalletId: event.walletId)),
    );
    on<ChangeDate>(
      (event, emit) => emit(state.copyWith(selectedDate: event.date)),
    );
    on<SubmitTransaction>(_onSubmit);
  }

  Future<void> _onInit(
    InitTransactionForm event,
    Emitter<TransactionFormState> emit,
  ) async {
    final wallets = await repository.getWallets();
    int? defaultWalletId;
    if (wallets.isNotEmpty) {
      final eWallet = wallets.where((w) => w.name == 'E-Wallet').toList();
      defaultWalletId = eWallet.isNotEmpty ? eWallet.first.id : wallets.first.id;
    }

    emit(state.copyWith(
      type: event.initialType,
      selectedCategory: event.initialType == 'income' ? 'Gaji' : 'Makan',
      wallets: wallets,
      selectedWalletId: defaultWalletId,
    ));
  }

  Future<void> _onSubmit(
    SubmitTransaction event,
    Emitter<TransactionFormState> emit,
  ) async {
    if (event.amount <= 0) {
      emit(state.copyWith(errorMessage: 'Masukkan jumlah transaksi yang valid'));
      return;
    }
    if (state.selectedWalletId == null) {
      emit(state.copyWith(errorMessage: 'Pilih dompet terlebih dahulu'));
      return;
    }

    emit(state.copyWith(isSubmitting: true, errorMessage: null));
    try {
      final tx = TransactionModel(
        type: state.type,
        amount: event.amount,
        category: state.selectedCategory,
        walletId: state.selectedWalletId!,
        date: state.selectedDate.toIso8601String(),
        note: event.note?.trim().isEmpty == true ? null : event.note?.trim(),
      );
      await addTransactionUseCase(tx);
      emit(state.copyWith(isSubmitting: false, isSuccess: true));
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: 'Gagal menyimpan transaksi',
      ));
    }
  }
}
