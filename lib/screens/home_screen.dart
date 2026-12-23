import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../colors.dart';
import '../models/match.dart';
import '../services/api_service.dart';
import '../services/favorites_service.dart';
import '../widgets/match_card.dart';
import 'favorites_screen.dart';
import 'standings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _api = ApiService();
  final _favorites = FavoritesService();

  List<Match> _matches = [];
  int _year = DateTime.now().year;
  int _month = DateTime.now().month;
  String _filter = 'Upcoming';
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _firstLoad();
  }

  void _firstLoad() async {
    await _loadMatches();
    if (!mounted) return;
    if (_matchesOf('Live').isNotEmpty) {
      setState(() => _filter = 'Live');
    }
  }

  Future<void> _loadMatches() async {
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      _matches = await _api.getMatches(_year, _month);
    } catch (e) {
      _matches = [];
      _error = true;
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  void _changeMonth(int step) {
    _month = _month + step;
    if (_month == 0) {
      _month = 12;
      _year--;
    } else if (_month == 13) {
      _month = 1;
      _year++;
    }
    _filter = step == 1 ? 'Upcoming' : 'Finished';
    _loadMatches();
  }

  List<Match> _matchesOf(String type) {
    List<Match> result = [];
    for (final match in _matches) {
      if (match.type() == type) {
        type == 'Finished' ? result.insert(0, match) : result.add(match);
      }
    }
    return result;
  }

  void _toggleFavorite(Match match, bool isFavorite) async {
    try {
      if (isFavorite) {
        await _favorites.remove(match.id);
      } else {
        await _favorites.add(match);
      }
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.code)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: cardColor,
        title: const Text(
          'Premier League',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const StandingsScreen(),
                ),
              );
            },
            child: const Text('Teams', style: TextStyle(color: green)),
          ),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FavoritesScreen(),
                ),
              );
            },
            child: const Icon(Icons.star, color: Colors.amber),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _monthRow(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _filterButton('Live'),
                _filterButton('Upcoming'),
                _filterButton('Finished'),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(child: _matchList()),
          ],
        ),
      ),
    );
  }

  Widget _monthRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextButton(
          onPressed: _loading ? null : () => _changeMonth(-1),
          child: const Icon(Icons.chevron_left, color: Colors.white),
        ),
        Text(
          '$_month / $_year',
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
        TextButton(
          onPressed: _loading ? null : () => _changeMonth(1),
          child: const Icon(Icons.chevron_right, color: Colors.white),
        ),
        TextButton(
          onPressed: _loading ? null : _loadMatches,
          child: const Icon(Icons.refresh, color: green),
        ),
      ],
    );
  }

  Widget _filterButton(String type) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: _filter == type ? green : cardColor,
      ),
      onPressed: () {
        setState(() => _filter = type);
      },
      child: Text(type, style: const TextStyle(color: Colors.white)),
    );
  }

  Widget _matchList() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: green));
    }
    final matches = _matchesOf(_filter);
    if (_error || matches.isEmpty) {
      return Center(
        child: Text(
          _error ? 'Could not load matches' : 'No $_filter matches',
          style: const TextStyle(color: Colors.grey),
        ),
      );
    }
    return StreamBuilder<QuerySnapshot>(
      stream: _favorites.getFavorites(),
      builder: (context, snapshot) {
        List<String> favoriteIds = [];
        if (snapshot.hasData) {
          for (final doc in snapshot.data!.docs) {
            favoriteIds.add(doc.id);
          }
        }
        return ListView.builder(
          itemCount: matches.length,
          itemBuilder: (context, i) {
            final isFavorite = favoriteIds.contains(matches[i].id);
            return MatchCard(
              match: matches[i],
              isFavorite: isFavorite,
              onFavorite: () => _toggleFavorite(matches[i], isFavorite),
            );
          },
        );
      },
    );
  }
}
