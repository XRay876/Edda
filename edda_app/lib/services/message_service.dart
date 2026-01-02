// import 'package:edda_app/environment.dart';
// import 'package:edda_app/models/message_model.dart';
// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'auth_service.dart';

// class MessageService {
//   final AuthService _authService = AuthService();

//   Future<List<Message>> getChat(String postId) async {
//     final url = Uri.parse('${Environment.baseUrl}/api/v1/chat/$postId');
    
//     final token = await _authService.getToken();
//     if (token == null) {
//       throw Exception('No token found');
//     }

//     final headers = <String, String>{
//       'Content-Type': 'application/json',
//       'Authorization': 'Bearer $token',
//     };

//     final response = await http.get(url, headers: headers);

//     if (response.statusCode == 200) {
//       final List<dynamic> data = jsonDecode(response.body);
//       return data.map((json) {
//         return Message(
//           id: json['id'] ?? '',
//           text: json['text'] ?? '',
//           // другие поля сообщения
//         );
//       }).toList();
//     } else {
//       throw Exception('Failed to get chat. Status: ${response.statusCode}');
//     }
//   }

//   Future<void> sendMessage(String postId, String message) async {
//     final url = Uri.parse('${Environment.baseUrl}/api/v1/chat/$postId');
    
//     final token = await _authService.getToken();
//     if (token == null) {
//       throw Exception('No token found');
//     }

//     final headers = <String, String>{
//       'Content-Type': 'application/json',
//       'Authorization': 'Bearer $token',
//     };

//     final body = jsonEncode({'message': message});

//     final response = await http.post(
//       url,
//       headers: headers,
//       body: body,
//     );

//     if (response.statusCode != 200) {
//       throw Exception('Failed to send message. Status: ${response.statusCode}');
//     }
//   }
// } 