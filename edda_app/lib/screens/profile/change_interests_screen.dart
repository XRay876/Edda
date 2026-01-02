// lib/screens/profile/change_interests_screen.dart
import 'package:flutter/material.dart';
import 'package:edda_app/constants/interests.dart';
import 'package:edda_app/models/interest.dart';
import 'package:edda_app/services/user_service.dart';

const _profileGradient = LinearGradient(
  colors: [Color(0xFFE8CFFF), Color(0xFFE5D4FF), Color(0xFFF8F8F8)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

class InterestsScreen extends StatefulWidget {
  const InterestsScreen({super.key});

  @override
  State<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends State<InterestsScreen> {
  final _svc = UserService();
  final Set<Interest> _selected = {};
  static const _max = 3;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = await _svc.profile(force: true);
    _selected.addAll(user.interests.map((i) => InterestHelper.fromJson(i)).toList());
    setState(() => _loading = false);
  }

  Future<void> _save() async {
    await _svc.setInterests(_selected.toList());
    if (mounted) Navigator.pop(context, true);          // вернёмся в профиль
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
                  const Text('Интересы',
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

            // ---------- list ----------
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: allInterests.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (ctx, idx) {
                        final interest = allInterests[idx];
                        final ru = InterestHelper.toRu(interest);
                        final isSel = _selected.contains(interest);
                        return CheckboxListTile(
                          value: isSel,
                          title: Text(ru),
                          controlAffinity: ListTileControlAffinity.leading,
                          onChanged: (val) {
                            setState(() {
                              if (isSel) {
                                _selected.remove(interest);
                              } else if (_selected.length < _max) {
                                _selected.add(interest);
                              }
                            });
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
