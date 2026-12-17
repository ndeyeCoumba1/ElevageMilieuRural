import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// URL de base par défaut de l'API (IP Wi-Fi du PC de développement).
/// - Sur un téléphone physique (Wi-Fi) : http://192.168.1.35:8000
/// - Sur USB avec `adb reverse tcp:8000 tcp:8000` : http://127.0.0.1:8000
/// - Sur émulateur Android : http://10.0.2.2:8000
const String defaultBaseUrl = 'http://192.168.1.35:8000';

class ApiClient {
  static const String _baseUrlKey = 'api_base_url';
  static const Duration _timeout = Duration(seconds: 7);

  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_baseUrlKey);
    if (saved != null && saved.trim().isNotEmpty) {
      return saved.trim();
    }
    return defaultBaseUrl;
  }

  static Future<void> saveBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    var cleaned = url.trim();
    if (cleaned.endsWith('/')) {
      cleaned = cleaned.substring(0, cleaned.length - 1);
    }
    await prefs.setString(_baseUrlKey, cleaned);
  }

  // ------------------------------------------------
  // TOKEN (stocké dans SharedPreferences)
  // ------------------------------------------------

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', token);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
  }

  // ------------------------------------------------
  // EN-TÊTES
  // ------------------------------------------------

  static Future<Map<String, String>> _headers({bool auth = true}) async {
    final headers = {'Content-Type': 'application/json'};
    if (auth) {
      final token = await getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // ------------------------------------------------
  // AUTH
  // ------------------------------------------------

  /// Inscription d'un éleveur. Retourne le token JWT.
  static Future<Map<String, dynamic>> register({
    required String id,
    required String nom,
    required String telephone,
    required String pin,
    String? zone,
  }) async {
    final baseUrl = await getBaseUrl();
    final response = await http
        .post(
          Uri.parse('$baseUrl/auth/register'),
          headers: await _headers(auth: false),
          body: jsonEncode({
            'id': id,
            'nom_utilisateur': nom,
            'telephone': telephone,
            'pin': pin,
            if (zone != null) 'zone': zone,
          }),
        )
        .timeout(_timeout);
    if (response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw ApiException(response.statusCode, response.body);
  }

  /// Connexion. Retourne le token JWT.
  static Future<Map<String, dynamic>> login({
    required String telephone,
    required String pin,
  }) async {
    final baseUrl = await getBaseUrl();
    final response = await http
        .post(
          Uri.parse('$baseUrl/auth/login'),
          headers: await _headers(auth: false),
          body: jsonEncode({'telephone': telephone, 'pin': pin}),
        )
        .timeout(_timeout);
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw ApiException(response.statusCode, response.body);
  }

  // ------------------------------------------------
  // SYNC PUSH (mobile → serveur)
  // ------------------------------------------------

  /// Envoie toutes les données non synchronisées au serveur.
  static Future<Map<String, dynamic>> syncPush(Map<String, dynamic> payload) async {
    final baseUrl = await getBaseUrl();
    final response = await http
        .post(
          Uri.parse('$baseUrl/sync/push'),
          headers: await _headers(),
          body: jsonEncode(payload),
        )
        .timeout(_timeout);
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw ApiException(response.statusCode, response.body);
  }

  // ------------------------------------------------
  // SYNC PULL (serveur → mobile)
  // ------------------------------------------------

  /// Récupère les données modifiées sur le serveur depuis [since].
  static Future<Map<String, dynamic>> syncPull({DateTime? since}) async {
    final baseUrl = await getBaseUrl();
    final uri = Uri.parse('$baseUrl/sync/pull').replace(
      queryParameters: since != null ? {'since': since.toUtc().toIso8601String()} : null,
    );
    final response = await http.get(uri, headers: await _headers()).timeout(_timeout);
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw ApiException(response.statusCode, response.body);
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String body;
  ApiException(this.statusCode, this.body);

  @override
  String toString() => 'ApiException($statusCode): $body';
}
