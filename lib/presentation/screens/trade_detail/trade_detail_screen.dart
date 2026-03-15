import 'package:flutter/material.dart';
import '../placeholder_screen.dart';

class TradeDetailScreen extends StatelessWidget {
  final String tradeId;
  const TradeDetailScreen({super.key, required this.tradeId});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(title: 'Trade Detail: $tradeId');
  }
}
