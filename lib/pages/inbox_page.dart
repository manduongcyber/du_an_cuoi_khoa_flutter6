import 'package:flutter/material.dart';

import '../widgets/empty_state.dart';

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) => const EmptyState(
    title: 'Hộp thư của bạn',
    message: 'Tin nhắn từ chủ nhà sẽ được hiển thị ở đây.',
    icon: Icons.chat_bubble_outline,
  );
}
