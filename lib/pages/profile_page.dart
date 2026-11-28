import 'package:flutter/material.dart';

import '../widgets/empty_state.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.userName,
    required this.onLogin,
    required this.onLogOut,
  });

  final String? userName;
  final Future<void> Function() onLogin;
  final VoidCallback onLogOut;

  @override
  Widget build(BuildContext context) {
    if (userName == null) {
      return EmptyState(
        title: 'Hồ sơ',
        message: 'Đăng nhập để quản lý tài khoản và thông tin cá nhân.',
        icon: Icons.person_outline,
        action: FilledButton(
          onPressed: onLogin,
          child: const Text('Đăng nhập hoặc đăng ký'),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 18),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 28,
                child: Icon(Icons.person, size: 30),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userName!,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Text(
                    'Xem hồ sơ',
                    style: TextStyle(decoration: TextDecoration.underline),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.settings_outlined),
          title: const Text('Cài đặt tài khoản'),
          onTap: onLogin,
        ),
        ListTile(
          leading: const Icon(Icons.help_outline),
          title: const Text('Trợ giúp'),
          onTap: () {},
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Đăng xuất'),
          onTap: onLogOut,
        ),
      ],
    );
  }
}
