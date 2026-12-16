import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/category_helper.dart';
import '../../core/utils/rupiah_formatter.dart';
import '../../core/widgets/glass_container.dart';
import '../../core/widgets/month_selector_pill.dart';
import '../bloc/statistik/statistik_bloc.dart';
import '../bloc/statistik/statistik_event.dart';
import '../bloc/statistik/statistik_state.dart';

class StatistikPage extends StatelessWidget {
  const StatistikPage({super.key});

  static final BorderRadius _cardRadius = BorderRadius.circular(24);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BlocBuilder<StatistikBloc, StatistikState>(
        builder: (context, state) {
          final entries = state.expenseByCategory.entries.toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 112),
            children: [
              const Center(
                child: Text(
                  'Statistik',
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
                      .read<StatistikBloc>()
                      .add(ChangeStatistikMonth(m)),
                ),
              ),
              const SizedBox(height: 20),

              // Income vs Expense Summary Cards
              Row(
                children: [
                  Expanded(
                    child: GlassContainer(
                      borderRadius: 24,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.arrow_downward_rounded,
                                  size: 16, color: AppColors.incomeGreen),
                              SizedBox(width: 6),
                              Text(
                                'Pemasukan',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.onSurfaceMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            RupiahFormatter.format(state.totalIncome),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.incomeGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlassContainer(
                      borderRadius: 24,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.arrow_upward_rounded,
                                  size: 16, color: AppColors.error),
                              SizedBox(width: 6),
                              Text(
                                'Pengeluaran',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.onSurfaceMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            RupiahFormatter.format(state.totalExpense),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Donut Chart Card
              GlassContainer(
                borderRadius: 24,
                useBlur: false,
                enableSpecularEdge: false,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pengeluaran per Kategori',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (entries.isEmpty || state.totalExpense <= 0)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: Text(
                            'Belum ada data pengeluaran bulan ini',
                            style: TextStyle(color: AppColors.onSurfaceMuted),
                          ),
                        ),
                      )
                    else
                      SizedBox(
                        height: 210,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            PieChart(
                              PieChartData(
                                sectionsSpace: 3,
                                centerSpaceRadius: 58,
                                sections: List.generate(entries.length, (i) {
                                  final e = entries[i];
                                  final color = AppColors.chartPalette[
                                      i % AppColors.chartPalette.length];
                                  return PieChartSectionData(
                                    color: color,
                                    value: e.value,
                                    title: '',
                                    radius: 26,
                                  );
                                }),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'Total Keluar',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.onSurfaceMuted,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  RupiahFormatter.format(state.totalExpense),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Top Categories Breakdown
              const Text(
                'Kategori Teratas',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              if (entries.isEmpty)
                GlassContainer(
                  borderRadius: 24,
                  useBlur: false,
                  enableSpecularEdge: false,
                  padding: const EdgeInsets.all(20),
                  child: const Center(
                    child: Text(
                      'Belum ada kategori tercatat',
                      style: TextStyle(color: AppColors.onSurfaceMuted),
                    ),
                  ),
                )
              else
                GlassContainer(
                  borderRadius: 24,
                  useBlur: false,
                  enableSpecularEdge: false,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    children: List.generate(entries.length, (i) {
                      final entry = entries[i];
                      final color = AppColors
                          .chartPalette[i % AppColors.chartPalette.length];
                      final pct = state.totalExpense <= 0
                          ? 0
                          : ((entry.value / state.totalExpense) * 100).round();

                      return ListTile(
                        key: ValueKey(entry.key),
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: color.withValues(alpha: 0.18),
                          child: Icon(
                            CategoryHelper.iconFor(entry.key),
                            size: 20,
                            color: color,
                          ),
                        ),
                        title: Text(
                          entry.key,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          '$pct% dari total pengeluaran',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                        trailing: Text(
                          RupiahFormatter.format(entry.value),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    }),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
