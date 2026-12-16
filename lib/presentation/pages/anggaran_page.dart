import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/category_helper.dart';
import '../../core/utils/rupiah_formatter.dart';
import '../../core/widgets/glass_container.dart';
import '../../core/widgets/month_selector_pill.dart';
import '../bloc/anggaran/anggaran_bloc.dart';
import '../bloc/anggaran/anggaran_event.dart';
import '../bloc/anggaran/anggaran_state.dart';
import '../bloc/home/home_bloc.dart';
import '../bloc/home/home_event.dart';

class AnggaranPage extends StatelessWidget {
  const AnggaranPage({super.key});

  static final Gradient _totalCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      const Color(0xFF1E448A).withValues(alpha: 0.34),
      const Color(0xFF10182C).withValues(alpha: 0.52),
      const Color(0xFF14151B).withValues(alpha: 0.68),
    ],
  );

  static final Gradient _categoryCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Colors.white.withValues(alpha: 0.08),
      Colors.white.withValues(alpha: 0.03),
    ],
  );

  static final BoxDecoration _addButtonDecoration = BoxDecoration(
    color: AppColors.primary.withValues(alpha: 0.28),
    borderRadius: BorderRadius.circular(999),
    border: Border.all(
      color: AppColors.accentBlue.withValues(alpha: 0.45),
    ),
  );

  static final BorderRadius _progressRadius = BorderRadius.circular(999);

  void _saveAndRefresh(
    BuildContext context, {
    required double totalLimit,
    required Map<String, double> categoryLimits,
  }) {
    context.read<AnggaranBloc>().add(
          SaveAnggaranSettings(
            totalLimit: totalLimit,
            categoryLimits: categoryLimits,
          ),
        );
    context.read<HomeBloc>().add(LoadHomeData());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BlocBuilder<AnggaranBloc, AnggaranState>(
        builder: (context, state) {
          final isOverTotal =
              state.totalLimit > 0 && state.totalSpent > state.totalLimit;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 112),
            children: [
              const Center(
                child: Text(
                  'Anggaran',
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
                      .read<AnggaranBloc>()
                      .add(ChangeAnggaranMonth(m)),
                ),
              ),
              const SizedBox(height: 20),

              // Kartu Total Anggaran Bulanan + Edit & Hapus
              GlassContainer(
                borderRadius: 24,
                padding: const EdgeInsets.all(20),
                gradient: _totalCardGradient,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Total Anggaran Bulanan',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${(state.totalRatio * 100).round()}%',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _GlassMiniButton(
                          tooltip: 'Edit Total Anggaran',
                          icon: Icons.edit_outlined,
                          iconColor: AppColors.accentBlue,
                          onTap: () =>
                              _openTotalBudgetGlassPopup(context, state),
                        ),
                        if (state.totalLimit > 0) ...[
                          const SizedBox(width: 6),
                          _GlassMiniButton(
                            tooltip: 'Hapus Total Anggaran',
                            icon: Icons.delete_outline_rounded,
                            iconColor: AppColors.error,
                            onTap: () =>
                                _confirmDeleteTotalBudget(context, state),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            RupiahFormatter.format(state.totalSpent),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'dari ${RupiahFormatter.format(state.totalLimit)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.onSurfaceMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: _progressRadius,
                      child: LinearProgressIndicator(
                        value: state.totalRatio,
                        minHeight: 12,
                        backgroundColor: Colors.white.withValues(alpha: 0.10),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isOverTotal ? AppColors.error : AppColors.accentBlue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      isOverTotal
                          ? 'Melebihi anggaran sebesar ${RupiahFormatter.format(state.totalSpent - state.totalLimit)}'
                          : 'Sisa anggaran ${RupiahFormatter.format(state.totalRemaining)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isOverTotal
                            ? AppColors.error
                            : AppColors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Header Anggaran per Kategori + Tombol Tambah
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Anggaran per Kategori',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurface,
                    ),
                  ),
                  Container(
                    decoration: _addButtonDecoration,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () =>
                          _openAddOrEditCategoryGlassPopup(context, state),
                      icon: const Icon(
                        Icons.add_rounded,
                        size: 18,
                        color: AppColors.accentBlue,
                      ),
                      label: const Text(
                        'Tambah',
                        style: TextStyle(
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              ...state.categoryBudgets.map((b) {
                final hasLimit = b.limitAmount > 0;
                return Padding(
                  key: ValueKey(b.category),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassContainer(
                    borderRadius: 20,
                    padding: const EdgeInsets.all(16),
                    useBlur: false,
                    enableSpecularEdge: false,
                    gradient: _categoryCardGradient,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    AppColors.accentBlue.withValues(alpha: 0.14),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.14),
                                ),
                              ),
                              child: Icon(
                                CategoryHelper.iconFor(b.category),
                                size: 18,
                                color: AppColors.accentBlue,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b.category,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    hasLimit
                                        ? '${RupiahFormatter.format(b.spentAmount)} / ${RupiahFormatter.format(b.limitAmount)}'
                                        : '${RupiahFormatter.format(b.spentAmount)} • Belum ada anggaran',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.onSurfaceMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _GlassMiniButton(
                              tooltip:
                                  hasLimit ? 'Edit Anggaran' : 'Atur Anggaran',
                              icon: hasLimit
                                  ? Icons.edit_outlined
                                  : Icons.add_rounded,
                              iconColor: AppColors.accentBlue,
                              onTap: () => _openAddOrEditCategoryGlassPopup(
                                context,
                                state,
                                initialCategory: b.category,
                                initialLimit: b.limitAmount,
                              ),
                            ),
                            if (hasLimit) ...[
                              const SizedBox(width: 6),
                              _GlassMiniButton(
                                tooltip: 'Hapus Anggaran',
                                icon: Icons.delete_outline_rounded,
                                iconColor: AppColors.error,
                                onTap: () => _confirmDeleteCategoryBudget(
                                  context,
                                  state,
                                  category: b.category,
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (hasLimit) ...[
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: _progressRadius,
                            child: LinearProgressIndicator(
                              value: b.usageRatio,
                              minHeight: 8,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.10),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                b.isOverBudget
                                    ? AppColors.error
                                    : AppColors.incomeGreen,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openTotalBudgetGlassPopup(
    BuildContext context,
    AnggaranState state,
  ) async {
    final totalCtrl = TextEditingController(
      text: state.totalLimit > 0
          ? RupiahFormatter.formatPlainNumber(state.totalLimit)
          : '',
    );

    await showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.60),
      builder: (dialogCtx) {
        return _GlassPopupShell(
          title: state.totalLimit > 0
              ? 'Edit Total Anggaran'
              : 'Tambah Total Anggaran',
          subtitle: 'Atur batas pengeluaran bulanan keseluruhan.',
          children: [
            _GlassInputField(
              controller: totalCtrl,
              labelText: 'Total Anggaran Bulan Ini (Rp)',
              hintText: 'Contoh: 2.500.000',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () async {
                    FocusManager.instance.primaryFocus?.unfocus();
                    await Future.delayed(const Duration(milliseconds: 50));
                    if (dialogCtx.mounted) {
                      Navigator.of(dialogCtx).pop();
                    }
                  },
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: AppColors.onSurfaceMuted),
                  ),
                ),
                const SizedBox(width: 8),
                _GlassPrimaryButton(
                  label: 'Simpan',
                  onPressed: () async {
                    final newTotal = RupiahFormatter.parseInput(totalCtrl.text);
                    final catLimits = <String, double>{
                      for (final b in state.categoryBudgets)
                        b.category: b.limitAmount,
                    };
                    FocusManager.instance.primaryFocus?.unfocus();
                    _saveAndRefresh(
                      context,
                      totalLimit: newTotal,
                      categoryLimits: catLimits,
                    );
                    await Future.delayed(const Duration(milliseconds: 50));
                    if (dialogCtx.mounted) {
                      Navigator.of(dialogCtx).pop();
                    }
                  },
                ),
              ],
            ),
          ],
        );
      },
    );

    Future.delayed(const Duration(milliseconds: 350), totalCtrl.dispose);
  }

  Future<void> _openAddOrEditCategoryGlassPopup(
    BuildContext context,
    AnggaranState state, {
    String? initialCategory,
    double initialLimit = 0,
  }) async {
    final categories = CategoryHelper.expenseCategories;
    String selectedCat = initialCategory ?? categories.first;
    final limitCtrl = TextEditingController(
      text: initialLimit > 0
          ? RupiahFormatter.formatPlainNumber(initialLimit)
          : '',
    );

    await showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.60),
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return _GlassPopupShell(
              title: initialLimit > 0
                  ? 'Edit Anggaran Kategori'
                  : 'Tambah Anggaran Kategori',
              subtitle: 'Pilih kategori dan tentukan batas anggaran.',
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                  child: DropdownButtonFormField<String>(
                    initialValue: selectedCat,
                    isExpanded: true,
                    dropdownColor: const Color(0xFF141B2D),
                    style: const TextStyle(
                      color: AppColors.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      labelStyle: TextStyle(
                        color: AppColors.onSurfaceMuted,
                        fontSize: 12,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                    ),
                    items: categories
                        .map(
                          (cat) => DropdownMenuItem<String>(
                            value: cat,
                            child: Text(cat),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val == null || !ctx.mounted) return;
                      setDialogState(() {
                        selectedCat = val;
                        final existing = state.categoryBudgets
                            .where((item) => item.category == val)
                            .firstOrNull;
                        if (existing != null) {
                          limitCtrl.text = existing.limitAmount > 0
                              ? RupiahFormatter.formatPlainNumber(
                                  existing.limitAmount)
                              : '';
                        }
                      });
                    },
                  ),
                ),
                const SizedBox(height: 12),
                _GlassInputField(
                  controller: limitCtrl,
                  labelText: 'Batas Anggaran (Rp)',
                  hintText: 'Contoh: 500.000',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () async {
                        FocusManager.instance.primaryFocus?.unfocus();
                        await Future.delayed(const Duration(milliseconds: 50));
                        if (dialogCtx.mounted) {
                          Navigator.of(dialogCtx).pop();
                        }
                      },
                      child: const Text(
                        'Batal',
                        style: TextStyle(color: AppColors.onSurfaceMuted),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _GlassPrimaryButton(
                      label: 'Simpan',
                      onPressed: () async {
                        final parsed = RupiahFormatter.parseInput(limitCtrl.text);
                        final updatedMap = <String, double>{
                          for (final b in state.categoryBudgets)
                            b.category: b.category == selectedCat
                                ? parsed
                                : b.limitAmount,
                        };
                        FocusManager.instance.primaryFocus?.unfocus();
                        _saveAndRefresh(
                          context,
                          totalLimit: state.totalLimit,
                          categoryLimits: updatedMap,
                        );
                        await Future.delayed(const Duration(milliseconds: 50));
                        if (dialogCtx.mounted) {
                          Navigator.of(dialogCtx).pop();
                        }
                      },
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );

    Future.delayed(const Duration(milliseconds: 350), limitCtrl.dispose);
  }

  Future<void> _confirmDeleteCategoryBudget(
    BuildContext context,
    AnggaranState state, {
    required String category,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.60),
      builder: (dialogCtx) {
        return _GlassPopupShell(
          title: 'Hapus Anggaran?',
          subtitle: 'Batas anggaran untuk kategori "$category" akan dihapus.',
          isDanger: true,
          children: [
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: AppColors.onSurfaceMuted),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error.withValues(alpha: 0.88),
                    foregroundColor: AppColors.onSurface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  onPressed: () {
                    final updatedMap = <String, double>{
                      for (final b in state.categoryBudgets)
                        b.category: b.category == category ? 0.0 : b.limitAmount,
                    };
                    _saveAndRefresh(
                      context,
                      totalLimit: state.totalLimit,
                      categoryLimits: updatedMap,
                    );
                    Navigator.of(dialogCtx).pop();
                  },
                  child: const Text('Hapus'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDeleteTotalBudget(
    BuildContext context,
    AnggaranState state,
  ) {
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.60),
      builder: (dialogCtx) {
        return _GlassPopupShell(
          title: 'Hapus Total Anggaran?',
          subtitle: 'Total anggaran bulanan akan direset menjadi Rp 0.',
          isDanger: true,
          children: [
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: AppColors.onSurfaceMuted),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error.withValues(alpha: 0.88),
                    foregroundColor: AppColors.onSurface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  onPressed: () {
                    final catLimits = <String, double>{
                      for (final b in state.categoryBudgets)
                        b.category: b.limitAmount,
                    };
                    _saveAndRefresh(
                      context,
                      totalLimit: 0.0,
                      categoryLimits: catLimits,
                    );
                    Navigator.of(dialogCtx).pop();
                  },
                  child: const Text('Hapus'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _GlassPopupShell extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool isDanger;
  final List<Widget> children;

  const _GlassPopupShell({
    required this.title,
    this.subtitle,
    this.isDanger = false,
    required this.children,
  });

  static final Gradient _normalGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      const Color(0xFF1F4282).withValues(alpha: 0.45),
      const Color(0xFF131A2E).withValues(alpha: 0.78),
      const Color(0xFF14151B).withValues(alpha: 0.88),
    ],
  );

  static final Gradient _dangerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      const Color(0xFF4A1822).withValues(alpha: 0.48),
      const Color(0xFF141824).withValues(alpha: 0.82),
      const Color(0xFF121318).withValues(alpha: 0.90),
    ],
  );

  static final BorderRadius _popupRadius = BorderRadius.circular(28);
  static final Border _popupBorder = Border.all(
    color: Colors.white.withValues(alpha: 0.24),
    width: 1,
  );

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: ClipRRect(
        borderRadius: _popupRadius,
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: isDanger ? _dangerGradient : _normalGradient,
            borderRadius: _popupRadius,
            border: _popupBorder,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceMuted,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassInputField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final String hintText;
  final bool autofocus;
  final TextInputType? keyboardType;

  const _GlassInputField({
    required this.controller,
    required this.labelText,
    required this.hintText,
    this.autofocus = false,
    this.keyboardType,
  });

  static final BoxDecoration _fieldDecoration = BoxDecoration(
    color: Colors.white.withValues(alpha: 0.06),
    borderRadius: BorderRadius.circular(18),
    border: Border.all(
      color: Colors.white.withValues(alpha: 0.16),
      width: 1,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: _fieldDecoration,
      child: TextField(
        controller: controller,
        autofocus: autofocus,
        keyboardType: keyboardType,
        style: const TextStyle(
          color: AppColors.onSurface,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          labelText: labelText,
          hintText: hintText,
          labelStyle: const TextStyle(
            color: AppColors.onSurfaceMuted,
            fontSize: 12,
          ),
          hintStyle: TextStyle(
            color: AppColors.onSurfaceMuted.withValues(alpha: 0.7),
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }
}

class _GlassPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _GlassPrimaryButton({
    required this.label,
    required this.onPressed,
  });

  static final BoxDecoration _buttonDecoration = BoxDecoration(
    borderRadius: BorderRadius.circular(999),
    gradient: LinearGradient(
      colors: [
        AppColors.primary,
        AppColors.accentBlue.withValues(alpha: 0.85),
      ],
    ),
    border: Border.all(
      color: Colors.white.withValues(alpha: 0.25),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _buttonDecoration,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: AppColors.onSurface,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _GlassMiniButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _GlassMiniButton({
    required this.tooltip,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  static final BoxDecoration _miniDecoration = BoxDecoration(
    color: Colors.white.withValues(alpha: 0.07),
    borderRadius: BorderRadius.circular(10),
    border: Border.all(
      color: Colors.white.withValues(alpha: 0.14),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: _miniDecoration,
          child: Icon(
            icon,
            size: 17,
            color: iconColor,
          ),
        ),
      ),
    );
  }
}
