import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:schedule_generator/presentation/screens/weekly_schedule_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  _useDesktopDatabase();

  runApp(const ProviderScope(child: MainApp()));
}

/// Плагин sqflite разговаривает с Android и iOS.
/// На компьютере тот же API работает через sqflite_common_ffi,
/// иначе открытие `schedule.db` падает ещё до чтения JSON.
void _useDesktopDatabase() {
  if (kIsWeb) return;
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Расписание Политеха',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigoAccent),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const WeeklyScheduleScreen(),
    );
  }
}
