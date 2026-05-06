import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/game_model.dart';
import '../models/score_model.dart';

class ApiService {
  // 10.0.2.2 est l'IP pour accéder au localhost du PC depuis l'émulateur Android
  static const String baseUrl = "http://10.0.2.2:8000/api"; 

  // --- GAMES ---
  Future<List<Game>> getGames() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/games/'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        return body.map((dynamic item) => Game.fromJson(item)).toList();
      } else {
        throw Exception("Erreur lors du chargement des jeux");
      }
    } catch (e) {
      throw Exception("Erreur de connexion au serveur: $e");
    }
  }

  // --- USERS ---
  Future<Map<String, dynamic>> createUser(String deviceId, String pseudo) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users/'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "device_id": deviceId,
          "pseudo": pseudo,
        }),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception("Erreur lors de la création de l'utilisateur");
      }
    } catch (e) {
      throw Exception("Erreur de connexion au serveur: $e");
    }
  }

  // --- SCORES ---
  Future<void> submitScore(String userId, String gameId, int points) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/scores/'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId,
          "game_id": gameId,
          "points": points,
        }),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode != 201) {
        throw Exception("Erreur lors de l'envoi du score");
      }
    } catch (e) {
      throw Exception("Erreur de connexion au serveur: $e");
    }
  }

  Future<List<LeaderboardEntry>> getLeaderboard(String gameId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/scores/leaderboard/$gameId'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        return body.map((dynamic item) => LeaderboardEntry.fromJson(item)).toList();
      } else {
        throw Exception("Erreur lors du chargement du classement");
      }
    } catch (e) {
      throw Exception("Erreur de connexion au serveur: $e");
    }
  }
}
