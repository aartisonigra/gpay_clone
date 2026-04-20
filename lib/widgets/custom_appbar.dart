import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../utils/constants.dart'; // ✅ AppConstants usage

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onProfileTap;
  final VoidCallback? onSearchTap; // Optional search field tap

  const CustomAppBar({
    super.key,
    required this.onProfileTap,
    this.onSearchTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: GestureDetector(
        onTap: onSearchTap, // Optional: open search page
        child: Container(
          height: 45,
          decoration: BoxDecoration(
            color: AppColors.lightGrey,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              const SizedBox(width: 10),
              const Icon(Icons.search, color: AppColors.textGrey),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  AppConstants.searchHint, // ✅ Use AppConstants
                  style: const TextStyle(
                    color: AppColors.textGrey,
                    fontSize: 15,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 15),
          child: GestureDetector(
            onTap: onProfileTap,
            child: const CircleAvatar(
              backgroundColor: AppColors.primaryBlue,
              child: Text(
                "J", // Replace with user's initial if needed
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(60);
}
