import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/artifact.dart';

class ApiService {
  // Use 10.0.2.2 for Android Emulator, 127.0.0.1 for web/desktop
  static const String baseUrl = 'http://172.20.10.7:8000/api';
  static String? _adminToken;

  static void setAdminToken(String token) => _adminToken = token;
  static void clearAdminToken() => _adminToken = null;
  static bool get isAuthenticated => _adminToken != null;

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_adminToken != null) 'Authorization': 'Bearer $_adminToken',
      };

  // ── Public: Artifacts ──────────────────────────────────────
  static Future<List<Artifact>> getArtifacts() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/artifacts'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        List<dynamic> body = json.decode(response.body);
        return body.map((item) => Artifact.fromJson(item)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<Artifact?> getArtifactByQr(String qrCode) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/artifacts?qr=$qrCode'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        if (body is List && body.isNotEmpty) {
          return Artifact.fromJson(body.first);
        } else if (body is Map) {
          return Artifact.fromJson(body as Map<String, dynamic>);
        }
      }
    } catch (_) {}
    return null;
  }

  static Future<Artifact?> getArtifactById(int id) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/artifacts/$id'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return Artifact.fromJson(json.decode(response.body));
      }
    } catch (_) {}
    return null;
  }

  static Future<void> postScan(int artifactId, String language) async {
    try {
      await http
          .post(
            Uri.parse('$baseUrl/scan'),
            headers: _headers,
            body: json.encode({
              'artifact_id': artifactId,
              'language': language,
            }),
          )
          .timeout(const Duration(seconds: 5));
    } catch (_) {}
  }

  static Future<void> postFeedback(
      int artifactId, int rating, String message) async {
    try {
      await http
          .post(
            Uri.parse('$baseUrl/feedback'),
            headers: _headers,
            body: json.encode({
              'artifact_id': artifactId,
              'rating': rating,
              'message': message,
            }),
          )
          .timeout(const Duration(seconds: 5));
    } catch (_) {}
  }

  // ── Public: Stats ──────────────────────────────────────────
  static Future<Map<String, dynamic>> getStats() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/stats'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (_) {}
    return {};
  }

  static Future<List<dynamic>> getFeedbacks() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/feedback'), headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        if (body is List) return body;
      }
    } catch (_) {}
    return [];
  }

  // ── Admin: Auth ────────────────────────────────────────────
  static Future<Map<String, dynamic>> adminLogin(
      String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/admin/login'),
            headers: _headers,
            body: json.encode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));
      final body = json.decode(response.body);
      if (response.statusCode == 200 && body['token'] != null) {
        _adminToken = body['token'];
        return {'success': true, 'token': body['token']};
      }
      return {'success': false, 'message': body['message'] ?? 'Erreur d\'authentification'};
    } catch (e) {
      // Fallback for dev/demo: accept hardcoded credentials
      if (email == 'admin@musee.dz' && password == 'admin123') {
        _adminToken = 'demo-token';
        return {'success': true, 'token': 'demo-token'};
      }
      return {'success': false, 'message': 'Serveur inaccessible'};
    }
  }

  // ── Admin: Artifact CRUD ───────────────────────────────────
  static Future<bool> createArtifact(Map<String, dynamic> data) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/artifacts'),
            headers: _headers,
            body: json.encode(data),
          )
          .timeout(const Duration(seconds: 10));
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> updateArtifact(int id, Map<String, dynamic> data) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/artifacts/$id'),
            headers: _headers,
            body: json.encode(data),
          )
          .timeout(const Duration(seconds: 10));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> deleteArtifact(int id) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$baseUrl/artifacts/$id'),
            headers: _headers,
          )
          .timeout(const Duration(seconds: 10));
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (_) {
      return false;
    }
  }

  // ── Chatbot ────────────────────────────────────────────
  static Future<String> askChatbot({
    required String question,
    required String language,
    String? artifactContext,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/chatbot'),
            headers: _headers,
            body: json.encode({
              'question': question,
              'language': language,
              if (artifactContext != null) 'context': artifactContext,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        return body['answer'] ??
            body['response'] ??
            body['message'] ??
            _fallbackResponse(language);
      }
      return _fallbackResponse(language);
    } catch (_) {
      return _fallbackResponse(language);
    }
  }

  static String _fallbackResponse(String lang) {
    switch (lang) {
      case 'ar':
        return 'عذراً، لا يمكنني الإجابة في الوقت الحالي. يُرجى التحدث مع أحد المرشدين في المتحف.';
      case 'en':
        return 'I\'m sorry, I can\'t respond right now. Please speak with one of the museum guides.';
      case 'es':
        return 'Lo siento, no puedo responder ahora. Por favor hable con uno de los guías del museo.';
      case 'ru':
        return 'Извините, я не могу ответить сейчас. Пожалуйста, обратитесь к одному из экскурсоводов музея.';
      case 'zh':
        return '对不起，我现在无法回答。请与博物馆的导游交谈。';
      case 'it':
        return 'Mi dispiace, non posso rispondere ora. Parli con una delle guide del museo.';
      default:
        return 'Désolé, je ne peux pas répondre pour le moment. Veuillez vous adresser à l\'un des guides du musée.';
    }
  }
}

