import 'package:flutter/material.dart';
import 'package:eggsplore/constants/text_style.dart';
import 'package:eggsplore/constants/colors.dart';

class titleBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const titleBar({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.primary,
      automaticallyImplyLeading: false,
      elevation: 0,
      title: Text(
        title,
        style: AppTextStyle.mainTitle.copyWith(
          color: Colors.white,
          fontSize: 19,
        ),
      ),
      centerTitle: true,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
