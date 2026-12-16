import 'dart:ui';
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
  static final DateFormat _dateFormat = DateFormat('d MMM yyyy', 'id_ID');
  static final BorderRadius _pillRadius = BorderRadius.circular(999);
  static final BorderRadius _compactTileRadius = BorderRadius.circular(16);

  static const List<IconData> _selectableIcons = [
    Icons.fastfood_rounded,
    Icons.local_cafe_rounded,
    Icons.restaurant_rounded,
    Icons.local_grocery_store_rounded,
    Icons.shopping_bag_rounded,
    Icons.checkroom_rounded,
    Icons.directions_car_rounded,
    Icons.two_wheeler_rounded,
    Icons.local_gas_station_rounded,
    Icons.train_rounded,
    Icons.flight_rounded,
    Icons.receipt_long_rounded,
    Icons.bolt_rounded,
    Icons.water_drop_rounded,
    Icons.wifi_rounded,
    Icons.home_rounded,
    Icons.medical_services_rounded,
    Icons.fitness_center_rounded,
    Icons.school_rounded,
    Icons.sports_esports_rounded,
    Icons.movie_rounded,
    Icons.payments_rounded,
    Icons.savings_rounded,
    Icons.category_rounded,
  ];

  final _amountController = TextEditingController(text: '0');
  final _noteController = TextEditingController();
  final Map<String, IconData> _customCategoryIcons = {};
  final Set<String> _hiddenCategories = {};

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  IconData _iconForLabel(String label) {
    return _customCategoryIcons[label] ?? CategoryHelper.iconFor(label);
  }

  bool _isBuiltInCategory(String label) {
    return CategoryHelper.allCategories.contains(label);
  }

  Future<void> _openAddCategoryDialog(BuildContext context) async {
    final nameController = TextEditingController();
    IconData selectedIcon = _selectableIcons.first;

    final result = await showDialog<(String, IconData)>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.78),
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xF519315C),
                          Color(0xFA101624),
                          Color(0xFC0D0F14),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.20),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Tambah Kategori',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0B0E16),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.16),
                            ),
                          ),
                          child: TextField(
                            controller: nameController,
                            textCapitalization: TextCapitalization.words,
                            style: const TextStyle(
                              color: AppColors.onSurface,
                              fontSize: 15,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Contoh: Ngopi, Kesehatan, Kos...',
                              hintStyle: TextStyle(
                                color: AppColors.onSurfaceMuted,
                                fontSize: 14,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(vertical: 8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Pilih Icon',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 188,
                          child: GridView.builder(
                            itemCount: _selectableIcons.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 6,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                              childAspectRatio: 1,
                            ),
                            itemBuilder: (_, idx) {
                              final iconData = _selectableIcons[idx];
                              final isSelected = iconData == selectedIcon;
                              return GestureDetector(
                                key: ValueKey('icon_choice_$idx'),
                                onTap: () => setDialogState(
                                    () => selectedIcon = iconData),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primaryContainer
                                        : const Color(0xFF141B2B),
                                    borderRadius: BorderRadius.circular(13),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.accentBlue
                                          : Colors.white.withValues(alpha: 0.14),
                                    ),
                                  ),
                                  child: Icon(
                                    iconData,
                                    size: 20,
                                    color: isSelected
                                        ? AppColors.accentBlue
                                        : AppColors.onSurfaceMuted,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                FocusManager.instance.primaryFocus?.unfocus();
                                Navigator.of(dialogCtx).pop();
                              },
                              child: const Text(
                                'Batal',
                                style: TextStyle(color: AppColors.onSurfaceMuted),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: AppColors.onSurface,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: _pillRadius,
                                ),
                              ),
                              onPressed: () {
                                final trimmed = nameController.text.trim();
                                if (trimmed.isEmpty) return;
                                FocusManager.instance.primaryFocus?.unfocus();
                                Navigator.of(dialogCtx)
                                    .pop((trimmed, selectedIcon));
                              },
                              child: const Text(
                                'Tambah',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    Future.delayed(const Duration(milliseconds: 350), () {
      nameController.dispose();
    });

    if (result != null && result.$1.isNotEmpty && mounted) {
      final createdCategory = result.$1;
      final pickedIcon = result.$2;

      setState(() {
        _hiddenCategories.remove(createdCategory);
        _customCategoryIcons[createdCategory] = pickedIcon;
      });
      context.read<TransactionFormBloc>().add(SelectCategory(createdCategory));
    }
  }

  Future<void> _confirmDeleteCategoryDialog(
    BuildContext context, {
    required String category,
    required List<String> currentVisibleCategories,
    required String currentSelectedCategory,
  }) async {
    final isBuiltIn = _isBuiltInCategory(category);

    final shouldDelete = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.78),
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xF53B1620),
                      Color(0xFA121622),
                      Color(0xFC0D0F14),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.20),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Hapus Kategori?',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      isBuiltIn
                          ? 'Kategori "$category" adalah kategori bawaan. Sembunyikan dari daftar form ini?'
                          : 'Kategori "$category" akan dihapus dari daftar kategori.',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(dialogCtx).pop(false),
                          child: const Text(
                            'Batal',
                            style: TextStyle(color: AppColors.onSurfaceMuted),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                AppColors.error.withValues(alpha: 0.9),
                            foregroundColor: AppColors.onSurface,
                            shape: RoundedRectangleBorder(
                              borderRadius: _pillRadius,
                            ),
                          ),
                          onPressed: () => Navigator.of(dialogCtx).pop(true),
                          child: Text(isBuiltIn ? 'Sembunyikan' : 'Hapus'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    if (shouldDelete == true && mounted) {
      final remaining =
          currentVisibleCategories.where((item) => item != category).toList();

      setState(() {
        _customCategoryIcons.remove(category);
        _hiddenCategories.add(category);
      });

      if (currentSelectedCategory == category) {
        final fallback = remaining.contains('Lainnya')
            ? 'Lainnya'
            : (remaining.isNotEmpty ? remaining.first : 'Lainnya');
        context.read<TransactionFormBloc>().add(SelectCategory(fallback));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final baseCategories = CategoryHelper.allCategories;
    final extraCategories = _customCategoryIcons.keys
        .where((k) => !baseCategories.contains(k))
        .toList();
    final categories = <String>[...baseCategories, ...extraCategories]
        .where((c) => !_hiddenCategories.contains(c))
        .toList();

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
                  useBlur: false,
                  enableSpecularEdge: false,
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
                  useBlur: false,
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
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: categories.length + 1,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: 0.92,
                  ),
                  itemBuilder: (context, index) {
                    if (index == categories.length) {
                      return GestureDetector(
                        key: const ValueKey('add_category_tile'),
                        onTap: () => _openAddCategoryDialog(context),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer
                                .withValues(alpha: 0.55),
                            borderRadius: _compactTileRadius,
                            border: Border.all(
                              color: AppColors.accentBlue.withValues(alpha: 0.5),
                            ),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_rounded,
                                size: 19,
                                color: AppColors.accentBlue,
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Tambah',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final label = categories[index];
                    final icon = _iconForLabel(label);
                    final selected = state.selectedCategory == label;
                    return GestureDetector(
                      key: ValueKey(label),
                      onTap: () => context
                          .read<TransactionFormBloc>()
                          .add(SelectCategory(label)),
                      onLongPress: () => _confirmDeleteCategoryDialog(
                        context,
                        category: label,
                        currentVisibleCategories: categories,
                        currentSelectedCategory: state.selectedCategory,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primaryContainer
                                  .withValues(alpha: 0.85)
                              : AppColors.surfaceContainer
                                  .withValues(alpha: 0.7),
                          borderRadius: _compactTileRadius,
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
                              size: 19,
                              color: selected
                                  ? AppColors.accentBlue
                                  : AppColors.onSurfaceMuted,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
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
                        key: ValueKey(wallet.id ?? wallet.name),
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
                              borderRadius: _compactTileRadius,
                              border: Border.all(
                                color: selected
                                    ? AppColors.accentBlue
                                    : AppColors.borderSubtle,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                wallet.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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
                  borderRadius: 24,
                  useBlur: false,
                  enableSpecularEdge: false,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Tanggal',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.onSurface,
                        ),
                      ),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.onSurface,
                        ),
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
                        icon: const Icon(
                          Icons.calendar_today,
                          size: 16,
                          color: AppColors.onSurface,
                        ),
                        label: Text(
                          _dateFormat.format(state.selectedDate),
                          style: const TextStyle(
                            color: AppColors.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                GlassContainer(
                  borderRadius: 20,
                  useBlur: false,
                  enableSpecularEdge: false,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: TextField(
                    controller: _noteController,
                    style: const TextStyle(color: AppColors.onSurface),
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
                        borderRadius: _pillRadius,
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

  static final BorderRadius _tabRadius = BorderRadius.circular(999);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: _tabRadius,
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
