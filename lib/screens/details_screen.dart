import 'package:flutter/material.dart';

import '../colors.dart';
import '../models/match.dart';
import '../models/match_stat.dart';
import '../services/api_service.dart';
import '../widgets/stat_row.dart';
import '../widgets/team_logo.dart';

class DetailsScreen extends StatefulWidget {
  final String matchId;

  const DetailsScreen({super.key, required this.matchId});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  final _api = ApiService();
  Match? _match;
  List<MatchStat> _stats = [];
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  void _loadDetails() async {
    try {
      final data = await _api.getMatchData(widget.matchId);
      _match = _api.readMatch(widget.matchId, data);
      _stats = _api.readStats(data);
      _error = false;
    } catch (e) {
      _error = true;
    }
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: cardColor,
        foregroundColor: Colors.white,
        title: const Text('Match details'),
        actions: [
          TextButton(
            onPressed: _loadDetails,
            child: const Icon(Icons.refresh, color: green),
          ),
        ],
      ),
      body: SafeArea(child: _body()),
    );
  }

  Widget _body() {
    if (_error) {
      return const Center(
        child: Text(
          'Could not load the match',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }
    if (_match == null) {
      return const Center(child: CircularProgressIndicator(color: green));
    }
    return Column(
      children: [
        _header(_match!),
        Text(
          _stats.isEmpty ? 'No statistics yet' : 'Statistics',
          style: const TextStyle(color: Colors.grey),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _stats.length,
            itemBuilder: (context, i) => StatRow(stat: _stats[i]),
          ),
        ),
      ],
    );
  }

  Widget _header(Match match) {
    return Container(
      color: cardColor,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
      child: Row(
        children: [
          Expanded(
            child: TeamLogo(
              name: match.home(),
              logo: match.homeLogo(),
              size: 70,
            ),
          ),
          Column(
            children: [
              Text(
                match.scoreText(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(match.statusText(), style: TextStyle(color: match.color())),
              Text(
                match.dateText(),
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
          Expanded(
            child: TeamLogo(
              name: match.away(),
              logo: match.awayLogo(),
              size: 70,
            ),
          ),
        ],
      ),
    );
  }
}
