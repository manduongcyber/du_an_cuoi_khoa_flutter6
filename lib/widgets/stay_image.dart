import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class StayImage extends StatelessWidget {
  const StayImage({super.key, required this.url, this.radius = 0});

  final String url;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        color: const Color(0xFFE8E6E3),
        child: const Center(
          child: Icon(Icons.house_outlined, size: 48, color: Colors.white),
        ),
      ),
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : Container(
              color: const Color(0xFFF2F2F2),
              child: const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.coral,
                ),
              ),
            ),
    ),
  );
}
