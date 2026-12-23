import 'package:flutter/material.dart';

import '../colors.dart';

abstract class Match {
  final String id;
  final Map<String, dynamic> json;

  Match({required this.id, required this.json});

  String type();
  String statusText();
  Color color();

  String home() => json['competitors'][0]['team']['displayName'];
  String away() => json['competitors'][1]['team']['displayName'];
  String homeLogo() => logoOf(json['competitors'][0]['team']);
  String awayLogo() => logoOf(json['competitors'][1]['team']);

  String scoreText() {
    String homeScore = json['competitors'][0]['score'];
    String awayScore = json['competitors'][1]['score'];
    return '$homeScore - $awayScore';
  }

  String dateText() {
    DateTime date = DateTime.parse(json['date']).toLocal();
    return '${date.day}/${date.month}/${date.year}';
  }

  String timeText() {
    DateTime date = DateTime.parse(json['date']).toLocal();
    String minute = date.minute < 10 ? '0${date.minute}' : '${date.minute}';
    return '${date.hour}:$minute';
  }
}

class LiveMatch extends Match {
  LiveMatch({required super.id, required super.json});

  @override
  String type() => 'Live';

  @override
  String statusText() => 'LIVE ${json['status']['type']['shortDetail']}';

  @override
  Color color() => Colors.red;
}

class FinishedMatch extends Match {
  FinishedMatch({required super.id, required super.json});

  @override
  String type() => 'Finished';

  @override
  String statusText() => 'Finished';

  @override
  Color color() => Colors.grey;
}

class UpcomingMatch extends Match {
  UpcomingMatch({required super.id, required super.json});

  @override
  String type() => 'Upcoming';

  @override
  String statusText() => 'Upcoming';

  @override
  Color color() => green;

  @override
  String scoreText() => timeText();
}

Match createMatch(String id, Map<String, dynamic> json) {
  String state = json['status']['type']['state'];
  if (state == 'in') {
    return LiveMatch(id: id, json: json);
  } else if (state == 'post') {
    return FinishedMatch(id: id, json: json);
  } else {
    return UpcomingMatch(id: id, json: json);
  }
}

String logoOf(Map<String, dynamic> team) {
  return team['logo'] ?? team['logos'][0]['href'];
}
