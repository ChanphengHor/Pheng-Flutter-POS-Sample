import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';

import '../../theme/app_colors.dart';

class TitleBar extends StatelessWidget {
  final String title;
  final Color backgroundColor;
  final Color? titleColor;
  final Color? iconColor;
  final bool showBackButton;
  final bool showXButton;
  final VoidCallback? onBackPressed;
  final double height;
  final TextStyle? titleStyle;
  final bool centerTitle;
  final TitleOptions? titleOptions;

  const TitleBar({
    super.key,
    this.title = '',
    this.backgroundColor = AppColors.primary,
    this.titleColor,
    this.iconColor,
    this.showBackButton = false,
    this.onBackPressed,
    this.height = 56.0,
    this.titleStyle,
    this.centerTitle = true,
    this.showXButton = false,
    this.titleOptions,
  });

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
                if (titleOptions != null && titleOptions!.onLeft)
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Row(
                      children: titleOptions!.options,
                    ),
                  )
                else
                  if (showBackButton)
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

                if (titleOptions != null && !(titleOptions!.onLeft))
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: Row(
                        children: titleOptions!.options,
                      ),
                    ),
                  )
                else
                  if (showXButton)
                    Positioned(
                      right: 0,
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

class TitleOptions {
  final bool onLeft;
  final List<Widget> options;

  const TitleOptions._({
    required this.onLeft,
    required this.options,
  });

  factory TitleOptions.left(List<Widget> options) {
    return TitleOptions._(onLeft: true, options: options);
  }

  factory TitleOptions.right(List<Widget> options) {
    return TitleOptions._(onLeft: false, options: options);
  }
}
