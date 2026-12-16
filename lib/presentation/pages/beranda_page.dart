import 'dart:ui';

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
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF1E448A).withValues(alpha: 0.30),
                      Colors.white.withValues(alpha: 0.05),
                      const Color(0xFF10182C).withValues(alpha: 0.28),
                    ],
                    stops: const [0.0, 0.52, 1.0],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _QuickActionItem(
                        icon: Icons.arrow_downward,
                        label: 'Pemasukan',
                        filledPrimary: true,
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
                        borderRadius: BorderRadius.circular(999),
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
                                ? DateFormat('d MMM', 'id_ID').format(parsedDate)
                                : tx.date;

                            final subtitle = isTransfer
                                ? '$dateLabel • ${tx.walletName ?? ''} → ${tx.targetWalletName ?? ''}'
                                : '$dateLabel • ${tx.walletName ?? 'Dompet'}';

                            return ListTile(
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
                                  color: isIncome
                                      ? AppColors.incomeGreen
                                      : isTransfer
                                          ? AppColors.accentBlue
                                          : AppColors.onSurface,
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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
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

            return ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF1A3668).withValues(alpha: 0.55),
                        const Color(0xFF10182C).withValues(alpha: 0.78),
                        const Color(0xFF121318).withValues(alpha: 0.88),
                      ],
                    ),
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(28)),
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
                            borderRadius: BorderRadius.circular(999),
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
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.accentBlue
                                    .withValues(alpha: 0.45),
                              ),
                            ),
                            child: TextButton.icon(
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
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
                                borderRadius: 20,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.white.withValues(alpha: 0.10),
                                    Colors.white.withValues(alpha: 0.03),
                                  ],
                                ),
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
                                          color: Colors.white
                                              .withValues(alpha: 0.16),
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
                                        final changed =
                                            await _openWalletFormDialog(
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
                ),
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
  }) {
    final isEdit = wallet != null;
    final nameCtrl = TextEditingController(text: wallet?.name ?? '');
    final balanceCtrl = TextEditingController(
      text: wallet != null
          ? RupiahFormatter.formatPlainNumber(wallet.balance)
          : '',
    );

    return showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.60),
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF1F4282).withValues(alpha: 0.45),
                      const Color(0xFF131A2E).withValues(alpha: 0.78),
                      const Color(0xFF14151B).withValues(alpha: 0.88),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(28),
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
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 12),
                    _GlassInputField(
                      controller: balanceCtrl,
                      labelText:
                          isEdit ? 'Saldo Dompet (Rp)' : 'Saldo Awal (Rp)',
                      hintText: '0',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () =>
                              Navigator.of(dialogCtx).pop(false),
                          child: const Text(
                            'Batal',
                            style: TextStyle(color: AppColors.onSurfaceMuted),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          decoration: BoxDecoration(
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
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            onPressed: () async {
                              final name = nameCtrl.text.trim();
                              if (name.isEmpty) return;
                              final balance =
                                  RupiahFormatter.parseInput(balanceCtrl.text);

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
            ),
          ),
        );
      },
    );
  }

  Future<bool?> _confirmDeleteWallet(
    BuildContext context, {
    required FinanceRepository repo,
    required WalletModel wallet,
  }) {
    return showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.60),
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF4A1822).withValues(alpha: 0.45),
                      const Color(0xFF141824).withValues(alpha: 0.82),
                      const Color(0xFF121318).withValues(alpha: 0.90),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                    width: 1,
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
                      'Dompet "${wallet.name}" akan dihapus permanen dari penyimpanan lokal.',
                      style: const TextStyle(color: AppColors.onSurfaceMuted),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () =>
                              Navigator.of(dialogCtx).pop(false),
                          child: const Text(
                            'Batal',
                            style: TextStyle(color: AppColors.onSurfaceMuted),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                AppColors.error.withValues(alpha: 0.85),
                            foregroundColor: AppColors.onSurface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          onPressed: () async {
                            if (wallet.id != null) {
                              await repo.deleteWallet(wallet.id!);
                            }
                            if (dialogCtx.mounted) {
                              Navigator.of(dialogCtx).pop(true);
                            }
                          },
                          child: const Text('Hapus'),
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
  }

  void _openTransferSheet(BuildContext context, List<WalletModel> wallets) {
    final validWallets = wallets.where((w) => w.id != null).toList();
    if (validWallets.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Minimal butuh 2 dompet untuk transfer antar dompet.'),
        ),
      );
      return;
    }

    int fromId = validWallets.first.id!;
    int toId = validWallets[1].id!;
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF1A3668).withValues(alpha: 0.55),
                        const Color(0xFF10182C).withValues(alpha: 0.78),
                        const Color(0xFF121318).withValues(alpha: 0.88),
                      ],
                    ),
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(28)),
                    border: Border(
                      top: BorderSide(
                        color: Colors.white.withValues(alpha: 0.22),
                        width: 1,
                      ),
                    ),
                  ),
                  padding: EdgeInsets.fromLTRB(
                    20,
                    14,
                    20,
                    MediaQuery.of(ctx).viewInsets.bottom + 24,
                  ),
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
                            borderRadius: BorderRadius.circular(999),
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
                      Row(
                        children: [
                          Expanded(
                            child: _GlassDropdownField(
                              labelText: 'Dari',
                              value: fromId,
                              items: validWallets
                                  .map(
                                    (w) => DropdownMenuItem<int>(
                                      value: w.id!,
                                      child: Text(
                                        w.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setModalState(() => fromId = val);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _GlassDropdownField(
                              labelText: 'Ke',
                              value: toId,
                              items: validWallets
                                  .map(
                                    (w) => DropdownMenuItem<int>(
                                      value: w.id!,
                                      child: Text(
                                        w.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setModalState(() => toId = val);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _GlassInputField(
                        controller: amountCtrl,
                        labelText: 'Nominal Transfer (Rp)',
                        hintText: '100.000',
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 12),
                      _GlassInputField(
                        controller: noteCtrl,
                        labelText: 'Catatan (opsional)',
                        hintText: 'Tulis catatan transfer...',
                        textCapitalization: TextCapitalization.sentences,
                      ),
                      const SizedBox(height: 20),
                      Container(
                        decoration: BoxDecoration(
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
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: AppColors.onSurface,
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          onPressed: () async {
                            final amount =
                                RupiahFormatter.parseInput(amountCtrl.text);
                            if (amount <= 0 || fromId == toId) return;
                            await context
                                .read<FinanceRepository>()
                                .transferBetweenWallets(
                                  fromWalletId: fromId,
                                  toWalletId: toId,
                                  amount: amount,
                                  note: noteCtrl.text,
                                );
                            if (ctx.mounted) Navigator.of(ctx).pop();
                            if (context.mounted) _refreshAllBlocs(context);
                          },
                          child: const Text(
                            'Transfer Sekarang',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _GlassDropdownField extends StatelessWidget {
  final String labelText;
  final int value;
  final List<DropdownMenuItem<int>> items;
  final ValueChanged<int?> onChanged;

  const _GlassDropdownField({
    required this.labelText,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.16),
          width: 1,
        ),
      ),
      child: DropdownButtonFormField<int>(
        initialValue: value,
        isExpanded: true,
        dropdownColor: const Color(0xFF141B2D),
        style: const TextStyle(
          color: AppColors.onSurface,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: const TextStyle(
            color: AppColors.onSurfaceMuted,
            fontSize: 12,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          isDense: true,
        ),
        items: items,
        onChanged: onChanged,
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
  final TextCapitalization textCapitalization;

  const _GlassInputField({
    required this.controller,
    required this.labelText,
    required this.hintText,
    this.autofocus = false,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.16),
          width: 1,
        ),
      ),
      child: TextField(
        controller: controller,
        autofocus: autofocus,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization,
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
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.16),
            ),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
      ),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool filledPrimary;
  final VoidCallback onTap;

  const _QuickActionItem({
    required this.icon,
    required this.label,
    this.filledPrimary = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: filledPrimary
                  ? AppColors.primary
                  : Colors.white.withValues(alpha: 0.10),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.22),
              ),
            ),
            child: Icon(icon, size: 22, color: AppColors.onSurface),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: filledPrimary
                  ? AppColors.onSurface
                  : AppColors.onSurfaceMuted,
            ),
          ),
        ],
      ),
    );
  }
}
