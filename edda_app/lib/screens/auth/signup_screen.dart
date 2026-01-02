import 'package:flutter/material.dart';
import 'package:edda_app/screens/auth/login_screen.dart';
import 'package:edda_app/screens/auth/preferences_screen.dart';
import 'package:edda_app/services/auth_service.dart';
import 'package:edda_app/widgets/social_login_button.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({Key? key}) : super(key: key);

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _nameCtrl     = TextEditingController();
  final TextEditingController _emailCtrl    = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();

  final _auth = AuthService();
  bool _accept = false;
  bool _isObscure = true;
  bool _loading   = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl.addListener(_onChanged);
    _emailCtrl.addListener(_onChanged);
    _passwordCtrl.addListener(_onChanged);
  }

  void _onChanged() => setState(() {});

  bool get _formOk =>
      _nameCtrl.text.isNotEmpty &&
      _emailCtrl.text.isNotEmpty &&
      _passwordCtrl.text.isNotEmpty &&
      _accept &&
      !_loading;

  Future<void> _register() async {
    setState(() => _loading = true);
    final ok = await _auth.register(
      _nameCtrl.text.trim(),
      _emailCtrl.text.trim(),
      _passwordCtrl.text,
    );
    setState(() => _loading = false);

    if (ok && mounted) {
      Navigator.of(context)
          .pushReplacement(MaterialPageRoute(builder: (_) => const PreferencesScreen()));
    } else if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Не удалось создать аккаунт')));
    }
  }

  Future<void> _signupWith(String provider) async {
    setState(() => _loading = true);
    final ok = await _auth.loginWithProvider(provider);
    setState(() => _loading = false);

    if (ok && mounted) {
      Navigator.of(context)
          .pushReplacement(MaterialPageRoute(builder: (_) => const PreferencesScreen()));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось войти через $provider')),
      );
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(16);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFBB83FF), Colors.white],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Регистрация',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 40),

                    // --------- имя ----------
                    TextField(
                      controller: _nameCtrl,
                      decoration: InputDecoration(
                        labelText: 'Имя',
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                        border: OutlineInputBorder(borderRadius: borderRadius),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // --------- email ----------
                    TextField(
                      controller: _emailCtrl,
                      decoration: InputDecoration(
                        labelText: 'Почта',
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                        border: OutlineInputBorder(borderRadius: borderRadius),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // --------- password ----------
                    TextField(
                      controller: _passwordCtrl,
                      obscureText: _isObscure,
                      decoration: InputDecoration(
                        labelText: 'Пароль',
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                        border: OutlineInputBorder(borderRadius: borderRadius),
                        suffixIcon: IconButton(
                          icon:
                              Icon(_isObscure ? Icons.remove_red_eye : Icons.remove_red_eye_outlined),
                          onPressed: () => setState(() => _isObscure = !_isObscure),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // --------- terms ----------
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Transform.scale(
                          scale: 1.3,
                          child: Checkbox(
                            value: _accept,
                            activeColor: Colors.black,
                            side: const BorderSide(color: Colors.black, width: .5),
                            onChanged: (v) => setState(() => _accept = v ?? false),
                          ),
                        ),
                        const Expanded(
                          child: Text.rich(
                            TextSpan(
                              text: 'Я принимаю условия ',
                              children: [
                                TextSpan(
                                  text: 'Пользовательского соглашения',
                                  style: TextStyle(
                                    decoration: TextDecoration.underline,
                                    color: Color(0xFFBB83FF),
                                  ),
                                ),
                                TextSpan(text: ' и '),
                                TextSpan(
                                  text: 'Политики конфиденциальности',
                                  style: TextStyle(
                                    decoration: TextDecoration.underline,
                                    color: Color(0xFFBB83FF),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // --------- submit ----------
                    SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _formOk ? _register : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.shade400,
                          shape: RoundedRectangleBorder(borderRadius: borderRadius),
                        ),
                        child: _loading
                            ? const CircularProgressIndicator()
                            : const Text('Создать аккаунт',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --------- разделитель ----------
                    const Divider(thickness: 1.2),
                    const SizedBox(height: 24),

                    // --------- social buttons ----------
                    SocialLoginButton(
                      assetPath: 'assets/images/google.svg',
                      label: 'Создать через Google',
                      onTap: () => _signupWith('google'),
                    ),
                    const SizedBox(height: 12),
                    SocialLoginButton(
                      assetPath: 'assets/images/yandex.svg',
                      label: 'Создать через Yandex',
                      onTap: () => _signupWith('yandex'),
                    ),
                    const SizedBox(height: 12),
                    SocialLoginButton(
                      assetPath: 'assets/images/apple.svg',
                      label: 'Создать через Apple',
                      onTap: () => _signupWith('apple'),
                    ),
                    const SizedBox(height: 24),

                    // --------- есть аккаунт? ----------
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Уже есть аккаунт? '),
                        GestureDetector(
                          onTap: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => const LoginScreen()),
                          ),
                          child: const Text(
                            'Войти',
                            style: TextStyle(
                              color: Color(0xFFBB83FF),
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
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
