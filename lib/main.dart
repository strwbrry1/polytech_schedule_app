import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:schedule_generator/presentation/providers/settings_provider.dart';
import 'package:schedule_generator/presentation/screens/weekly_schedule_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  _useDesktopDatabase();

  runApp(const ProviderScope(child: MainApp()));
}

void _useDesktopDatabase() {
  if (kIsWeb) return;

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
}

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);

    return settingsAsync.when(
      data: (settings) {
        return MaterialApp(
          title: 'Расписание',

          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigoAccent),
            useMaterial3: true,
          ),

          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.indigoAccent,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),

          themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,

          debugShowCheckedModeBanner: false,
          home: const WeeklyScheduleScreen(),
        );
      },

      loading: () {
        return const MaterialApp(
          home: Scaffold(body: Center(child: CircularProgressIndicator())),
        );
      },

      error: (error, stackTrace) {
        return MaterialApp(
          home: Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Ошибка загрузки настроек: $error'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      ref.invalidate(settingsProvider);
                    },
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
