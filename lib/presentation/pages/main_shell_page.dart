import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/widgets/floating_navbar.dart';
import '../../core/widgets/glass_ambient_background.dart';
import '../bloc/anggaran/anggaran_bloc.dart';
import '../bloc/anggaran/anggaran_event.dart';
import '../bloc/home/home_bloc.dart';
import '../bloc/home/home_event.dart';
import '../bloc/statistik/statistik_bloc.dart';
import '../bloc/statistik/statistik_event.dart';
import '../bloc/transaksi/transaksi_bloc.dart';
import '../bloc/transaksi/transaksi_event.dart';
import 'anggaran_page.dart';
import 'beranda_page.dart';
import 'statistik_page.dart';
import 'transaksi_page.dart';

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _currentIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      BerandaPage(
        onSeeAllTransactions: () => _switchTab(1),
      ),
      const TransaksiPage(),
      const StatistikPage(),
      const AnggaranPage(),
    ];
  }

  void _switchTab(int index) {
    final isSameTab = _currentIndex == index;
    if (!isSameTab) {
      setState(() => _currentIndex = index);
    }
    if (index == 0) context.read<HomeBloc>().add(LoadHomeData());
    if (index == 1) context.read<TransaksiBloc>().add(LoadTransaksi());
    if (index == 2) context.read<StatistikBloc>().add(LoadStatistik());
    if (index == 3) context.read<AnggaranBloc>().add(LoadAnggaran());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: GlassAmbientBackground(
        child: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
      ),
      bottomNavigationBar: FloatingNavbar(
        currentIndex: _currentIndex,
        onTap: _switchTab,
      ),
    );
  }
}
