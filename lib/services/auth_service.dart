import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();

  final String baseUrl = 'https://instaf1-api-latest.onrender.com/api';
  late http.Client _httpClient;
  SharedPreferences? _prefs;

  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';

  AuthService._internal() {
    _httpClient = http.Client();
  }

  factory AuthService() {
    return _instance;
  }

  static AuthService getInstance() {
    return _instance;
  }

  Future<void> _ensureInit() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<void> init() async {
    await _ensureInit();
  }

  Future<User> login(String username, String password) async {
    try {
      await _ensureInit();
      
      final response = await _httpClient.post(
        Uri.parse('$baseUrl/auth/signin'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      print('DEBUG LOGIN: Status code = ${response.statusCode}');
      print('DEBUG LOGIN: Response body = ${response.body}');
      
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        
        final token = jsonData['accessToken']?.toString() ?? '';
        final userData = {
          'id': jsonData['id'],
          'username': jsonData['username'],
          'email': jsonData['email'],
          'roles': jsonData['roles'],
        };
        
        if (token.isEmpty) {
          throw Exception('No access token received from server');
        }
        
        await _prefs!.setString(_tokenKey, token);
        
        final user = User.fromJson(userData);
        await _prefs!.setString(_userKey, jsonEncode(user.toJson()));
        
        return user;
      } else {
        throw Exception(
          'Failed to login. Status code: ${response.statusCode}. ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Error during login: $e');
    }
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
    List<String>? roles,
  }) async {
    try {
      await _ensureInit();
      
      final response = await _httpClient.post(
        Uri.parse('$baseUrl/auth/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'email': email,
          'password': password,
          'role': roles,
        }),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        final jsonData = jsonDecode(response.body);
        final String errorMsg = jsonData['message'] ?? 'Error desconocido';
        throw Exception(errorMsg);
      }
    } catch (e) {
      throw Exception('Error al registrarse: $e');
    }
  }

  String? getToken() {
    if (_prefs == null) {
      return null;
    }
    return _prefs!.getString(_tokenKey);
  }

  User? getUser() {
    if (_prefs == null) {
      return null;
    }
    final userJson = _prefs!.getString(_userKey);
    if (userJson != null) {
      final jsonData = jsonDecode(userJson) as Map<String, dynamic>;
      return User.fromJson(jsonData);
    }
    return null;
  }

  bool isAuthenticated() {
    return getToken() != null && getToken()!.isNotEmpty;
  }

  Future<void> logout() async {
    await _ensureInit();
    await _prefs!.remove(_tokenKey);
    await _prefs!.remove(_userKey);
  }

  Future<List<User>> fetchAllUsers() async {
    try {
      await _ensureInit();
      final token = getToken();

      final response = await _httpClient.get(
        Uri.parse('$baseUrl/usuarios/all'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as List<dynamic>;
        return jsonData.map((u) => User.fromJson(u as Map<String, dynamic>)).toList();
      } else {
        throw Exception(
          'Failed to fetch users. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching users: $e');
    }
  }

  Future<void> deleteUser(int userId) async {
    try {
      await _ensureInit();
      final token = getToken();

      final response = await _httpClient.delete(
        Uri.parse('$baseUrl/usuarios/$userId'),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception(
          'Failed to delete user. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error deleting user: $e');
    }
  }

  void dispose() {
    _httpClient.close();
  }
}
