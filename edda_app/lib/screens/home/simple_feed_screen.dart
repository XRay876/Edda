import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:edda_app/environment.dart';

class SimpleFeedScreen extends StatelessWidget {
  const SimpleFeedScreen({super.key});

  Future<List<Map<String, dynamic>>> _load() async {
    // ➊ JWT из SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken');
    if (token == null) throw Exception('Нет accessToken - сначала войдите');

    // ➋ GET без query-параметров
    final uri = Uri.parse('${Environment.feedUrl}/api/v1/generate-feed');

    final res = await http.get(uri, headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    });

    if (res.statusCode != 200) {
      throw Exception('Feed error ${res.statusCode}: ${res.body}');
    }

    final data = jsonDecode(res.body);
    return (data as List).cast<Map<String, dynamic>>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(title: const Text('DEBUG • Feed check')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _load(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Text(snap.error.toString(),
                  style: const TextStyle(color: Colors.red)),
            );
          }
          final items = snap.data!;
          if (items.isEmpty) {
            return const Center(child: Text('[] — сервис вернул пусто'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => Card(
              elevation: 2,
              child: ListTile(
                title: Text(items[i]['title']?.toString() ?? '(нет title)'),
                subtitle: Text(
                  items[i]['summary']?.toString() ??
                      const JsonEncoder.withIndent('  ').convert(items[i]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
