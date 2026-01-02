// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:edda_app/environment.dart';

// class ApiClient {
//   ApiClient._();                       // singleton
//   static final ApiClient i = ApiClient._();
//   final _client = http.Client();

//   Future<Map<String, String>> _authHeaders() async {
//     final prefs = await SharedPreferences.getInstance();
//     final token = prefs.getString('accessToken');
//     return {
//       'Content-Type': 'application/json; charset=UTF-8',
//       if (token != null) 'Authorization': 'Bearer $token',
//     };
//   }

//   Future<http.Response> get(String path) async =>
//       _client.get(Uri.parse('${Environment.baseUrl}$path'),
//           headers: await _authHeaders());

//   Future<http.Response> post(String path, Map body) async =>
//       _client.post(Uri.parse('${Environment.baseUrl}$path'),
//           headers: await _authHeaders(), body: jsonEncode(body));

//   Future<http.Response> put(String path, Map body) async =>
//       _client.put(Uri.parse('${Environment.baseUrl}$path'),
//           headers: await _authHeaders(), body: jsonEncode(body));

//   Future<http.Response> delete(String path) async =>
//       _client.delete(Uri.parse('${Environment.baseUrl}$path'),
//           headers: await _authHeaders());
// }


import 'dart:convert';
import 'package:edda_app/environment.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  ApiClient._(this._baseUrl);
  final String _baseUrl;
  final _client = http.Client();

  //-- factory singletons ----------------------------------------------------
  static ApiClient auth   = ApiClient._(Environment.authUrl);
  static ApiClient user   = ApiClient._(Environment.userUrl);
  static ApiClient feed   = ApiClient._(Environment.feedUrl);
  static ApiClient saved  = ApiClient._(Environment.savedUrl);
  //--------------------------------------------------------------------------
  Uri buildUri(String path) => Uri.parse('$_baseUrl$path');
  

  Future<Map<String, String>> _authHeaders() async {
    final prefs  = await SharedPreferences.getInstance();
    final token  = prefs.getString('accessToken');
    return {
      'Content-Type': 'application/json; charset=UTF-8',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<http.Response> get(String path)  async =>
      _client.get(Uri.parse('$_baseUrl$path'),  headers: await _authHeaders());

  Future<http.Response> post(String path, Map body) async =>
      _client.post(Uri.parse('$_baseUrl$path'),
          headers: await _authHeaders(), body: jsonEncode(body));

  Future<http.Response> put(String path, Map body) async =>
      _client.put(Uri.parse('$_baseUrl$path'),
          headers: await _authHeaders(), body: jsonEncode(body));

  Future<http.Response> delete(String path) async =>
      _client.delete(Uri.parse('$_baseUrl$path'),
          headers: await _authHeaders());
}
