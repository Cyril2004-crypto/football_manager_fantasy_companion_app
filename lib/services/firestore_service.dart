import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/fantasy_team_model.dart';
import '../models/player_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Users Collection
  Future<void> createUser(UserModel user) async {
    try {
      await _db.collection('users').doc(user.uid).set(user.toJson());
    } catch (e) {
      throw Exception('Error creating user: $e');
    }
  }

  Future<UserModel?> getUser(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Error getting user: $e');
    }
  }

  Stream<UserModel?> getUserStream(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists) {
        return UserModel.fromJson(doc.data()!);
      }
      return null;
    });
  }

  // Fantasy Teams Collection
  Future<void> saveFantasyTeam(FantasyTeam team) async {
    try {
      await _db.collection('fantasyTeams').doc(team.id).set(team.toJson());
    } catch (e) {
      throw Exception('Error saving fantasy team: $e');
    }
  }

  Future<FantasyTeam?> getFantasyTeam(String teamId) async {
    try {
      final doc = await _db.collection('fantasyTeams').doc(teamId).get();
      if (doc.exists) {
        return FantasyTeam.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Error getting fantasy team: $e');
    }
  }

  Stream<FantasyTeam?> getFantasyTeamStream(String userId) {
    return _db
        .collection('fantasyTeams')
        .where('userId', isEqualTo: userId)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        return FantasyTeam.fromJson(snapshot.docs.first.data());
      }
      return null;
    });
  }

  Future<List<FantasyTeam>> getUserFantasyTeams(String userId) async {
    try {
      final snapshot = await _db
          .collection('fantasyTeams')
          .where('userId', isEqualTo: userId)
          .get();
      return snapshot.docs
          .map((doc) => FantasyTeam.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Error getting user fantasy teams: $e');
    }
  }

  Future<void> updateFantasyTeam(String teamId, Map<String, dynamic> updates) async {
    try {
      await _db.collection('fantasyTeams').doc(teamId).update(updates);
    } catch (e) {
      throw Exception('Error updating fantasy team: $e');
    }
  }

  Future<void> deleteFantasyTeam(String teamId) async {
    try {
      await _db.collection('fantasyTeams').doc(teamId).delete();
    } catch (e) {
      throw Exception('Error deleting fantasy team: $e');
    }
  }

  // Saved Players Collection (for quick access)
  Future<void> savePlayers(List<Player> players) async {
    try {
      final batch = _db.batch();
      for (var player in players) {
        final docRef = _db.collection('players').doc(player.id);
        batch.set(docRef, player.toJson());
      }
      await batch.commit();
    } catch (e) {
      throw Exception('Error saving players: $e');
    }
  }

  Future<List<Player>> getAllPlayers() async {
    try {
      final snapshot = await _db.collection('players').get();
      return snapshot.docs
          .map((doc) => Player.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Error getting players: $e');
    }
  }

  Stream<List<Player>> getPlayersStream() {
    return _db.collection('players').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Player.fromJson(doc.data()))
          .toList();
    });
  }
}
