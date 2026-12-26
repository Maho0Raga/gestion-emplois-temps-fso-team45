import 'dart:io';

import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'core/db/app_database.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/app_local_datasource.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/groupe_repository_impl.dart';
import 'data/repositories/matiere_repository_impl.dart';
import 'data/repositories/salle_repository_impl.dart';
import 'data/repositories/seance_repository_impl.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/data_provider.dart';
import 'presentation/screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  await initializeDateFormatting('fr_FR', null);

  final db = AppDatabase.instance;
  final ds = AppLocalDataSource(db);
  final authRepo = AuthRepositoryImpl(ds);
  final groupeRepo = GroupeRepositoryImpl(ds);
  final matiereRepo = MatiereRepositoryImpl(ds);
  final salleRepo = SalleRepositoryImpl(ds);
  final seanceRepo = SeanceRepositoryImpl(ds);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(authRepo)),
        ChangeNotifierProvider(
          create: (_) => DataProvider(
            groupeRepo: groupeRepo,
            matiereRepo: matiereRepo,
            salleRepo: salleRepo,
            seanceRepo: seanceRepo,
            authRepo: authRepo,
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion Emplois du Temps',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const LoginScreen(),
    );
  }
}
