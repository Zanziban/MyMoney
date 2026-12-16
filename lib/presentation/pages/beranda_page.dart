import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/category_helper.dart';
import '../../core/utils/rupiah_formatter.dart';
import '../../core/widgets/glass_container.dart';
import '../../data/models/wallet_model.dart';
import '../../domain/repositories/finance_repository.dart';
import '../bloc/anggaran/anggaran_bloc.dart';
import '../bloc/anggaran/anggaran_event.dart';
import '../bloc/home/home_bloc.dart';
import '../bloc/home/home_event.dart';
import '../bloc/home/home_state.dart';
import '../bloc/statistik/statistik_bloc.dart';
import '../bloc/statistik/statistik_event.dart';
import '../bloc/transaksi/transaksi_bloc.dart';
import '../bloc/transaksi/transaksi_event.dart';
import 'tambah_transaksi_page.dart';

class BerandaPage extends StatelessWidget {
  final VoidCallback? onSeeAllTransactions;

  const BerandaPage({super.key, this.onSeeAllTransactions});

  static final DateFormat _shortDateFormat = DateFormat('d MMM', 'id_ID');

  static final Gradient _quickActionGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      const Color(0xFF1E448A).withValues(alpha: 0.30),
      Colors.white.withValues(alpha: 0.05),
      const Color(0xFF10182C).withValues(alpha: 0.28),
    ],
    stops: const [0.0, 0.52, 1.0],
  );

  static final Gradient _sheetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      const Color(0xFF1A3668).withValues(alpha: 0.55),
      const Color(0xFF10182C).withValues(alpha: 0.78),
      const Color(0xFF121318).withValues(alpha: 0.88),
    ],
  );

  static final Gradient _walletItemGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Colors.white.withValues(alpha: 0.10),
      Colors.white.withValues(alpha: 0.03),
    ],
  );

  static final Gradient _normalDialogGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      const Color(0xFF1F4282).withValues(alpha: 0.45),
      const Color(0xFF131A2E).withValues(alpha: 0.78),
      const Color(0xFF14151B).withValues(alpha: 0.88),
    ],
  );

  static final Gradient _dangerDialogGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      const Color(0xFF4A1822).withValues(alpha: 0.45),
      const Color(0xFF141824).withValues(alpha: 0.82),
      const Color(0xFF121318).withValues(alpha: 0.90),
    ],
  );

  static final Gradient _primaryButtonGradient = LinearGradient(
    colors: [
      AppColors.primary,
      AppColors.accentBlue.withValues(alpha: 0.85),
    ],
  );

  static final BorderRadius _progressRadius = BorderRadius.circular(999);
  static final BorderRadius _sheetRadius =
      const BorderRadius.vertical(top: Radius.circular(28));
  static final BorderRadius _dialogRadius = BorderRadius.circular(28);

  void _refreshAllBlocs(BuildContext context) {
    context.read<HomeBloc>().add(LoadHomeData());
    context.read<TransaksiBloc>().add(LoadTransaksi());
    context.read<StatistikBloc>().add(LoadStatistik());
    context.read<AnggaranBloc>().add(LoadAnggaran());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () async => _refreshAllBlocs(context),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 112),
              children: [
                const Center(
                  child: Text(
                    'My Money',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Saldo Kamu',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                    IconButton(
                      onPressed: () => context
                          .read<HomeBloc>()
                          .add(ToggleBalanceVisibility()),
                      icon: Icon(
                        state.isBalanceHidden
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 18,
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
                Text(
                  RupiahFormatter.format(
                    state.totalBalance,
                    hide: state.isBalanceHidden,
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 24),
                GlassContainer(
                  borderRadius: 28,
                  padding: const EdgeInsets.all(16),
                  gradient: _quickActionGradient,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _QuickActionItem(
                        icon: Icons.arrow_downward,
                        label: 'Pemasukan',
                        onTap: () => _openForm(context, 'income'),
                      ),
                      _QuickActionItem(
                        icon: Icons.arrow_upward,
                        label: 'Pengeluaran',
                        onTap: () => _openForm(context, 'expense'),
                      ),
                      _QuickActionItem(
                        icon: Icons.swap_horiz,
                        label: 'Transfer',
                        onTap: () =>
                            _openTransferSheet(context, state.wallets),
                      ),
                      _QuickActionItem(
                        icon: Icons.account_balance_wallet_outlined,
                        label: 'Dompet',
                        onTap: () =>
                            _openWalletsSheet(context, state.wallets),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                GlassContainer(
                  borderRadius: 24,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Text(
                              'Anggaran Bulan Ini',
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
                            '${(state.usageRatio * 100).round()}% terpakai',
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.onSurfaceMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              RupiahFormatter.format(state.budgetSpent),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'dari ${RupiahFormatter.format(state.budgetLimit)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.onSurfaceMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: _progressRadius,
                        child: LinearProgressIndicator(
                          value: state.usageRatio.clamp(0.0, 1.0),
                          minHeight: 10,
                          backgroundColor:
                              Colors.white.withValues(alpha: 0.10),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            state.usageRatio >= 0.9
                                ? AppColors.error
                                : AppColors.accentBlue,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sisa anggaran ${RupiahFormatter.format(state.remainingBudget)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.onSurfaceMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Transaksi Terakhir',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    TextButton(
                      onPressed: onSeeAllTransactions,
                      child: const Text(
                        'Lihat semua',
                        style: TextStyle(color: AppColors.accentBlue),
                      ),
                    ),
                  ],
                ),
                GlassContainer(
                  borderRadius: 24,
                  useBlur: false,
                  enableSpecularEdge: false,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: state.recentTransactions.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: Text(
                              'Belum ada transaksi',
                              style: TextStyle(color: AppColors.onSurfaceMuted),
                            ),
                          ),
                        )
                      : Column(
                          children: state.recentTransactions.map((tx) {
                            final isIncome = tx.type == 'income';
                            final isTransfer = tx.type == 'transfer';
                            final parsedDate = DateTime.tryParse(tx.date);
                            final dateLabel = parsedDate != null
                                ? _shortDateFormat.format(parsedDate)
                                : tx.date;

                            final subtitle = isTransfer
                                ? '$dateLabel • ${tx.walletName ?? ''} → ${tx.targetWalletName ?? ''}'
                                : '$dateLabel • ${tx.walletName ?? 'Dompet'}';

                            final amountColor = isIncome
                                ? AppColors.incomeGreen
                                : isTransfer
                                    ? AppColors.accentBlue
                                    : AppColors.error;

                            return ListTile(
                              key: ValueKey(tx.id ?? tx.hashCode),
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
                                          : AppColors.error,
                                ),
                              ),
                              title: Text(
                                tx.note?.isNotEmpty == true
                                    ? tx.note!
                                    : tx.category,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.onSurface,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              subtitle: Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.onSurfaceMuted,
                                  fontSize: 12,
                                ),
                              ),
                              trailing: Text(
                                RupiahFormatter.formatSigned(
                                    tx.amount, tx.type),
                                style: TextStyle(
                                  color: amountColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _openForm(BuildContext context, String initialType) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TambahTransaksiPage(initialType: initialType),
      ),
    );
    if (saved == true && context.mounted) {
      _refreshAllBlocs(context);
    }
  }

  void _openTransferSheet(
    BuildContext context,
    List<WalletModel> wallets,
  ) {
    if (wallets.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Minimal butuh 2 dompet untuk melakukan transfer.'),
        ),
      );
      return;
    }

    final repo = context.read<FinanceRepository>();
    int fromId = wallets.first.id ?? 0;
    int toId = wallets.firstWhere(
          (w) => (w.id ?? 0) != fromId,
          orElse: () => wallets.last,
        ).id ??
        0;
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.60),
      shape: RoundedRectangleBorder(borderRadius: _sheetRadius),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: _sheetGradient,
                  borderRadius: _sheetRadius,
                  border: Border(
                    top: BorderSide(
                      color: Colors.white.withValues(alpha: 0.22),
                      width: 1,
                    ),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          borderRadius: _progressRadius,
                        ),
                      ),
                    ),
                    const Text(
                      'Transfer Antar Dompet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: fromId,
                      dropdownColor: const Color(0xFF141B2D),
                      style: const TextStyle(color: AppColors.onSurface),
                      decoration: const InputDecoration(
                        labelText: 'Dari Dompet',
                        labelStyle: TextStyle(color: AppColors.onSurfaceMuted),
                      ),
                      items: wallets
                          .where((w) => w.id != null)
                          .map(
                            (w) => DropdownMenuItem<int>(
                              value: w.id!,
                              child: Text(
                                '${w.name} (${RupiahFormatter.format(w.balance)})',
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val == null || !ctx.mounted) return;
                        setModalState(() => fromId = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      value: toId,
                      dropdownColor: const Color(0xFF141B2D),
                      style: const TextStyle(color: AppColors.onSurface),
                      decoration: const InputDecoration(
                        labelText: 'Ke Dompet',
                        labelStyle: TextStyle(color: AppColors.onSurfaceMuted),
                      ),
                      items: wallets
                          .where((w) => w.id != null)
                          .map(
                            (w) => DropdownMenuItem<int>(
                              value: w.id!,
                              child: Text(
                                '${w.name} (${RupiahFormatter.format(w.balance)})',
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val == null || !ctx.mounted) return;
                        setModalState(() => toId = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    _GlassInputField(
                      controller: amountCtrl,
                      labelText: 'Nominal Transfer (Rp)',
                      hintText: '0',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    _GlassInputField(
                      controller: noteCtrl,
                      labelText: 'Catatan (opsional)',
                      hintText: 'Contoh: Top up e-wallet',
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            FocusManager.instance.primaryFocus?.unfocus();
                            Navigator.of(ctx).pop();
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
                            shape: RoundedRectangleBorder(
                              borderRadius: _progressRadius,
                            ),
                          ),
                          onPressed: () async {
                            final amount =
                                RupiahFormatter.parseInput(amountCtrl.text);
                            if (amount <= 0 || fromId == toId) return;
                            await repo.transferBetweenWallets(
                              fromWalletId: fromId,
                              toWalletId: toId,
                              amount: amount,
                              note: noteCtrl.text,
                            );
                            if (ctx.mounted) {
                              FocusManager.instance.primaryFocus?.unfocus();
                              Navigator.of(ctx).pop();
                            }
                            if (context.mounted) {
                              _refreshAllBlocs(context);
                            }
                          },
                          child: const Text(
                            'Transfer',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      Future.delayed(const Duration(milliseconds: 350), () {
        amountCtrl.dispose();
        noteCtrl.dispose();
      });
    });
  }

  void _openWalletsSheet(
    BuildContext context,
    List<WalletModel> initialWallets,
  ) {
    final repo = context.read<FinanceRepository>();
    List<WalletModel> wallets = List<WalletModel>.from(initialWallets);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      shape: RoundedRectangleBorder(borderRadius: _sheetRadius),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            Future<void> reloadWallets() async {
              final updated = await repo.getWallets();
              if (!ctx.mounted) return;
              setModalState(() => wallets = updated);
              if (context.mounted) {
                context.read<HomeBloc>().add(LoadHomeData());
              }
            }

            return Container(
              decoration: BoxDecoration(
                gradient: _sheetGradient,
                borderRadius: _sheetRadius,
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withValues(alpha: 0.22),
                    width: 1,
                  ),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: _progressRadius,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Kelola Dompet',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.28),
                          borderRadius: _progressRadius,
                          border: Border.all(
                            color: AppColors.accentBlue.withValues(alpha: 0.45),
                          ),
                        ),
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () async {
                            final changed = await _openWalletFormDialog(
                              ctx,
                              repo: repo,
                            );
                            if (changed == true) {
                              await reloadWallets();
                            }
                          },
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
                  const SizedBox(height: 14),
                  if (wallets.isEmpty)
                    GlassContainer(
                      borderRadius: 20,
                      useBlur: false,
                      enableSpecularEdge: false,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 22,
                      ),
                      child: const Center(
                        child: Text(
                          'Belum ada dompet. Tekan Tambah untuk membuat dompet.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.onSurfaceMuted),
                        ),
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(ctx).size.height * 0.55,
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: wallets.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                        itemBuilder: (_, idx) {
                          final w = wallets[idx];
                          return GlassContainer(
                            key: ValueKey(w.id ?? w.name),
                            borderRadius: 20,
                            useBlur: false,
                            enableSpecularEdge: false,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            gradient: _walletItemGradient,
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.accentBlue
                                        .withValues(alpha: 0.16),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.16),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.account_balance_wallet_rounded,
                                    color: AppColors.accentBlue,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        w.name,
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
                                        RupiahFormatter.format(w.balance),
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.onSurfaceMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                _GlassActionIconButton(
                                  tooltip: 'Edit Dompet',
                                  icon: Icons.edit_outlined,
                                  iconColor: AppColors.accentBlue,
                                  onTap: () async {
                                    final changed = await _openWalletFormDialog(
                                      ctx,
                                      repo: repo,
                                      wallet: w,
                                    );
                                    if (changed == true) {
                                      await reloadWallets();
                                    }
                                  },
                                ),
                                const SizedBox(width: 6),
                                _GlassActionIconButton(
                                  tooltip: 'Hapus Dompet',
                                  icon: Icons.delete_outline_rounded,
                                  iconColor: AppColors.error,
                                  onTap: w.id == null
                                      ? null
                                      : () async {
                                          final deleted =
                                              await _confirmDeleteWallet(
                                            ctx,
                                            repo: repo,
                                            wallet: w,
                                          );
                                          if (deleted == true) {
                                            await reloadWallets();
                                          }
                                        },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<bool?> _openWalletFormDialog(
    BuildContext context, {
    required FinanceRepository repo,
    WalletModel? wallet,
  }) async {
    final isEdit = wallet != null;
    final nameCtrl = TextEditingController(text: wallet?.name ?? '');
    final balanceCtrl = TextEditingController(
      text: wallet != null ? wallet.balance.toStringAsFixed(0) : '',
    );

    final result = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.60),
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: _normalDialogGradient,
              borderRadius: _dialogRadius,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.24),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isEdit ? 'Edit Dompet' : 'Tambah Dompet',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 16),
                _GlassInputField(
                  controller: nameCtrl,
                  labelText: 'Nama Dompet',
                  hintText: 'Contoh: Tunai, Bank, E-Wallet',
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 12),
                _GlassInputField(
                  controller: balanceCtrl,
                  labelText: isEdit ? 'Saldo Dompet (Rp)' : 'Saldo Awal (Rp)',
                  hintText: '0',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () async {
                        FocusManager.instance.primaryFocus?.unfocus();
                        await Future.delayed(const Duration(milliseconds: 50));
                        if (dialogCtx.mounted) {
                          Navigator.of(dialogCtx).pop(false);
                        }
                      },
                      child: const Text(
                        'Batal',
                        style: TextStyle(color: AppColors.onSurfaceMuted),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: _progressRadius,
                        gradient: _primaryButtonGradient,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: AppColors.onSurface,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: _progressRadius,
                          ),
                        ),
                        onPressed: () async {
                          final name = nameCtrl.text.trim();
                          if (name.isEmpty) return;
                          final balance =
                              RupiahFormatter.parseInput(balanceCtrl.text);

                          FocusManager.instance.primaryFocus?.unfocus();

                          if (isEdit && wallet.id != null) {
                            await repo.updateWallet(
                              id: wallet.id!,
                              name: name,
                              balance: balance,
                            );
                          } else {
                            await repo.insertWallet(
                              name: name,
                              balance: balance,
                            );
                          }

                          await Future.delayed(const Duration(milliseconds: 50));
                          if (dialogCtx.mounted) {
                            Navigator.of(dialogCtx).pop(true);
                          }
                        },
                        child: const Text(
                          'Simpan',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    Future.delayed(const Duration(milliseconds: 350), () {
      nameCtrl.dispose();
      balanceCtrl.dispose();
    });

    return result;
  }

  Future<bool?> _confirmDeleteWallet(
    BuildContext context, {
    required FinanceRepository repo,
    required WalletModel wallet,
  }) {
    if (wallet.id == null) return Future.value(false);

    return showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: _dangerDialogGradient,
              borderRadius: _dialogRadius,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.22),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Hapus Dompet?',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Dompet "${wallet.name}" dan transaksi terkait akan dihapus permanen.',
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
                        backgroundColor: AppColors.error,
                        foregroundColor: AppColors.onSurface,
                        shape: RoundedRectangleBorder(
                          borderRadius: _progressRadius,
                        ),
                      ),
                      onPressed: () async {
                        await repo.deleteWallet(wallet.id!);
                        if (dialogCtx.mounted) {
                          Navigator.of(dialogCtx).pop(true);
                        }
                      },
                      child: const Text(
                        'Hapus',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.08),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.16),
              ),
            ),
            child: Icon(
              icon,
              size: 22,
              color: AppColors.accentBlue,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassActionIconButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final Color iconColor;
  final VoidCallback? onTap;

  const _GlassActionIconButton({
    required this.tooltip,
    required this.icon,
    required this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.14),
            ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: onTap == null ? AppColors.onSurfaceMuted : iconColor,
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
  final TextInputType? keyboardType;
  final bool autofocus;
  final TextCapitalization textCapitalization;

  const _GlassInputField({
    required this.controller,
    required this.labelText,
    required this.hintText,
    this.keyboardType,
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labelText,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.onSurfaceMuted,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.16),
            ),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            autofocus: autofocus,
            textCapitalization: textCapitalization,
            style: const TextStyle(
              color: AppColors.onSurface,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: const TextStyle(
                color: AppColors.onSurfaceMuted,
                fontSize: 13,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),
      ],
    );
  }
}
