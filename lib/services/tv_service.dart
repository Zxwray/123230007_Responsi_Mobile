import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/show_model.dart';

class TvService {
  static const String _baseUrl = 'https://api.tvmaze.com';

  static Future<List<ShowModel>> fetchShows() async {
    final response = await http.get(Uri.parse('$_baseUrl/shows'));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => ShowModel.fromJson(json)).toList();
    } else {
      throw Exception('Gagal mengambil data shows: ${response.statusCode}');
    }
  }

  static Future<ShowModel> fetchShowDetail(int id) async {
    final response = await http.get(Uri.parse('$_baseUrl/shows/$id'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      return ShowModel.fromJson(data);
    } else {
      throw Exception('Gagal mengambil detail show: ${response.statusCode}');
    }
  }
}
