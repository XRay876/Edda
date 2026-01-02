import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:edda_app/screens/home/home_screen.dart';
import 'package:edda_app/services/auth_service.dart';
import 'package:edda_app/widgets/social_login_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _loginCtrl    = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();

  final _auth = AuthService();
  bool _isObscure = true;
  bool _loading   = false;

  @override
  void initState() {
    super.initState();
    _loginCtrl.addListener(_onChanged);
    _passwordCtrl.addListener(_onChanged);
  }

  void _onChanged() => setState(() {});

  bool get _formOk =>
      _loginCtrl.text.isNotEmpty && _passwordCtrl.text.isNotEmpty && !_loading;

  // ------------ обычный логин с e-mail/паролем ------------
  Future<void> _login() async {
    setState(() => _loading = true);
    try {
      final ok = await _auth.login(_loginCtrl.text.trim(), _passwordCtrl.text);
      if (ok && mounted) {
        Navigator.of(context)
            .pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Ошибка входа: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ------------ social логин — Google / Yandex / Apple ------------
  Future<void> _loginWith(String provider) async {
    setState(() => _loading = true);
    final ok = await _auth.loginWithProvider(provider);
    if (mounted) {
      setState(() => _loading = false);
      if (ok) {
        Navigator.of(context)
            .pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Не удалось войти через $provider')),
        );
      }
    }
  }

  @override
  void dispose() {
    _loginCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(16);

    return Scaffold(
      body: Stack(
        children: [
          // ---- фон ----
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFF1EB), Color(0xFFFCEEEA), Color(0xFFECE8FC)],
              ),
            ),
          ),

          // ---- форма ----
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Вход',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 40),

                    // ----------- login -----------
                    TextField(
                      controller: _loginCtrl,
                      decoration: InputDecoration(
                        labelText: 'Логин или почта',
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                        border: OutlineInputBorder(borderRadius: borderRadius),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ----------- password -----------
                    TextField(
                      controller: _passwordCtrl,
                      obscureText: _isObscure,
                      decoration: InputDecoration(
                        labelText: 'Пароль',
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                        border: OutlineInputBorder(borderRadius: borderRadius),
                        suffixIcon: IconButton(
                          icon: Icon(_isObscure ? Icons.remove_red_eye : Icons.remove_red_eye_outlined),
                          onPressed: () => setState(() => _isObscure = !_isObscure),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ----------- submit -----------
                    SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _formOk ? _login : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.shade400,
                          shape: RoundedRectangleBorder(borderRadius: borderRadius),
                        ),
                        child: _loading
                            ? const CircularProgressIndicator()
                            : const Text('Войти', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                    ),

                    // ----------- разделитель -----------
                    const SizedBox(height: 32),
                    const Divider(thickness: 1.2),
                    const SizedBox(height: 24),

                    // ----------- social buttons -----------
                    SocialLoginButton(
                      assetPath: 'assets/images/google.svg',
                      label: 'Войти через Google',
                      onTap: () => _loginWith('google'),
                    ),
                    const SizedBox(height: 12),
                    SocialLoginButton(
                      assetPath: 'assets/images/yandex.svg',
                      label: 'Войти через Yandex',
                      onTap: () => _loginWith('yandex'),
                    ),
                    const SizedBox(height: 12),
                    SocialLoginButton(
                      assetPath: 'assets/images/apple.svg',
                      label: 'Войти через Apple',
                      onTap: () => _loginWith('apple'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
