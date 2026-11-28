import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../widgets/rental_feed.dart';

class ExplorePage extends StatelessWidget {
  const ExplorePage({
    super.key,
    required this.rooms,
    required this.loading,
    required this.error,
    required this.selectedPlace,
    required this.onSearch,
    required this.onRefresh,
    required this.isSaved,
    required this.onSave,
    required this.onOpenRoom,
  });

  final List<Map<String, dynamic>> rooms;
  final bool loading;
  final String? error;
  final String? selectedPlace;
  final VoidCallback onSearch;
  final Future<void> Function() onRefresh;
  final bool Function(Map<String, dynamic>) isSaved;
  final void Function(Map<String, dynamic>) onSave;
  final void Function(Map<String, dynamic>) onOpenRoom;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
        child: _SearchBar(selectedPlace: selectedPlace, onTap: onSearch),
      ),
      const SizedBox(height: 68, child: _CategoryRow()),
      const Divider(height: 1, color: AppColors.line),
      Expanded(
        child: RentalFeed(
          rooms: rooms,
          loading: loading,
          error: error,
          isSaved: isSaved,
          onSave: onSave,
          onOpenRoom: onOpenRoom,
          onRefresh: onRefresh,
        ),
      ),
    ],
  );
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.selectedPlace, required this.onTap});
  final String? selectedPlace;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(40),
    onTap: onTap,
    child: Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: const Color(0xFFDDDDDD)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 9,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 23),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selectedPlace ?? 'Bạn muốn đi đâu?',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Bất cứ tuần nào · Thêm khách',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            width: 35,
            height: 35,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFDDDDDD)),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.tune, size: 17),
          ),
        ],
      ),
    ),
  );
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow();

  @override
  Widget build(BuildContext context) {
    const categories = [
      (Icons.beach_access_outlined, 'Bãi biển'),
      (Icons.pool_outlined, 'Hồ bơi'),
      (Icons.cabin_outlined, 'Nhà gỗ'),
      (Icons.landscape_outlined, 'Cảnh đẹp'),
      (Icons.apartment_outlined, 'Thành phố'),
      (Icons.spa_outlined, 'Thư giãn'),
    ];
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 5),
      scrollDirection: Axis.horizontal,
      itemCount: categories.length,
      separatorBuilder: (_, _) => const SizedBox(width: 29),
      itemBuilder: (context, index) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            categories[index].$1,
            size: 22,
            color: index == 0 ? AppColors.ink : AppColors.muted,
          ),
          const SizedBox(height: 5),
          Text(
            categories[index].$2,
            style: TextStyle(
              fontSize: 11,
              color: index == 0 ? AppColors.ink : AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
