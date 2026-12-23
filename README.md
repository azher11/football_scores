# Football Scores

A Flutter app that shows Premier League matches, results, match statistics and the league table.

## Idea

Football fans want one simple place to see what is being played now, what is next, and how each team is doing.

## Main features

- Live, upcoming and finished matches, month by month
- Match details with statistics for both teams (possession, shots, corners, cards...)
- Teams page with the league table
- Favorite matches saved in a database

## Database

Cloud Firestore. Favorite matches are saved in the `favorites` collection.
The document ID is the match ID, and each document has: `home`, `away`, `homeLogo`, `awayLogo`, `date`, `time`.
The app has no login, so the favorites list is shared by everyone who uses the app.

## API

ESPN football API (`https://site.api.espn.com/apis`). It needs no API key. It is a public but unofficial API.

- `site/v2/sports/soccer/eng.1/scoreboard?dates=202612`: matches in a month
- `site/v2/sports/soccer/eng.1/summary?event=ID`: details of one match
- `v2/sports/soccer/eng.1/standings`: league table

## Project structure

| Folder | Content |
| --- | --- |
| `lib/models` | Data classes: `Match` and its child classes, `Team`, `MatchStat` |
| `lib/services` | `ApiService` (API) and `FavoritesService` (Firestore) |
| `lib/screens` | Home, details, teams and favorites screens |
| `lib/widgets` | Reusable widgets: match card, team logo, statistic row |

## How to run

1. Install Flutter and start an Android emulator or connect a phone.
2. Run:

```
flutter pub get
flutter run
```

The Firebase configuration is already included. It only identifies the Firebase project and is not a secret key; `firestore.rules` controls access to the data.

To use your own Firebase project, run `flutterfire configure`, create a Firestore database, then run `firebase deploy --only firestore`.
