import 'package:flutter/material.dart';
import '../utils/colors.dart';

class UserAvatar extends StatelessWidget {
  final String name;
  final VoidCallback? onTap;
  final double radius;

  const UserAvatar({
    super.key,
    required this.name,
    this.onTap,
    this.radius = 28,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: radius,
            backgroundColor: AppColors.lightGrey,
            child: Icon(
              Icons.person,
              color: AppColors.textGrey,
              size: radius,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textBlack,
            ),
          ),
        ],
      ),
    );
  }
}
