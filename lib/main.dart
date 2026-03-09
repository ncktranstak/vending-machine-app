import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/app_state.dart';
import 'core/theme.dart';
import 'widgets/app_layout.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const VendingProApp(),
    ),
  );
}

class VendingProApp extends StatelessWidget {
  const VendingProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VendPro - Vending Machine Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const AppLayout(),
    );
  }
}
