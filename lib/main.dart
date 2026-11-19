import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:schedule_generator/presentation/screens/weekly_schedule_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    // Оборачиваем всё приложение в ProviderScope
    const ProviderScope(child: MainApp()),
  );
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
      home: WeeklyScheduleScreen(),
    );
  }
}
