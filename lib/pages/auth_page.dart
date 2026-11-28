import 'package:flutter/material.dart';

import '../services/airbnb_api.dart';
import '../utils/app_colors.dart';

class AuthResult {
  const AuthResult(this.name);
  final String name;
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, required this.api});
  final AirbnbApi api;
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  bool _register = false;
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_register) {
        await widget.api.signUp(
          name: _name.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
          phone: _phone.text.trim(),
        );
        await widget.api.signIn(_email.text.trim(), _password.text);
      } else {
        await widget.api.signIn(_email.text.trim(), _password.text);
      }
      if (!mounted) return;
      Navigator.pop(
        context,
        AuthResult(
          _register ? _name.text.trim() : _email.text.trim().split('@').first,
        ),
      );
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.close),
      ),
      title: Text(_register ? 'Đăng ký' : 'Đăng nhập'),
      centerTitle: true,
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 30),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _register ? 'Chào mừng bạn đến Airbnb' : 'Chào mừng trở lại',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _register
                    ? 'Tạo tài khoản để bắt đầu khám phá.'
                    : 'Đăng nhập để tiếp tục chuyến đi của bạn.',
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 26),
              if (_register) ...[
                _input(_name, 'Họ tên', icon: Icons.person_outline),
                const SizedBox(height: 13),
                _input(
                  _phone,
                  'Số điện thoại',
                  icon: Icons.phone_outlined,
                  keyboard: TextInputType.phone,
                ),
                const SizedBox(height: 13),
              ],
              _input(
                _email,
                'Email',
                icon: Icons.email_outlined,
                keyboard: TextInputType.emailAddress,
              ),
              const SizedBox(height: 13),
              _input(
                _password,
                'Mật khẩu',
                icon: Icons.lock_outline,
                obscure: true,
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: AppColors.coral),
                  ),
                ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _busy ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.coral,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(15),
                  ),
                  child: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(_register ? 'Tiếp tục' : 'Đăng nhập'),
                ),
              ),
              const SizedBox(height: 15),
              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    Text(
                      _register ? 'Đã có tài khoản? ' : 'Chưa có tài khoản? ',
                    ),
                    GestureDetector(
                      onTap: () => setState(() {
                        _register = !_register;
                        _error = null;
                      }),
                      child: Text(
                        _register ? 'Đăng nhập' : 'Đăng ký',
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _input(
    TextEditingController controller,
    String hint, {
    IconData? icon,
    TextInputType? keyboard,
    bool obscure = false,
  }) => TextFormField(
    controller: controller,
    keyboardType: keyboard,
    obscureText: obscure,
    validator: (value) =>
        (value == null || value.trim().isEmpty) ? 'Vui lòng nhập $hint' : null,
    decoration: InputDecoration(
      prefixIcon: icon == null ? null : Icon(icon),
      hintText: hint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
    ),
  );
}
