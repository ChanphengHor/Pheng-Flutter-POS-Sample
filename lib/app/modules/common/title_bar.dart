import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';

import '../../theme/app_colors.dart';

class TitleBar extends StatelessWidget {
  final String title;
  final Color? backgroundColor;
  final Color? titleColor;
  final Color? iconColor;
  final bool showBackButton;
  final bool showXButton;
  final VoidCallback? onBackPressed;
  final double height;
  final TextStyle? titleStyle;
  final bool centerTitle;
  final List<TitleOptions>? titleOptions;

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
    this.titleOptions = const [],
  });

  List<Widget> get _leftOptions =>
      titleOptions
          ?.where((o) => o.position == TitleOptionPosition.left)
          .expand((o) => o.widgets)
          .toList()
          ?? [];

  List<Widget> get _rightOptions =>
      titleOptions
          ?.where((o) => o.position == TitleOptionPosition.right)
          .expand((o) => o.widgets)
          .toList()
          ?? [];

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor?? AppColors.primary;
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
            width: double.infinity,
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 0),
            child: Stack(
              children: [
                // LEFT: custom options OR back button
                if (_leftOptions.isNotEmpty)
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Row(children: _leftOptions),
                  )
                else if (showBackButton)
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

                // ✅ No Expanded needed in a Stack.
                Positioned.fill(
                  child: _buildTitle()
                ),

                // RIGHT: custom options OR X button
                if (_rightOptions.isNotEmpty)
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: Row(children: _rightOptions),
                  )
                else if (showXButton)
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
      return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48.0),
        child: Center(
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
        ),
      );
    } else {
      return Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: EdgeInsets.only(
            left: (_leftOptions.isNotEmpty || showBackButton) ? 48.0 : 18.0,
            right: (_rightOptions.isNotEmpty || showXButton) ? 48.0 : 18.0,
          ),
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
        ),
      );
    }
  }
}


enum TitleOptionPosition { left, right }

class TitleOptions {
  final TitleOptionPosition position;
  final List<Widget> widgets;

  const TitleOptions({
    required this.position,
    required this.widgets,
  });

  factory TitleOptions.left(List<Widget> widgets) {
    return TitleOptions(position: TitleOptionPosition.left, widgets: widgets);
  }

  factory TitleOptions.right(List<Widget> widgets) {
    return TitleOptions(position: TitleOptionPosition.right, widgets: widgets);
  }
}
