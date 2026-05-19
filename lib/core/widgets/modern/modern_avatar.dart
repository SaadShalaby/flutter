import 'package:flutter/material.dart';
import 'package:ehnama3ak/core/utils/image_utils.dart';

class ModernAvatar extends StatelessWidget {
  final String? imageUrl;
  final double radius;
  final bool isOnline;

  const ModernAvatar({
    super.key,
    this.imageUrl,
    this.radius = 20.0,
    this.isOnline = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        CircleAvatar(
          radius: radius,
          backgroundColor: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFCFD8DC),
          backgroundImage: buildUserProfileImageProvider(imageUrl ?? ''),
        ),
        if (isOnline)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: radius * 0.6,
              height: radius * 0.6,
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50), // Green for online
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
