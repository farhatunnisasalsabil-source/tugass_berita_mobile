
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl =
      'http://localhost/newshub/api/index.php';

  // Mengambil daftar berita
  static Future<List<Map<String, dynamic>>> getArticles() async {
    final url = Uri.parse('$baseUrl?action=articles');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      final List<dynamic> articles = result['data'];

      return articles
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    throw Exception('Gagal mengambil berita: ${response.statusCode}');
  }

  // Mengambil detail berita
  static Future<Map<String, dynamic>> getArticleDetail(int id) async {
    final url = Uri.parse('$baseUrl?action=articles&id=$id');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      return Map<String, dynamic>.from(result['data']);
    }

    throw Exception(
      'Gagal mengambil detail berita: ${response.statusCode}',
    );
  }

  // REGISTER
  static Future<String> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl?action=register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return result['message'] ?? 'Registrasi berhasil';
    }

    throw Exception(result['message'] ?? 'Registrasi gagal');
  }

  // LOGIN
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl?action=login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final token = result['token'];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);

      return Map<String, dynamic>.from(result['user']);
    }

    throw Exception(result['message'] ?? 'Login gagal');
  }

  // Mengambil token tersimpan
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // LOGOUT
  static Future<void> logout() async {
    final token = await getToken();

    if (token != null) {
      final response = await http.post(
        Uri.parse('$baseUrl?action=logout'),
        headers: {
          'X-Auth-Token': token,
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Logout gagal');
      }
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // PROFILE
  static Future<Map<String, dynamic>> getProfile() async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Silakan login terlebih dahulu');
    }

    final response = await http.get(
      Uri.parse('$baseUrl?action=profile'),
      headers: {
        'X-Auth-Token': token,
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(result['data']);
    }

    throw Exception(result['message'] ?? 'Gagal mengambil profil');
  }

  // UPDATE PROFILE
  static Future<Map<String, dynamic>> updateProfile(String name) async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Silakan login terlebih dahulu');
    }

    final response = await http.put(
      Uri.parse('$baseUrl?action=profile'),
      headers: {
        'Content-Type': 'application/json',
        'X-Auth-Token': token,
      },
      body: jsonEncode({'name': name}),
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(result['data']);
    }

    throw Exception(result['message'] ?? 'Gagal memperbarui profil');
  }

  // ADMIN DASHBOARD - STATISTIK
  static Future<Map<String, dynamic>> getAdminStats() async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Silakan login terlebih dahulu');
    }

    final response = await http.get(
      Uri.parse('$baseUrl?action=stats'),
      headers: {
        'X-Auth-Token': token,
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(result['data']);
    }

    throw Exception(
      result['message'] ?? 'Gagal mengambil statistik Dashboard',
    );
  }
}
