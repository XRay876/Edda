import 'dart:convert';

import 'package:edda_app/api/api_client.dart';

class UserApi {
  final _c = ApiClient.user;
  Future<Map> me() async => _json(await _c.get('/users/me'));
  Future<Map> updateProfile(String name, int age) async =>
      _json(await _c.put('/users/me', {'name': name, 'age': age}));
  Future<Map> setInterests(List<String> i) async =>
      _json(await _c.put('/users/me/interests', {'interests': i}));
  Map _json(res) => jsonDecode(res.body);
}
