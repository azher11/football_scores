import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../colors.dart';
import '../services/favorites_service.dart';
import '../widgets/team_logo.dart';
import 'details_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final _favorites = FavoritesService();

  void _remove(String id) async {
    try {
      await _favorites.remove(id);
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
        foregroundColor: Colors.white,
        title: const Text('Favorites'),
      ),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot>(
          stream: _favorites.getFavorites(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _message('Could not load favorites');
            }
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: green),
              );
            }
            final docs = snapshot.data!.docs;
            if (docs.isEmpty) {
              return _message('No favorites yet');
            }
            return ListView.builder(
              itemCount: docs.length,
              itemBuilder: (context, i) => _favoriteTile(docs[i]),
            );
          },
        ),
      ),
    );
  }

  Widget _message(String text) {
    return Center(
      child: Text(text, style: const TextStyle(color: Colors.grey)),
    );
  }

  Widget _favoriteTile(QueryDocumentSnapshot doc) {
    return Card(
      color: cardColor,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            LogoCircle(logo: doc['homeLogo'], size: 34),
            const SizedBox(width: 4),
            LogoCircle(logo: doc['awayLogo'], size: 34),
          ],
        ),
        title: Text(
          '${doc['home']} vs ${doc['away']}',
          style: const TextStyle(color: Colors.white),
        ),
        subtitle: Text(doc['date'], style: const TextStyle(color: Colors.grey)),
        trailing: TextButton(
          onPressed: () => _remove(doc.id),
          child: const Icon(Icons.delete, color: Colors.red),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailsScreen(matchId: doc.id),
            ),
          );
        },
      ),
    );
  }
}
