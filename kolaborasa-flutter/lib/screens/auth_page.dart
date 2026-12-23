import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/api_client.dart';
import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';

/// Halaman Login dan Register (dibedakan lewat [isRegister]).
class AuthPage extends StatefulWidget {
  const AuthPage({super.key, this.isRegister = false});

  final bool isRegister;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  Map<String, String> _serverErrors = {};
  String? _message;
  bool _submitting = false;
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _serverErrors = {};
      _message = null;
    });
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    final auth = context.read<AuthProvider>();
    final navigator = Navigator.of(context);

    try {
      final service = AuthService();
      final session = widget.isRegister
          ? await service.register(
              name: _name.text.trim(),
              email: _email.text.trim(),
              password: _password.text,
              passwordConfirmation: _confirmation.text,
            )
          : await service.login(
              email: _email.text.trim(),
              password: _password.text,
            );
      await auth.setAuthSession(user: session.user, token: session.token);
      if (!mounted) return;
      if (navigator.canPop()) {
        navigator.pop();
      } else {
        navigator.pushReplacementNamed(AppRoutes.shell);
      }
    } catch (e) {
      if (!mounted) return;
      final error = ApiClient.parseError(e);
      setState(() {
        _submitting = false;
        _serverErrors = error.fieldErrors;
        _message = error.statusCode == 429
            ? 'Terlalu banyak percobaan. Coba lagi sebentar.'
            : error.message;
      });
    }
  }

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    String? errorKey,
    bool isPassword = false,
    TextInputType? keyboardType,
    required String? Function(String) validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        enabled: !_submitting,
        obscureText: isPassword && _obscure,
        keyboardType: keyboardType,
        textInputAction: TextInputAction.next,
        validator: (value) => validator(value ?? ''),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          errorText: _serverErrors[errorKey],
          errorMaxLines: 2,
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                )
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRegister = widget.isRegister;

    return Scaffold(
      appBar: AppBar(title: Text(isRegister ? 'Daftar' : 'Masuk')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isRegister
                          ? 'Daftar di Kolaborasa'
                          : 'Masuk ke Kolaborasa',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (_message != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Text(
                          _message!,
                          style: const TextStyle(color: AppTheme.danger),
                        ),
                      ),
                    if (isRegister)
                      _field(
                        _name,
                        'Nama Lengkap',
                        Icons.person_outline,
                        errorKey: 'name',
                        validator: (v) => v.trim().isEmpty
                            ? 'Nama lengkap wajib diisi.'
                            : null,
                      ),
                    _field(
                      _email,
                      'Email',
                      Icons.mail_outline,
                      errorKey: 'email',
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) =>
                          RegExp(r'^\S+@\S+\.\S+$').hasMatch(v.trim())
                              ? null
                              : 'Masukkan email yang valid.',
                    ),
                    _field(
                      _password,
                      'Password',
                      Icons.lock_outline,
                      errorKey: 'password',
                      isPassword: true,
                      validator: (v) {
                        if (v.isEmpty) return 'Password wajib diisi.';
                        if (isRegister && v.length < 8) {
                          return 'Password minimal 8 karakter.';
                        }
                        return null;
                      },
                    ),
                    if (isRegister)
                      _field(
                        _confirmation,
                        'Konfirmasi Password',
                        Icons.lock_outline,
                        isPassword: true,
                        validator: (v) => v != _password.text
                            ? 'Konfirmasi password tidak cocok.'
                            : null,
                      ),
                    ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      child: Text(
                        _submitting
                            ? 'Memproses...'
                            : (isRegister ? 'Daftar' : 'Masuk'),
                      ),
                    ),
                    TextButton(
                      onPressed: _submitting
                          ? null
                          : () => Navigator.of(context).pushReplacementNamed(
                                isRegister
                                    ? AppRoutes.login
                                    : AppRoutes.register,
                              ),
                      child: Text(
                        isRegister
                            ? 'Sudah punya akun? Masuk'
                            : 'Belum punya akun? Daftar',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
