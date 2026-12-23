import 'dart:convert';

import 'package:http/http.dart';

import '../models/match.dart';
import '../models/match_stat.dart';
import '../models/team.dart';

class ApiService {
  final String _baseUrl = 'https://site.api.espn.com/apis';
  final String _league = 'soccer/eng.1';

  Future<Map<String, dynamic>> _getJson(String path) async {
    Response response = await get(Uri.parse('$_baseUrl/$path'));
    if (response.statusCode != 200) {
      throw Exception('API error ${response.statusCode}');
    }
    return jsonDecode(response.body);
  }

  Future<List<Match>> getMatches(int year, int month) async {
    String date = month < 10 ? '${year}0$month' : '$year$month';
    final data = await _getJson(
      'site/v2/sports/$_league/scoreboard?dates=$date',
    );

    List<Match> matches = [];
    for (final event in data['events']) {
      matches.add(createMatch(event['id'], event['competitions'][0]));
    }
    return matches;
  }

  Future<Map<String, dynamic>> getMatchData(String id) {
    return _getJson('site/v2/sports/$_league/summary?event=$id');
  }

  Match readMatch(String id, Map<String, dynamic> data) {
    return createMatch(id, data['header']['competitions'][0]);
  }

  List<MatchStat> readStats(Map<String, dynamic> data) {
    const labels = {
      'possessionPct': 'Possession %',
      'totalShots': 'Shots',
      'shotsOnTarget': 'Shots on target',
      'wonCorners': 'Corners',
      'foulsCommitted': 'Fouls',
      'offsides': 'Offsides',
      'yellowCards': 'Yellow cards',
      'redCards': 'Red cards',
      'saves': 'Saves',
    };
    final teams = data['boxscore']['teams'];
    final home = _statsToMap(teams[0]['statistics']);
    final away = _statsToMap(teams[1]['statistics']);

    List<MatchStat> stats = [];
    for (final name in labels.keys) {
      if (home[name] != null && away[name] != null) {
        stats.add(
          MatchStat(label: labels[name]!, home: home[name]!, away: away[name]!),
        );
      }
    }
    return stats;
  }

  Future<List<Team>> getStandings() async {
    final data = await _getJson('v2/sports/$_league/standings');

    List<Team> teams = [];
    for (final entry in data['children'][0]['standings']['entries']) {
      teams.add(
        Team(
          name: entry['team']['displayName'],
          logo: logoOf(entry['team']),
          stats: _statsToMap(entry['stats']),
        ),
      );
    }
    return teams;
  }

  Map<String, String> _statsToMap(List? list) {
    Map<String, String> result = {};
    for (final stat in list ?? []) {
      result[stat['name']] = stat['displayValue'] ?? '';
    }
    return result;
  }
}
