import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import 'empty_state.dart';
import 'room_card.dart';

class RentalFeed extends StatelessWidget {
  const RentalFeed({
    super.key,
    required this.rooms,
    required this.loading,
    required this.error,
    required this.isSaved,
    required this.onSave,
    required this.onOpenRoom,
    required this.onRefresh,
    this.emptyTitle = 'Chưa tìm thấy chỗ nghỉ',
    this.emptyMessage = 'Thử chọn một địa điểm khác nhé.',
    this.emptyIcon = Icons.search,
  });

  final List<Map<String, dynamic>> rooms;
  final bool loading;
  final String? error;
  final bool Function(Map<String, dynamic>) isSaved;
  final void Function(Map<String, dynamic>) onSave;
  final void Function(Map<String, dynamic>) onOpenRoom;
  final Future<void> Function() onRefresh;
  final String emptyTitle;
  final String emptyMessage;
  final IconData emptyIcon;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.coral),
      );
    }
    if (error != null && rooms.isEmpty) {
      return EmptyState(
        title: 'Không tải được chỗ nghỉ',
        message: 'Kiểm tra kết nối API rồi thử lại.\n$error',
        icon: Icons.wifi_off_outlined,
        action: TextButton(onPressed: onRefresh, child: const Text('Thử lại')),
      );
    }
    if (rooms.isEmpty) {
      return EmptyState(
        title: emptyTitle,
        message: emptyMessage,
        icon: emptyIcon,
      );
    }
    return RefreshIndicator(
      color: AppColors.coral,
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(22, 17, 22, 24),
        itemCount: rooms.length,
        itemBuilder: (context, index) {
          final room = rooms[index];
          return RoomCard(
            room: room,
            saved: isSaved(room),
            onSave: () => onSave(room),
            onTap: () => onOpenRoom(room),
          );
        },
      ),
    );
  }
}
