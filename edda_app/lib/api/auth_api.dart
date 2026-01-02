import 'dart:convert';

import 'package:edda_app/api/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_auth/flutter_web_auth.dart';

class AuthApi {
  final _c = ApiClient.auth;

  // Future<Map> login(String emailOrUsername, String password) async {
  //   final res = await _c.post('/login', {
  //     'email': emailOrUsername, 'password': password,
  //   });
  //   return _throwIfNot200(res);
  // }

  Future<Map> login(String loginOrEmail, String password) async {
    // если есть @ — расцениваем как e-mail
    final body = loginOrEmail.contains('@')
        ? {'email': loginOrEmail, 'password': password}
        : {'username': loginOrEmail, 'password': password};

    

    final res = await _c.post('/login', body);
    return _throwIfNot200(res);
  }

  Future<Map> register(String username, String email, String password) async {
    final body = {
      'username': username,
      'email': email,
      'password': password,
    };



    final res = await _c.post('/register', body);
    return _throwIfNot200(res);
  }

  Future<String> authWithProvider(String provider) async {
    final uri = _c.buildUri('/auth/$provider');
    const callbackScheme = 'eddaapp';

    return await FlutterWebAuth.authenticate(
      url: uri.toString(),
      callbackUrlScheme: callbackScheme,
    );
  }

  Future<void> changePassword(String currentPwd, String newPwd) async {
    final res = await _c.post('/change-password', {
      'current_password': currentPwd,
      'new_password':     newPwd,
    });
    _throwIfNot200(res);        // бросит исключение, если код≠200
  }

  Future<void> logout(String refreshToken) async {
    await _c.post('/logout', {'refreshToken': refreshToken});
  }

  Map _throwIfNot200(res) {
    if (res.statusCode == 200) return jsonDecode(res.body);
    debugPrint('Auth error ${res.statusCode}: ${res.body}');
    throw Exception('Auth error ${res.statusCode}');
  }
}
