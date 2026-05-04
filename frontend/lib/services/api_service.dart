import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/game_model.dart';

class ApiService {
  // 10.0.2.2 est l'IP pour accéder au localhost du PC depuis l'émulateur Android
  static const String baseUrl = "http://10.0.2.2:8000/api"; 

  // --- GAMES ---
  Future<List<Game>> getGames() async {
    final response = await http.get(Uri.parse('$baseUrl/games/'));
    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => Game.fromJson(item)).toList();
    } else {
      throw Exception("Erreur lors du chargement des jeux");
    }
  }

  // --- USERS ---
  Future<Map<String, dynamic>> createUser(String deviceId, String pseudo) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users/'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "device_id": deviceId,
        "pseudo": pseudo,
      }),
    );
    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur lors de la création de l'utilisateur");
    }
  }

  // --- SCORES ---
  Future<void> submitScore(String userId, String gameId, int points) async {
    final response = await http.post(
      Uri.parse('$baseUrl/scores/'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "user_id": userId,
        "game_id": gameId,
        "points": points,
      }),
    );
    if (response.statusCode != 201) {
      throw Exception("Erreur lors de l'envoi du score");
    }
  }

  Future<List<dynamic>> getLeaderboard(String gameId) async {
    final response = await http.get(Uri.parse('$baseUrl/scores/leaderboard/$gameId'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur lors du chargement du classement");
    }
  }
}
