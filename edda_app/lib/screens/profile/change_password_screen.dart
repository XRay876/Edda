import 'package:flutter/material.dart';
import 'package:edda_app/services/auth_service.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _old = TextEditingController();
  final _new1 = TextEditingController();
  final _new2 = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _old.dispose();
    _new1.dispose();
    _new2.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AuthService().changePassword(_old.text, _new1.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Пароль изменён')));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: ${e.toString()}')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String? _pwdValidator(String? v) =>
      (v == null || v.length < 6) ? 'Минимум 6 символов' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const _ProfileSubHeader('Изменить пароль'),
            Expanded(
              child: Container(
                color: const Color(0xFFF8F8F8),
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      TextFormField(
                        controller: _old,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Текущий пароль',
                          border: OutlineInputBorder(),
                        ),
                        validator: _pwdValidator,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _new1,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Новый пароль',
                          border: OutlineInputBorder(),
                        ),
                        validator: _pwdValidator,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _new2,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Повторите новый пароль',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            v != _new1.text ? 'Пароли не совпадают' : null,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _loading ? null : _submit,
                        child: _loading
                            ? const CircularProgressIndicator()
                            : const Text('Сменить пароль'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// —–– вспомогательный виджет шапки –––
const _profileGradient = LinearGradient(
  colors: [Color(0xFFE8CFFF), Color(0xFFE5D4FF), Color(0xFFF8F8F8)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

class _ProfileSubHeader extends StatelessWidget {
  final String title;
  const _ProfileSubHeader(this.title);

  @override
  Widget build(BuildContext context) => Container(
        height: 56,
        decoration: const BoxDecoration(gradient: _profileGradient),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            const SizedBox(width: 4),
            Text(title,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w600)),
          ],
        ),
      );
}
