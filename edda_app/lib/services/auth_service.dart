// // import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:edda_app/environment.dart';

// class AuthService {
//   static const String _tokenKey = 'jwt_token';

//   // Method to save the token
//   Future<void> saveToken(String token) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString(_tokenKey, token);
//   }

//   // Method to retrieve the token
//   Future<String?> getToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString(_tokenKey);
//   }

//   // Method to clear the token (e.g., on logout)
//   Future<void> clearToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(_tokenKey);
//   }

//   // Example: method for login
//   Future<bool> login(String emailOrUsername, String password) async {
//     final response = await http.post(
//       Uri.parse('${Environment.baseUrl}/login'),
//       headers: <String, String>{
//         'Content-Type': 'application/json; charset=UTF-8',
//       },
//       body: jsonEncode({
//         'emailOrUsername': emailOrUsername,
//         'password': password,
//       }),
//     );

//     if (response.statusCode == 200) {
//       final data = jsonDecode(response.body);
//       final token = data['token'];
//       if (token != null) {
//         await saveToken(token);
//         return true;
//       }
//     }
//     return false;
//   }

//   // Method for logout
//   Future<void> logout() async {
//     final prefs = await SharedPreferences.getInstance();
//     final refreshToken = prefs.getString('refreshToken');

//     // Notify the backend (ignore failures – we still clear local state)
//     if (refreshToken != null) {
//       try {
//         await http.post(
//           Uri.parse('${Environment.baseUrl}/logout'),
//           headers: {'Content-Type': 'application/json'},
//           body: jsonEncode({'refreshToken': refreshToken}),
//         );
//       } catch (_) {}
//     }

//     // Wipe every token / sensitive bit you keep locally
//     await prefs.remove('accessToken');
//     await prefs.remove('refreshToken');
//     // add more prefs.remove(<key>) here if you later store extra data
//   }

//   // Method for user registration
//   Future<bool> register(String username, String email, String password) async {
//     final response = await http.post(
//       Uri.parse('${Environment.baseUrl}/register'),
//       headers: <String, String>{
//         'Content-Type': 'application/json; charset=UTF-8',
//       },
//       body: jsonEncode(<String, String>{
//         'username': username,
//         'email': email,
//         'password': password,
//       }),
//     );

//     if (response.statusCode == 200) {
//       final data = jsonDecode(response.body);
//       final token = data['token'];
//       if (token != null) {
//         await saveToken(token);
//         return true;
//       }
//     }
//     return false;
//   }
// }


import 'package:shared_preferences/shared_preferences.dart';
import 'package:edda_app/api/auth_api.dart';

class AuthService {
  final _api = AuthApi();
  static const _access = 'accessToken';
  static const _refresh = 'refreshToken';

  Future<bool> login(String login, String pwd) async {
    final data = await _api.login(login, pwd);
    return _storeTokens(data);
  }

  // Future<bool> register(String u, String e, String p) async {
  //   final data = await _api.register(u, e, p);
  //   return _storeTokens(data);
  // }

  Future<bool> register(String username, String email, String pwd) async {
    await _api.register(username, email, pwd);

    final data = await _api.login(email, pwd);       
    return _storeTokens(data);
  }

  Future<bool> loginWithProvider(String provider) async {
    final resUrl = await _api.authWithProvider(provider); 
    final uri = Uri.parse(resUrl);
    final accessToken  = uri.queryParameters['accessToken'];
    final refreshToken = uri.queryParameters['refreshToken'];

    if (accessToken != null && refreshToken != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs
        ..setString(_access,  accessToken)
        ..setString(_refresh, refreshToken);
      return true;
    }
    return false;
  }
  

  Future<void> changePassword(String oldPwd, String newPwd) =>
    _api.changePassword(oldPwd, newPwd);


  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final ref = prefs.getString(_refresh);
    if (ref != null) await _api.logout(ref).catchError((_) {});
    await prefs.remove(_access);
    await prefs.remove(_refresh);
  }

  Future<String?> token() async =>
      (await SharedPreferences.getInstance()).getString(_access);

  // ---------- helpers ----------
  Future<bool> _storeTokens(Map json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_access, json['accessToken']);
    await prefs.setString(_refresh, json['refreshToken']);
    return true;
  }
}
