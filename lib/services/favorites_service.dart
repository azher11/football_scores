import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/match.dart';

class FavoritesService {
  final _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot> getFavorites() {
    return _db.collection('favorites').orderBy('time').snapshots();
  }

  Future<void> add(Match match) async {
    await _db.collection('favorites').doc(match.id).set({
      'home': match.home(),
      'away': match.away(),
      'homeLogo': match.homeLogo(),
      'awayLogo': match.awayLogo(),
      'date': match.dateText(),
      'time': FieldValue.serverTimestamp(),
    });
  }

  Future<void> remove(String id) async {
    await _db.collection('favorites').doc(id).delete();
  }
}
