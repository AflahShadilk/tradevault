import 'package:flutter/material.dart';
import 'core/constants/index.dart';

void main() {
  runApp(const TradeVaultApp());
}

class TradeVaultApp extends StatelessWidget {
  const TradeVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TradeVault',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.accentBlue,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: AppColors.backgroundDeep,
        useMaterial3: true,
        fontFamily: 'Inter',
      ),
      home: const Scaffold(
        body: Center(
          child: Text('TradeVault Initialized'),
        ),
      ),
    );
  }
}
