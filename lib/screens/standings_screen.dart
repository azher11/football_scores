import 'package:flutter/material.dart';

import '../colors.dart';
import '../models/team.dart';
import '../services/api_service.dart';
import '../widgets/team_logo.dart';

class StandingsScreen extends StatefulWidget {
  const StandingsScreen({super.key});

  @override
  State<StandingsScreen> createState() => _StandingsScreenState();
}

class _StandingsScreenState extends State<StandingsScreen> {
  List<Team> _teams = [];
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _loadTeams();
  }

  void _loadTeams() async {
    try {
      _teams = await ApiService().getStandings();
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
        title: const Text('Teams'),
      ),
      body: SafeArea(child: _body()),
    );
  }

  Widget _body() {
    if (_error) {
      return const Center(
        child: Text(
          'Could not load teams',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }
    if (_teams.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: green));
    }
    return ListView.builder(
      itemCount: _teams.length,
      itemBuilder: (context, i) => _teamTile(i + 1, _teams[i]),
    );
  }

  Widget _teamTile(int position, Team team) {
    final stats = team.stats;
    return Card(
      color: cardColor,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '$position',
                style: const TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ),
            LogoCircle(logo: team.logo, size: 36),
          ],
        ),
        title: Text(team.name, style: const TextStyle(color: Colors.white)),
        subtitle: Text(
          'P ${stats['gamesPlayed']}   W ${stats['wins']}   '
          'D ${stats['ties']}   L ${stats['losses']}   '
          'GD ${stats['pointDifferential']}',
          style: const TextStyle(color: Colors.grey),
        ),
        trailing: Text(
          '${stats['points']} pts',
          style: const TextStyle(color: green, fontSize: 16),
        ),
      ),
    );
  }
}
