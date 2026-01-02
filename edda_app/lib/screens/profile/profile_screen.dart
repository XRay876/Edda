

import 'package:flutter/material.dart';
import 'package:edda_app/widgets/press_effect.dart';

import 'package:edda_app/services/auth_service.dart';
import 'package:edda_app/services/user_service.dart';
import 'package:edda_app/models/user.dart';

import 'change_interests_screen.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _auth = AuthService();
  final _userSvc = UserService();

  late Future<User> _futureUser;

  @override
  void initState() {
    super.initState();
    _futureUser = _userSvc.profile();           // will use cache if exists
  }

  Future<void> _logout() async {
    await _auth.logout();
    if (mounted) {
      Navigator.of(context)
          .pushNamedAndRemoveUntil('/login', (r) => false);
    }
  }

  Widget _tile(IconData icon, String title, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Pressable(
          onTap: onTap,
          child: ListTile(
            leading: Icon(icon),
            title: Text(title),
            trailing: const Icon(Icons.chevron_right),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<User>(
          future: _futureUser,
          builder: (ctx, snap) {
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final user = snap.data!;
            return Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // ---------- header ----------
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFFE8CFFF),
                        Color(0xFFE5D4FF),
                        Color(0xFFF8F8F8),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircleAvatar(radius: 50),
                      const SizedBox(height: 8),
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                // ---------- options ----------
                Expanded(
                  child: Container(
                    color: const Color(0xFFF8F8F8),
                    child: ListView(
                      children: [
                        _tile(Icons.edit_outlined, 'Редактировать профиль', () async {
                          final updated = await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                          );
                          if (updated == true) {
                            final refreshed = await _userSvc.profile(force: true);
                            setState(() {
                              _futureUser = Future.value(refreshed);
                            });
                          }
                        }),
                        const Divider(indent: 56),
                        _tile(Icons.lock_outline, 'Изменить пароль',
                            () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const ChangePasswordScreen()),
                                )),
                        const Divider(indent: 56),
                        _tile(Icons.favorite_border, 'Интересы', () async {
                          final updated = await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const InterestsScreen()),
                          );
                          if (updated == true) {
                            setState(() => _futureUser = _userSvc.profile(force: true));
                          }
                        }),
                        const Divider(indent: 56),
                      ],
                    ),
                  ),
                ),

                // ---------- logout ----------
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.logout),
                      label: const Text(
                        'Выйти',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      onPressed: _logout,
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 60),
              ],
            );
          },
        ),
      ),
    );
  }
}
