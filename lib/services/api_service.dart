import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/game_model.dart';

class ApiService {
  static const String _baseUrl = 'https://www.freetogame.com/api';

  static Future<List<GameModel>> fetchGames() async {
    final response = await http.get(Uri.parse('$_baseUrl/games'));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => GameModel.fromJson(json)).toList();
    } else {
      throw Exception('Gagal mengambil daftar game: ${response.statusCode}');
    }
  }

  static Future<Map<String, dynamic>> fetchGameDetail(int id) async {
    final response = await http.get(Uri.parse('$_baseUrl/game?id=$id'));

    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Gagal mengambil detail game: ${response.statusCode}');
    }
  }
}
