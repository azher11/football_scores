import 'package:flutter/material.dart';

import '../colors.dart';
import '../models/match.dart';
import '../screens/details_screen.dart';
import 'team_logo.dart';

class MatchCard extends StatelessWidget {
  final Match match;
  final bool isFavorite;
  final void Function() onFavorite;

  const MatchCard({
    super.key,
    required this.match,
    required this.isFavorite,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: cardColor,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(12, 8, 0, 8),
        title: Row(
          children: [
            Expanded(
              child: TeamLogo(name: match.home(), logo: match.homeLogo()),
            ),
            Column(
              children: [
                Text(
                  match.dateText(),
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                Text(
                  match.scoreText(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  match.statusText(),
                  style: TextStyle(color: match.color(), fontSize: 12),
                ),
              ],
            ),
            Expanded(
              child: TeamLogo(name: match.away(), logo: match.awayLogo()),
            ),
          ],
        ),
        trailing: TextButton(
          onPressed: onFavorite,
          child: Icon(
            isFavorite ? Icons.star : Icons.star_border,
            color: isFavorite ? Colors.amber : Colors.grey,
          ),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailsScreen(matchId: match.id),
            ),
          );
        },
      ),
    );
  }
}
