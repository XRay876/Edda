// lib/screens/profile/edit_profile_screen.dart
import 'package:flutter/material.dart';
import 'package:edda_app/services/user_service.dart';

const _profileGradient = LinearGradient(
  colors: [Color(0xFFE8CFFF), Color(0xFFE5D4FF), Color(0xFFF8F8F8)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _svc = UserService();
  final _nameCtrl = TextEditingController();
  final _ageCtrl  = TextEditingController();

  @override
  void initState() {
    super.initState();
    _svc.profile().then((u) {
      _nameCtrl.text = u.name;
      _ageCtrl.text = u.age?.toString() ?? '';
      setState(() {});
    });
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final age  = int.tryParse(_ageCtrl.text) ?? 0;
    await _svc.updateNameAge(name, age);
    if (mounted) Navigator.pop(context, true);          // true => обновить
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ---------- sub-header ----------
            Container(
              height: 56,
              width: double.infinity,
              decoration: const BoxDecoration(gradient: _profileGradient),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 4),
                  const Text('Редактировать профиль',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  TextButton(
                    onPressed: _save,
                    child: const Text('Сохранить'),
                  ),
                ],
              ),
            ),

            // ---------- form ----------
            Expanded(
              child: Container(
                color: const Color(0xFFF8F8F8),
                padding: const EdgeInsets.all(16),
                child: ListView(
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Имя',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _ageCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Возраст',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
