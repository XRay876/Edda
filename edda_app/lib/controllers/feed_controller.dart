// import 'dart:collection';
// import 'package:dio/dio.dart';
// import 'package:flutter/foundation.dart';

// import 'package:edda_app/models/article_model.dart';
// import 'package:edda_app/services/article_service.dart';

// class FeedController extends ChangeNotifier {
//   FeedController(this._service);

//   // ---------- tuning ----------
//   static const _batch  = 12;
//   static const _minBuf = 4;
//   static const _maxBuf = 10;
//   static const _cache  = 60;

//   // ---------- state ----------
//   final ArticleService _service;
//   final Map<String, Article> _map = {};
//   final List<String> _ids        = [];

//   bool        _loading = false;
//   CancelToken? _token;
//   int         currentPage = 0;

//   UnmodifiableListView<String> get ids => UnmodifiableListView(_ids);
//   Article operator [](String id) => _map[id]!;

//   // ---------- public ----------
//   Future<void> init() async {
//     await _fetch(batch: _batch, forward: true);
//     currentPage = (_ids.length / 2).floor();
//     _map[_ids[currentPage]]?.startReading();
//     notifyListeners();
//   }

//   Future<void> onPageChanged(int newPage, double velocity) async {
//     final forward = newPage > currentPage;
//     _map[_ids[currentPage]]?.stopReading();
//     _map[_ids[newPage]]?.startReading();
//     currentPage = newPage;

//     final dyn = (_minBuf + velocity.abs() * 2).clamp(_minBuf, _maxBuf).round();
//     final nearEdge = forward
//         ? _ids.length - 1 - currentPage <= dyn
//         : currentPage <= dyn;

//     if (nearEdge) await _fetch(batch: _batch, forward: forward);

//     notifyListeners();
//   }

//   void disposeController() {
//     _token?.cancel();
//     _service.dispose();
//     super.dispose();
//   }

//   // ---------- internals ----------
//   Future<void> _fetch({required int batch, required bool forward}) async {
//     if (_loading) return;
//     _loading = true;

//     _token = CancelToken();
//     try {
//       final ctx = _context(forward);
//       final fresh = await _service.generateFeed(
//         // limit  : batch,
//         context: ctx,
//         token  : _token,
//       );

//       final list = fresh.where((a) => !_map.containsKey(a.id)).toList();
//       if (list.isEmpty) return;

//       if (forward) {
//         _ids.addAll(list.map((e) => e.id));
//       } else {
//         _ids.insertAll(0, list.map((e) => e.id));
//         currentPage += list.length;
//       }
//       _map.addAll({for (var a in list) a.id: a});
//       _trim(forward);
//     } finally {
//       _loading = false;
//       _token = null;
//     }
//   }

//   List<Article>? _context(bool forward) {
//     if (_ids.isEmpty) return null;
//     final slice = forward
//         ? _ids.sublist(_ids.length - _minBuf)
//         : _ids.take(_minBuf).toList();
//     return slice.map((id) => _map[id]!).toList();
//   }

//   void _trim(bool forward) {
//     if (_ids.length <= _cache) return;
//     final over = _ids.length - _cache;
//     if (forward) {
//       final gone = _ids.take(over);
//       for (final id in gone) {
//         _map.remove(id);
//       }
//       _ids.removeRange(0, over);
//     } else {
//       final gone = _ids.skip(_ids.length - over);
//       for (final id in gone) {
//         _map.remove(id);
//       }
//       _ids.removeRange(_ids.length - over, _ids.length);
//       currentPage -= over;
//     }
//   }
// }


import 'dart:collection';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:edda_app/models/article_model.dart';
import 'package:edda_app/services/article_service.dart';

class FeedController extends ChangeNotifier {
  FeedController(this._service);

  // ---------- tuning ----------
  static const _batch  = 12;
  static const _minBuf = 4;
  static const _maxBuf = 10;
  static const _cache  = 60;

  // ---------- state ----------
  final ArticleService _service;
  final Map<String, Article> _map = {};
  final List<String> _ids        = [];

  bool        _loading = false;
  String?     _error;
  CancelToken? _token;
  int         currentPage = 0;

  // ---------- getters ----------
  UnmodifiableListView<String> get ids   => UnmodifiableListView(_ids);
  Article operator [](String id)         => _map[id]!;
  bool   get loading                     => _loading;
  String? get error                      => _error;

  // ---------- public ----------
  Future<void> init() async {
    await _fetch(batch: _batch, forward: true);

    // если ничего не пришло — просто показываем индикатор/ошибку
    if (_ids.isNotEmpty) {
      currentPage = (_ids.length / 2).floor();
      _map[_ids[currentPage]]?.startReading();
    }
    notifyListeners();
  }

  Future<void> retry() async {
    _error = null;
    _ids.clear();
    _map.clear();
    notifyListeners();
    await init();
  }

  Future<void> onPageChanged(int newPage, double velocity) async {
    final forward = newPage > currentPage;
    _map[_ids[currentPage]]?.stopReading();
    _map[_ids[newPage]]?.startReading();
    currentPage = newPage;

    final dyn = (_minBuf + velocity.abs() * 2).clamp(_minBuf, _maxBuf).round();
    final nearEdge = forward
        ? _ids.length - 1 - currentPage <= dyn
        : currentPage <= dyn;

    if (nearEdge) await _fetch(batch: _batch, forward: forward);

    notifyListeners();
  }

  void disposeController() {
    _token?.cancel();
    _service.dispose();
    super.dispose();
  }

  // ---------- internals ----------
  Future<void> _fetch({required int batch, required bool forward}) async {
    if (_loading) return;
    _loading = true;
    notifyListeners();

    _token = CancelToken();
    try {
      final ctx   = _context(forward);
      final fresh = await _service.generateFeed(
        // limit: batch,         // если нужен лимит — раскомментировать
        context: ctx,
        token  : _token,
      );

      final list = fresh.where((a) => !_map.containsKey(a.id)).toList();
      if (list.isNotEmpty) {
        if (forward) {
          _ids.addAll(list.map((e) => e.id));
        } else {
          _ids.insertAll(0, list.map((e) => e.id));
          currentPage += list.length;
        }
        _map.addAll({for (var a in list) a.id: a});
        _trim(forward);
      }
      _error = null;                   // успешный запрос – сброс ошибки
    } catch (e, s) {
      _error = e.toString();
      debugPrint('Feed fetch error: $e\n$s');
    } finally {
      _loading = false;
      _token   = null;
      notifyListeners();
    }
  }

  List<Article>? _context(bool forward) {
    if (_ids.isEmpty) return null;
    final slice = forward
        ? _ids.sublist(_ids.length - _minBuf)
        : _ids.take(_minBuf).toList();
    return slice.map((id) => _map[id]!).toList();
  }

  void _trim(bool forward) {
    if (_ids.length <= _cache) return;
    final over = _ids.length - _cache;
    if (forward) {
      final gone = _ids.take(over);
      for (final id in gone) _map.remove(id);
      _ids.removeRange(0, over);
    } else {
      final gone = _ids.skip(_ids.length - over);
      for (final id in gone) _map.remove(id);
      _ids.removeRange(_ids.length - over, _ids.length);
      currentPage -= over;
    }
  }
}
