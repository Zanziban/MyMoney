import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/category_helper.dart';
import '../../core/utils/rupiah_formatter.dart';
import '../../core/widgets/glass_ambient_background.dart';
import '../../core/widgets/glass_container.dart';
import '../../domain/repositories/finance_repository.dart';
import '../../domain/usecases/add_transaction.dart';
import '../bloc/transaction_form/transaction_form_bloc.dart';
import '../bloc/transaction_form/transaction_form_event.dart';
import '../bloc/transaction_form/transaction_form_state.dart';

class TambahTransaksiPage extends StatelessWidget {
  final String initialType; // 'expense' | 'income'

  const TambahTransaksiPage({super.key, this.initialType = 'expense'});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<FinanceRepository>();
    return BlocProvider(
      create: (_) => TransactionFormBloc(
        repository: repo,
        addTransactionUseCase: AddTransactionUseCase(repo),
      )..add(InitTransactionForm(initialType)),
      child: const _TambahTransaksiView(),
    );
  }
}

class _TambahTransaksiView extends StatefulWidget {
  const _TambahTransaksiView();

  @override
  State<_TambahTransaksiView> createState() => _TambahTransaksiViewState();
}

class _TambahTransaksiViewState extends State<_TambahTransaksiView> {
  final _amountController = TextEditingController(text: '75.000');
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TransactionFormBloc, TransactionFormState>(
      listener: (context, state) {
        if (state.isSuccess) {
          Navigator.of(context).pop(true);
        } else if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        }
      },
      builder: (context, state) {
        final isExpense = state.type == 'expense';

        return GlassAmbientBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                onPressed: () => Navigator.of(context).pop(false),
              ),
              centerTitle: true,
              title: const Text(
                'Tambah Transaksi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                GlassContainer(
                  borderRadius: 999,
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    children: [
                      Expanded(
                        child: _TypeTab(
                          label: 'Pengeluaran',
                          selected: isExpense,
                          onTap: () => context
                              .read<TransactionFormBloc>()
                              .add(const ChangeTransactionType('expense')),
                        ),
                      ),
                      Expanded(
                        child: _TypeTab(
                          label: 'Pemasukan',
                          selected: !isExpense,
                          onTap: () => context
                              .read<TransactionFormBloc>()
                              .add(const ChangeTransactionType('income')),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                GlassContainer(
                  borderRadius: 24,
                  padding:
                      const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                  child: Column(
                    children: [
                      const Text(
                        'Jumlah (Rp)',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          const Text(
                            'Rp ',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSurfaceMuted,
                            ),
                          ),
                          IntrinsicWidth(
                            child: TextField(
                              controller: _amountController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurface,
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Kategori',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: CategoryHelper.allCategories.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.05,
                  ),
                  itemBuilder: (context, index) {
                    final label = CategoryHelper.allCategories[index];
                    final icon = CategoryHelper.iconFor(label);
                    final selected = state.selectedCategory == label;
                    return GestureDetector(
                      onTap: () => context
                          .read<TransactionFormBloc>()
                          .add(SelectCategory(label)),
                      child: Container(
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primaryContainer
                                  .withValues(alpha: 0.85)
                              : AppColors.surfaceContainer
                                  .withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? AppColors.accentBlue
                                : AppColors.borderSubtle,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              icon,
                              size: 22,
                              color: selected
                                  ? AppColors.accentBlue
                                  : AppColors.onSurfaceMuted,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              label,
                              style: TextStyle(
                                fontSize: 12,
                                color: selected
                                    ? AppColors.onSurface
                                    : AppColors.onSurfaceMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                const Text(
                  'Dompet',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Row(
                  children: state.wallets.map((wallet) {
                    final selected = wallet.id == state.selectedWalletId;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: GestureDetector(
                          onTap: wallet.id == null
                              ? null
                              : () => context
                                  .read<TransactionFormBloc>()
                                  .add(SelectWallet(wallet.id!)),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primaryContainer
                                      .withValues(alpha: 0.85)
                                  : AppColors.surfaceContainer
                                      .withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: selected
                                    ? AppColors.accentBlue
                                    : AppColors.borderSubtle,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                wallet.name,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: selected
                                      ? AppColors.onSurface
                                      : AppColors.onSurfaceMuted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                GlassContainer(
                  borderRadius: 20,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Tanggal', style: TextStyle(fontSize: 14)),
                      TextButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: state.selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null && context.mounted) {
                            context
                                .read<TransactionFormBloc>()
                                .add(ChangeDate(picked));
                          }
                        },
                        icon: const Icon(Icons.calendar_today, size: 16),
                        label: Text(
                          DateFormat('d MMM yyyy', 'id_ID')
                              .format(state.selectedDate),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                GlassContainer(
                  borderRadius: 20,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: TextField(
                    controller: _noteController,
                    decoration: const InputDecoration(
                      hintText: 'Catatan (opsional)...',
                      hintStyle: TextStyle(color: AppColors.onSurfaceMuted),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onSurface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    onPressed: state.isSubmitting
                        ? null
                        : () {
                            final amount = RupiahFormatter.parseInput(
                                _amountController.text);
                            context.read<TransactionFormBloc>().add(
                                  SubmitTransaction(
                                    amount: amount,
                                    note: _noteController.text,
                                  ),
                                );
                          },
                    child: state.isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            'Simpan',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TypeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TypeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.onSurface : AppColors.onSurfaceMuted,
            ),
          ),
        ),
      ),
    );
  }
}
