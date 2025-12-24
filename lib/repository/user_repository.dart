import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class RegisterResult {
  final bool success;
  final String? error;
  final String? token;

  RegisterResult({required this.success, this.error, this.token});
}

class LoginResult {
  final bool success;
  final String? error;
  final String? token;
  final String username;
  final String id;

  LoginResult({required this.success, this.error, this.token, required this.username, required this.id});
}

class PasswordUpdateResult {
  final bool success;
  final String? error;

  PasswordUpdateResult({required this.success, this.error});
}

class AvatarUpdateResult {
  final bool success;
  final String? error;
  final String? avatarUrl;

  AvatarUpdateResult({required this.success, this.error, this.avatarUrl});
}


class UserRepository {
  final String baseUrl;
  String? _token;
  late SharedPreferences _prefs;

  UserRepository({required this.baseUrl}) {
    _initToken();
  }

    // Инициализация токена из SharedPreferences
  Future<void> _initToken() async {
    _prefs = await SharedPreferences.getInstance();
    _token = _prefs.getString('jwt_token');
  }

  // Сохранить токен
  Future<void> _saveToken(String token) async {
    _token = token;
    await _prefs.setString('jwt_token', token);
  }

  // Удалить токен (для logout)
  Future<void> removeToken() async {
    _token = null;
    await _prefs.remove('jwt_token');
  }

  bool get isAuthenticated => _token != null;

  // Получить заголовки с токеном для авторизованных запросов
  Map<String, String> _getAuthHeaders() {
    final headers = {
      "Content-Type": "application/json",
    };
    
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    
    return headers;
  }

  Future<bool> getUser(String email) async {
    final url = Uri.parse("$baseUrl/check_email");
    final response = await http.post(
      url, 
      body: jsonEncode({"email": email}), 
      headers: {"Content-Type": "application/json"},
    );

    if (response.statusCode == 200) {
      final bool exists = jsonDecode(response.body)["exists"];
      return exists;
    }

    return false;
  }

   Future<LoginResult> login(String email, String password) async {
    final url = Uri.parse("$baseUrl/login");
    final response = await http.post(
      url, 
      body: jsonEncode({"email": email, "password": password}), 
      headers: {"Content-Type": "application/json"},
    );
    
    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      if (data["success"] == true && data["token"] != null) {
        await _saveToken(data["token"]);
        return LoginResult(success: true, token: data["token"], username: data["username"], id: data["id"].toString());
      } else {
        return LoginResult(success: false, error: data["error"], username: data["username"], id: data["id"].toString());
      }
    } else {
      return LoginResult(success: false, error: data["error"], username: data["username"], id: data["id"].toString() ?? "Ошибка сервера");
    }
  } 

  Future<bool> verifyCode(String email, String code) async
  {
    final url = Uri.parse("$baseUrl/verify_code");
    final response = await http.post(url, body: jsonEncode({"email": email, "code": code}), headers: {"Content-Type": "application/json"});

    if(response.statusCode != 200)
    {
      return false;
    }
    
    return true;
  }

  Future<bool> sendCodeStatus(String email) async
  {
    final url = Uri.parse("$baseUrl/send_code");
    final response = await http.post(url, body: jsonEncode({"email": email}), headers: {"Content-Type": "application/json"});

    if(response.statusCode != 200)
    {
      return false;
    }
    
    return true;
  }

  Future<RegisterResult> register({required String email, required String username, required String password}) async
  {
    final url = Uri.parse("$baseUrl/register");
    final response = await http.post(url, body: jsonEncode({"email": email, "password": password, "username": username}), headers: {"Content-Type": "application/json"});
     final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      if (data["success"] == true) {

        if (data["token"] != null) {
          await _saveToken(data["token"]);
          return RegisterResult(success: true, token: data["token"]);
        }
        return RegisterResult(success: true);
      } else {
        return RegisterResult(success: false, error: data["error"]);
      }
    }

    return RegisterResult(success: false, error: data["error"] ?? "Server error");
  }

  Future<Map<String, dynamic>?> getUserById(int id) async {
    final url = Uri.parse("$baseUrl/user/$id");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        return data;
      }
    }

    return null; // пользователь не найден
  }

  Future<bool> updateName(String newName) async
  {
    if (_token == null) return false;
    
    final url = Uri.parse('$baseUrl/update_name');
    final response = await http.post(
      url, 
      body: jsonEncode({"newName": newName}), 
      headers: _getAuthHeaders(),
    );
  
    if(response.statusCode == 200)
    {
      final data = jsonDecode(response.body);
      return data["success"];
    }
    
    return false;
  }

  Future<PasswordUpdateResult> updatePassword(String email, String oldPassword, String newPassword) async
  {
    if (_token == null) {
      return PasswordUpdateResult(success: false, error: "Not authenticated");
    }
    
    final url = Uri.parse('$baseUrl/update_password'); // ИСПРАВЛЕНО: был update_name
    final response = await http.post(
      url, 
      body: jsonEncode({
        "oldPassword": oldPassword,  // ИСПРАВЛЕНО: было "old"
        "newPassword": newPassword   // ИСПРАВЛЕНО: было "new"
      }), 
      headers: _getAuthHeaders(),
    );
    
    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data["success"] 
        ? PasswordUpdateResult(success: true) 
        : PasswordUpdateResult(success: false, error: data["error"]);
    }
    
    return PasswordUpdateResult(success: false, error: data["error"] ?? "Server error");
  }

  
  Future<AvatarUpdateResult> uploadAvatar(String email, File imageFile) async {
    if (_token == null) {
      return AvatarUpdateResult(success: false, error: "Not authenticated");
    }
    
    var uri = Uri.parse('$baseUrl/update_avatar');
    var request = http.MultipartRequest('POST', uri);
    
    // Добавляем заголовок с токеном
    request.headers['Authorization'] = 'Bearer $_token';
    
    // ИСПРАВЛЕНО: Убираем email из полей, сервер берет его из токена
    // request.fields['Email'] = email; // УДАЛИ ЭТУ СТРОКУ
    
    // ИСПРАВЛЕНО: поле должно называться 'avatar' (с маленькой буквы как в C#)
    request.files.add(await http.MultipartFile.fromPath(
      'avatar', // ИСПРАВЛЕНО: было 'Avatar'
      imageFile.path,
      filename: imageFile.path.split('/').last,
    ));

    try {
      var response = await request.send();
      final responseBody = await response.stream.bytesToString();
      final data = jsonDecode(responseBody);
      
      if (response.statusCode == 200) {
        return AvatarUpdateResult(
          success: true,
          avatarUrl: data['avatar'], // URL загруженного аватара
        );
      } else {
        return AvatarUpdateResult(
          success: false,
          error: data['error'] ?? "Upload failed: ${response.statusCode}",
        );
      }
    } catch (e) {
      return AvatarUpdateResult(success: false, error: e.toString());
    }
  }
}