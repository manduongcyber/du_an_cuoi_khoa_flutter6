import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/room_data.dart';
import 'stay_image.dart';

class RoomCard extends StatelessWidget {
  const RoomCard({
    super.key,
    required this.room,
    required this.saved,
    required this.onSave,
    required this.onTap,
  });

  final Map<String, dynamic> room;
  final bool saved;
  final VoidCallback onSave;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rating = valueText(room['saoDanhGia'] ?? room['rating'], '4.9');
    final guests = valueInt(room['khach'] ?? room['guests'], 2);
    final beds = valueInt(room['giuong'] ?? room['beds'], 1);
    return Padding(
      padding: const EdgeInsets.only(bottom: 27),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onTap,
            child: AspectRatio(
              aspectRatio: 1.05,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: StayImage(url: roomImage(room), radius: 13),
                  ),
                  Positioned(
                    top: 14,
                    right: 14,
                    child: GestureDetector(
                      onTap: onSave,
                      child: Icon(
                        saved ? Icons.favorite : Icons.favorite_border,
                        color: saved ? AppColors.coral : Colors.white,
                        size: 26,
                        shadows: const [
                          Shadow(color: Colors.black45, blurRadius: 3),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        5,
                        (index) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          width: index == 0 ? 7 : 5,
                          height: index == 0 ? 7 : 5,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: index == 0 ? Colors.white : Colors.white70,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  placeName(room),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const Icon(Icons.star, size: 14),
              const SizedBox(width: 4),
              Text(rating, style: const TextStyle(fontSize: 13)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            roomName(room),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.muted, fontSize: 14),
          ),
          Text(
            '$guests khách · $beds giường',
            style: const TextStyle(color: AppColors.muted, fontSize: 14),
          ),
          const SizedBox(height: 7),
          RichText(
            text: TextSpan(
              style: const TextStyle(color: AppColors.ink, fontSize: 14),
              children: [
                TextSpan(
                  text: '${valueInt(room['giaTien'] ?? room['price'])} USD',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.underline,
                  ),
                ),
                const TextSpan(text: ' / đêm'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
