import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart'; // Wajib untuk kIsWeb
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static String get _host {
    if (kIsWeb) return 'localhost';
    return '192.168.110.80';
  }

  static const String _port = '5000';
  static String get baseUrl => 'http://$_host:$_port/api';
  static String get storageUrl => 'http://$_host:$_port/';
  

  static Map<String, String> _getHeaders() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'User-Agent': 'HeritEdge_Flutter_App/1.0',
    };
  }

  // ===============================================================
  // 1. AUTHENTICATION & PROFILE
  // ===============================================================

  static Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: _getHeaders(),
        body: jsonEncode({'email': email, 'password': password}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_data', jsonEncode(data['user'] ?? data));
        return data;
      }
    } catch (e) {
      debugPrint("Error Login: $e");
    }
    return null;
  }

  static Future<bool> register(String fullName, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: _getHeaders(),
        body: jsonEncode({'full_name': fullName, 'email': email, 'password': password}),
      );
      return response.statusCode == 201;
    } catch (e) {
      debugPrint("Error Register: $e");
      return false;
    }
  }

  // PERBAIKAN DI SINI: Mendukung Web (Bytes) dan Mobile (Path)
  static Future<Map<String, dynamic>?> updateProfile({
    required int id,
    required String name,
    required String phone,
    required String bio,
    File? avatarFile, // Di Web, ini akan dikonversi ke bytes
  }) async {
    try {
      var request = http.MultipartRequest('PUT', Uri.parse('$baseUrl/users/$id'));
      
      request.headers.addAll({
        'User-Agent': 'HeritEdge_Flutter_App/1.0',
      });

      request.fields['name'] = name;
      request.fields['phone'] = phone;
      request.fields['bio'] = bio;

      if (avatarFile != null) {
        if (kIsWeb) {
          // KHUSUS WEB: Jangan pakai avatarFile.path karena memicu error _Namespace
          final bytes = await avatarFile.readAsBytes();
          request.files.add(http.MultipartFile.fromBytes(
            'avatar',
            bytes,
            filename: 'upload_web.jpg',
          ));
        } else {
          // KHUSUS MOBILE
          request.files.add(await http.MultipartFile.fromPath('avatar', avatarFile.path));
        }
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final updatedData = jsonDecode(response.body);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_data', jsonEncode(updatedData));
        return updatedData;
      }
    } catch (e) {
      debugPrint("Error Update Profile: $e");
    }
    return null;
  }

  static Future<Map<String, dynamic>?> getStoredUser() async {
    final prefs = await SharedPreferences.getInstance();
    final String? userData = prefs.getString('user_data');
    return userData != null ? jsonDecode(userData) : null;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_data');
  }

// ===============================================================
// 2. KATALOG BUDAYA
// ===============================================================

  static String resolveImageUrl(String? path) {
    if (path == null || path.isEmpty) return "https://via.placeholder.com/150";
    if (path.startsWith('http')) return path;
  
    String cleanBase = storageUrl.endsWith('/') 
        ? storageUrl.substring(0, storageUrl.length - 1) 
        : storageUrl;

    if (path.startsWith('static/')) {
      return '$cleanBase/$path';
    }
    
    return '$cleanBase/static/$path';
  }

  static Future<List<dynamic>> getCatalogs() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/catalogs'),
        headers: _getHeaders(),
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // PERBAIKAN DI SINI: Add Catalog juga harus mendukung Web
  static Future<bool> addCatalog({
    required String title,
    required String description,
    required String category,
    required File? imageFile,
  }) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/catalogs'));
      request.headers.addAll({'User-Agent': 'HeritEdge_Flutter_App/1.0'});
      
      request.fields['title'] = title;
      request.fields['description'] = description;
      request.fields['category'] = category;

      if (imageFile != null) {
        if (kIsWeb) {
          final bytes = await imageFile.readAsBytes();
          request.files.add(http.MultipartFile.fromBytes(
            'image',
            bytes,
            filename: 'catalog_web.jpg',
          ));
        } else {
          request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
        }
      }

      var streamedResponse = await request.send();
      return streamedResponse.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  // ===============================================================
  // 3. FITUR LAIN (ARTIKEL, QUIZ, FORUM)
  // ===============================================================

  static Future<List<dynamic>> getArticles() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/articles'), headers: _getHeaders());
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) {
      debugPrint("Error Get Articles: $e");
    }
    return [];
  }

  static Future<List<dynamic>> getQuiz() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/quiz'), headers: _getHeaders());
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) {
      debugPrint("Error Get Quiz: $e");
    }
    return [];
  }

  static Future<bool> updateQuiz(int id, Map<String, dynamic> updatedFields) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/quiz/$id'),
        headers: _getHeaders(),
        body: jsonEncode(updatedFields),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Error Update Quiz: $e");
      return false;
    }
  }

  static Future<List<dynamic>> getForumPosts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/posts'), headers: _getHeaders());
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) {
      debugPrint("Error Get Posts: $e");
    }
    return [];
  }

  static Future<bool> createPost(String title, String content, int authorId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/posts'),
        headers: _getHeaders(),
        body: jsonEncode({'title': title, 'content': content, 'author_id': authorId}),
      );
      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  static Future<List<dynamic>> getReplies(int postId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/posts/$postId/replies'), headers: _getHeaders());
      if (response.statusCode == 200) return jsonDecode(response.body);
    } catch (e) {
      debugPrint("Error Get Replies: $e");
    }
    return [];
  }

  static Future<bool> createReply(int postId, String content, int authorId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/posts/$postId/replies'),
        headers: _getHeaders(),
        body: jsonEncode({'content': content, 'author_id': authorId}),
      );
      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }
}