import 'package:edda_app/api/user_api.dart';
import 'package:edda_app/models/user.dart';
import 'package:edda_app/models/interest.dart';

class UserService {
  final _api = UserApi();
  static User? _cache;                                  // in-mem кеш

  // ---------- profile ----------
  Future<User> profile({bool force = false}) async {
    if (!force && _cache != null) return _cache!;
    _cache = User.fromJson(await _api.me());
    return _cache!;
  }

  // ---------- name / age ----------
  Future<User> updateNameAge(String n, int a) async {
    _cache = User.fromJson(await _api.updateProfile(n, a));
    return _cache!;
  }

  // ---------- interests ----------
  Future<User> setInterests(List<Interest> list) async {
    final jsonList = list.map(InterestHelper.toJson).toList();
    _cache = User.fromJson(await _api.setInterests(jsonList));
    return _cache!;
  }
}
