import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/category_helper.dart';
import '../../core/utils/rupiah_formatter.dart';
import '../../core/widgets/glass_container.dart';
import '../../core/widgets/month_selector_pill.dart';
import '../../data/models/transaction_model.dart';
import '../bloc/anggaran/anggaran_bloc.dart';
import '../bloc/anggaran/anggaran_event.dart';
import '../bloc/home/home_bloc.dart';
import '../bloc/home/home_event.dart';
import '../bloc/statistik/statistik_bloc.dart';
import '../bloc/statistik/statistik_event.dart';
import '../bloc/transaksi/transaksi_bloc.dart';
import '../bloc/transaksi/transaksi_event.dart';
import '../bloc/transaksi/transaksi_state.dart';

class TransaksiPage extends StatelessWidget {
  const TransaksiPage({super.key});

  static final DateFormat _groupDateFormat =
      DateFormat('EEEE, d MMM yyyy', 'id_ID');

  static final Gradient _searchFieldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Colors.white.withValues(alpha: 0.08),
      Colors.white.withValues(alpha: 0.03),
    ],
  );

  static final Gradient _groupCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      const Color(0xFF1E448A).withValues(alpha: 0.22),
      Colors.white.withValues(alpha: 0.05),
      const Color(0xFF10182C).withValues(alpha: 0.28),
    ],
  );

  static final BorderRadius _dismissRadius = BorderRadius.circular(16);
  static final BorderRadius _chipRadius = BorderRadius.circular(999);

  void _dispatchFilter(BuildContext context, String filter) {
    final bloc = context.read<TransaksiBloc>();
    final dyn = bloc as dynamic;
    try {
      dyn.add(ChangeTransaksiFilter(filter));
      return;
    } catch (_) {}
    bloc.add(LoadTransaksi());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BlocBuilder<TransaksiBloc, TransaksiState>(
        builder: (context, state) {
          final grouped = _groupByDate(state.transactions);
          final activeFilter = _resolveActiveFilter(state);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 112),
            children: [
              const Center(
                child: Text(
                  'Transaksi',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: MonthSelectorPill(
                  selectedMonth: state.selectedMonth,
                  onMonthChanged: (m) => context
                      .read<TransaksiBloc>()
                      .add(ChangeTransaksiMonth(m)),
                ),
              ),
              const SizedBox(height: 16),
              GlassContainer(
                borderRadius: 999,
                useBlur: false,
                enableSpecularEdge: false,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                gradient: _searchFieldGradient,
                child: TextField(
                  onChanged: (q) =>
                      context.read<TransaksiBloc>().add(SearchTransaksi(q)),
                  style: const TextStyle(color: AppColors.onSurface),
                  decoration: const InputDecoration(
                    icon: Icon(
                      Icons.search_rounded,
                      color: AppColors.onSurfaceMuted,
                    ),
                    hintText: 'Cari catatan atau kategori...',
                    hintStyle: TextStyle(color: AppColors.onSurfaceMuted),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _FilterChipPill(
                    label: 'Semua',
                    selected: activeFilter == 'all',
                    onTap: () => _dispatchFilter(context, 'all'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipPill(
                    label: 'Pemasukan',
                    selected: activeFilter == 'income',
                    onTap: () => _dispatchFilter(context, 'income'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipPill(
                    label: 'Pengeluaran',
                    selected: activeFilter == 'expense',
                    onTap: () => _dispatchFilter(context, 'expense'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (grouped.isEmpty)
                GlassContainer(
                  borderRadius: 24,
                  useBlur: false,
                  enableSpecularEdge: false,
                  padding: const EdgeInsets.symmetric(vertical: 36),
                  child: const Center(
                    child: Text(
                      'Tidak ada transaksi di periode ini',
                      style: TextStyle(color: AppColors.onSurfaceMuted),
                    ),
                  ),
                )
              else
                ...grouped.entries.map((entry) {
                  return Column(
                    key: ValueKey(entry.key),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10, top: 6),
                        child: Text(
                          entry.key,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                      ),
                      GlassContainer(
                        borderRadius: 24,
                        useBlur: false,
                        enableSpecularEdge: false,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        gradient: _groupCardGradient,
                        child: Column(
                          children: entry.value.map((tx) {
                            final isIncome = tx.type == 'income';
                            final isTransfer = tx.type == 'transfer';
                            final subtitle = isTransfer
                                ? '${tx.category} • ${tx.walletName ?? ''} → ${tx.targetWalletName ?? ''}'
                                : '${tx.category} • ${tx.walletName ?? 'Dompet'}';

                            return Dismissible(
                              key: ValueKey(tx.id ?? tx.hashCode),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 16),
                                decoration: BoxDecoration(
                                  color: AppColors.error.withValues(alpha: 0.85),
                                  borderRadius: _dismissRadius,
                                ),
                                child: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.white,
                                ),
                              ),
                              onDismissed: (_) {
                                context
                                    .read<TransaksiBloc>()
                                    .add(DeleteTransaksiItem(tx));
                                context.read<HomeBloc>().add(LoadHomeData());
                                context
                                    .read<StatistikBloc>()
                                    .add(LoadStatistik());
                                context
                                    .read<AnggaranBloc>()
                                    .add(LoadAnggaran());
                              },
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: CircleAvatar(
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.08),
                                  child: Icon(
                                    CategoryHelper.iconFor(tx.category),
                                    size: 20,
                                    color: isIncome
                                        ? AppColors.incomeGreen
                                        : isTransfer
                                            ? AppColors.accentBlue
                                            : AppColors.onSurface,
                                  ),
                                ),
                                title: Text(
                                  tx.note?.isNotEmpty == true
                                      ? tx.note!
                                      : tx.category,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                                subtitle: Text(
                                  subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.onSurfaceMuted,
                                  ),
                                ),
                                trailing: Text(
                                  RupiahFormatter.formatSigned(
                                      tx.amount, tx.type),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: isIncome
                                        ? AppColors.incomeGreen
                                        : isTransfer
                                            ? AppColors.accentBlue
                                            : AppColors.onSurface,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  );
                }),
            ],
          );
        },
      ),
    );
  }

  String _resolveActiveFilter(TransaksiState state) {
    final dyn = state as dynamic;
    try {
      final val = dyn.selectedType;
      if (val is String && val.isNotEmpty) return val;
    } catch (_) {}
    try {
      final val = dyn.typeFilter;
      if (val is String && val.isNotEmpty) return val;
    } catch (_) {}
    try {
      final val = dyn.filterType;
      if (val is String && val.isNotEmpty) return val;
    } catch (_) {}
    return 'all';
  }

  Map<String, List<TransactionModel>> _groupByDate(
      List<TransactionModel> list) {
    final map = <String, List<TransactionModel>>{};
    for (final tx in list) {
      final parsed = DateTime.tryParse(tx.date);
      final label = parsed != null
          ? _groupDateFormat.format(parsed)
          : tx.date;
      map.putIfAbsent(label, () => []).add(tx);
    }
    return map;
  }
}

class _FilterChipPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  static final BorderRadius _chipRadius = BorderRadius.circular(999);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: _chipRadius,
          color: selected
              ? AppColors.primary
              : Colors.white.withValues(alpha: 0.06),
          border: Border.all(
            color: selected
                ? AppColors.accentBlue.withValues(alpha: 0.65)
                : Colors.white.withValues(alpha: 0.16),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.onSurface : AppColors.onSurfaceMuted,
          ),
        ),
      ),
    );
  }
}
