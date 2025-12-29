import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';

import '../../theme/app_colors.dart';

class TitleBar extends StatelessWidget {
  final String title;
  final Widget? leading;
  final List<Widget>? actions;
  final Color backgroundColor;
  final Color? titleColor;
  final Color? iconColor;
  final bool showBackButton;
  final bool showXButton;
  final VoidCallback? onBackPressed;
  final double height;
  final TextStyle? titleStyle;
  final bool centerTitle;

  const TitleBar({
    super.key,
    required this.title,
    this.leading,
    this.actions,
    this.backgroundColor = AppColors.primary,
    this.titleColor,
    this.iconColor,
    this.showBackButton = false,
    this.onBackPressed,
    this.height = 56.0,
    this.titleStyle,
    this.centerTitle = true,
    this.showXButton = false,
  });

  bool get shouldShowBackButton => showBackButton || onBackPressed != null;

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? Theme.of(context).primaryColor;
    final icColor = iconColor ?? Colors.white;

    return Container(
      color: bgColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Status Bar Spacer
          SizedBox(height: MediaQuery.of(context).padding.top),

          // Title Bar
          Container(
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 0),
            child: Stack(
              children: [
                // Leading Widget (Back button or custom)
                if (leading != null) leading!
                else
                  if (shouldShowBackButton)
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: IconButton(
                          icon: Icon(Icons.arrow_back, color: icColor),
                          onPressed: onBackPressed ?? () => Get.back(result: true),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                    ),

                // Title
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48.0),
                    child: _buildTitle(),
                  ),
                ),

                if (showXButton)
                  Positioned(
                    right: 0, // Add some padding from edge
                    top: 0,
                    bottom: 0,
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: IconButton(
                        icon: Icon(Icons.close, color: icColor),
                        onPressed: onBackPressed ?? () => Get.back(),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ),

                // Actions
                if (actions != null) ...actions!,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    final txtColor = titleColor ?? Colors.white;
    if (centerTitle) {
      return Center(
        child: Text(
          title,
          style: titleStyle ??
              TextStyle(
                color: txtColor,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
          overflow: TextOverflow.ellipsis,
        ),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.only(left: 16),
        child: Text(
          title,
          style: titleStyle ??
              TextStyle(
                color: txtColor,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
          overflow: TextOverflow.ellipsis,
        ),
      );
    }
  }
}