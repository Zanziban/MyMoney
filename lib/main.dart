import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'core/theme/app_theme.dart';
import 'data/datasources/local_database.dart';
import 'data/repositories/finance_repository_impl.dart';
import 'domain/repositories/finance_repository.dart';
import 'presentation/bloc/anggaran/anggaran_bloc.dart';
import 'presentation/bloc/anggaran/anggaran_event.dart';
import 'presentation/bloc/home/home_bloc.dart';
import 'presentation/bloc/home/home_event.dart';
import 'presentation/bloc/statistik/statistik_bloc.dart';
import 'presentation/bloc/statistik/statistik_event.dart';
import 'presentation/bloc/transaksi/transaksi_bloc.dart';
import 'presentation/bloc/transaksi/transaksi_event.dart';
import 'presentation/pages/main_shell_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  await LocalDatabase.instance.database;

  final FinanceRepository repository =
      FinanceRepositoryImpl(LocalDatabase.instance);

  runApp(
    RepositoryProvider<FinanceRepository>.value(
      value: repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<HomeBloc>(
            create: (_) => HomeBloc(repository)..add(LoadHomeData()),
          ),
          BlocProvider<TransaksiBloc>(
            create: (_) => TransaksiBloc(repository)..add(LoadTransaksi()),
          ),
          BlocProvider<StatistikBloc>(
            create: (_) => StatistikBloc(repository)..add(LoadStatistik()),
          ),
          BlocProvider<AnggaranBloc>(
            create: (_) => AnggaranBloc(repository)..add(LoadAnggaran()),
          ),
        ],
        child: const MyMoneyApp(),
      ),
    ),
  );
}

class MyMoneyApp extends StatelessWidget {
  const MyMoneyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Money',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const MainShellPage(),
    );
  }
}
