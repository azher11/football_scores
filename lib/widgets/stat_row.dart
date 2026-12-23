import 'package:flutter/material.dart';

import '../colors.dart';
import '../models/match_stat.dart';

class StatRow extends StatelessWidget {
  final MatchStat stat;

  const StatRow({super.key, required this.stat});

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(color: Colors.white, fontSize: 15);
    int homeFlex = double.parse(stat.home).round() + 1;
    int awayFlex = double.parse(stat.away).round() + 1;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(stat.home, style: style),
              Text(stat.label, style: const TextStyle(color: Colors.grey)),
              Text(stat.away, style: style),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                flex: homeFlex,
                child: Container(height: 6, color: green),
              ),
              const SizedBox(width: 4),
              Expanded(
                flex: awayFlex,
                child: Container(height: 6, color: Colors.blue),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
