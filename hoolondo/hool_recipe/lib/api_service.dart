import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'ogogdol.dart';

class ApiService {
  // Android emulator: 10.0.2.2, Chrome болон бусад: 127.0.0.1
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api/users';
    }
    return 'http://127.0.0.1:8000/api/users';
  }

  static String get _serverUrl =>
      baseUrl.substring(0, baseUrl.lastIndexOf('/api/users'));

  static const _json = {'Content-Type': 'application/json'};

  static Future<List<Recipe>> getRecipes() async {
    final response = await http.get(Uri.parse('$_serverUrl/api/recipes/'));
    if (response.statusCode != 200) {
      throw StateError('Жор татахад HTTP ${response.statusCode} алдаа гарлаа.');
    }

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! List) {
      throw const FormatException('Жорын API жагсаалт буцаасангүй.');
    }

    return data.map<Recipe>((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Жорын өгөгдлийн бүтэц буруу байна.');
      }

      final ingredients =
          _lines(item['Найрлага']).map((line) => Ingredient(line)).toList();
      final steps = _lines(item['Заавар']);
      final difficulty = item['difficulty_name'] as String? ?? 'Дунд';

      return Recipe(
        id: item['id'] as int,
        name: item['Нэр'] as String? ?? '',
        category: item['category_name'] as String? ?? 'Бусад',
        description: item['Тайлбар'] as String? ?? '',
        level: difficulty == 'Амархан' ? 'Хялбар' : difficulty,
        ingredients: ingredients,
        steps: steps,
        minutes: _parseMinutes(item['Хугацаа']),
        kcal: 0,
        imageUrl: _imageUrl(item['Зураг']),
      );
    }).toList();
  }

  static List<String> _lines(dynamic value) {
    if (value is! String || value.trim().isEmpty) return [];
    return value
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  static int _parseMinutes(dynamic value) {
    final match = RegExp(r'\d+').firstMatch(value?.toString() ?? '');
    return int.tryParse(match?.group(0) ?? '') ?? 0;
  }

  static String _imageUrl(dynamic value) {
    final path = value?.toString().trim() ?? '';
    if (path.isEmpty) return '';

    final uri = Uri.tryParse(path);
    if (uri != null && uri.hasScheme) return path;

    final mediaPath = path.startsWith('/media/')
        ? path
        : path.startsWith('media/')
            ? '/$path'
            : '/media/$path';
    return '$_serverUrl$mediaPath';
  }

  // Бүртгүүлэх
  static Future<bool> register(
      String username, String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/register/'),
      headers: _json,
      body: jsonEncode(
          {'username': username, 'email': email, 'password': password}),
    );
    return res.statusCode == 201;
  }

  // Нэвтрэх: access token-оо утсанд хадгална
  static Future<bool> login(String username, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/login/'),
      headers: _json,
      body: jsonEncode({'username': username, 'password': password}),
    );
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access', data['access']);
      await prefs.setString('refresh', data['refresh']);
      return true;
    }
    return false;
  }

  static Future<Map<String, String>> _authHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access') ?? '';
    return {..._json, 'Authorization': 'Bearer $token'};
  }

  // Дуртай жагсаалт
  static Future<List<dynamic>> getFavorites() async {
    final res = await http.get(Uri.parse('$baseUrl/favorites/'),
        headers: await _authHeaders());
    if (res.statusCode == 200) return jsonDecode(utf8.decode(res.bodyBytes));
    return [];
  }

  static Future<bool> addFavorite(int recipeId) async {
    final res = await http.post(
      Uri.parse('$baseUrl/favorites/'),
      headers: await _authHeaders(),
      body: jsonEncode({'recipe': recipeId}),
    );
    return res.statusCode == 201;
  }

  static Future<bool> removeFavorite(int favoriteId) async {
    final res = await http.delete(Uri.parse('$baseUrl/favorites/$favoriteId/'),
        headers: await _authHeaders());
    return res.statusCode == 204;
  }

  // Ангилал
  static Future<List<dynamic>> getCategories() async {
    final res = await http.get(Uri.parse('$baseUrl/categories/'));
    if (res.statusCode == 200) return jsonDecode(utf8.decode(res.bodyBytes));
    return [];
  }
}
