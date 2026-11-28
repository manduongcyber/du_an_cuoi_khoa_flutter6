import 'package:flutter/material.dart';

import '../widgets/rental_feed.dart';

class SavedPage extends StatelessWidget {
  const SavedPage({
    super.key,
    required this.rooms,
    required this.loading,
    required this.error,
    required this.onRefresh,
    required this.onSave,
    required this.onOpenRoom,
  });

  final List<Map<String, dynamic>> rooms;
  final bool loading;
  final String? error;
  final Future<void> Function() onRefresh;
  final void Function(Map<String, dynamic>) onSave;
  final void Function(Map<String, dynamic>) onOpenRoom;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(22, 16, 22, 14),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Yêu thích',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      Expanded(
        child: RentalFeed(
          rooms: rooms,
          loading: loading,
          error: error,
          isSaved: (_) => true,
          onSave: onSave,
          onOpenRoom: onOpenRoom,
          onRefresh: onRefresh,
          emptyTitle: 'Chưa có mục yêu thích',
          emptyMessage: 'Lưu những nơi bạn thích để xem lại sau.',
          emptyIcon: Icons.favorite_border,
        ),
      ),
    ],
  );
}
