import 'package:flutter/cupertino.dart';
import 'package:flutter_pos_sample/app/modules/common/title_bar.dart';

import '../../theme/app_colors.dart';

class TitleBarState {
  final String title;
  final Color? backgroundColor;
  final bool isShowTitleBar;
  final bool showBackButton;
  final bool showXButton;
  final bool centerTitle;
  final VoidCallback? onBackPressed;
  final List<TitleOptions>? titleOptions;

  const TitleBarState({
    this.title = '',
    this.isShowTitleBar = true,
    this.showBackButton = true,
    this.showXButton = false,
    this.centerTitle = true,
    this.onBackPressed,
    this.titleOptions,
    this.backgroundColor = AppColors.primary,
  });

  /// No title bar at all (Login, Splash, Onboarding)
  const TitleBarState.hidden()
      : title = '',
        isShowTitleBar = false,
        showBackButton = false,
        showXButton = false,
        centerTitle = true,
        onBackPressed = null,
        titleOptions = null,
        backgroundColor = null;

  /// Standard page with back button
  const TitleBarState.page({
    required this.title,
    this.centerTitle = true,
    this.onBackPressed,
  })  : isShowTitleBar = true,
        showBackButton = true,
        showXButton = false,
        backgroundColor = null,
        titleOptions = null;

  /// Modal / dialog-like screen with close (X)
  const TitleBarState.modal({
    required this.title,
    this.centerTitle = true,
    this.onBackPressed,
  })  : isShowTitleBar = true,
        showBackButton = false,
        showXButton = true,
        backgroundColor = null,
        titleOptions = null;

  /// Modal / dialog-like screen with close (X)
  const TitleBarState.back({
    required this.title,
    this.centerTitle = true,
    this.onBackPressed,
    this.backgroundColor,
  })  : isShowTitleBar = true,
        showBackButton = true,
        showXButton = false,
        titleOptions = null;


  /// Modal / dialog-like screen with close (X)
  const TitleBarState.titleOnly({
    required this.title,
    this.centerTitle = true,
    this.backgroundColor,
  })  : isShowTitleBar = true,
        showBackButton = false,
        onBackPressed = null,
        showXButton = false,
        titleOptions = null;

  /// Options
  const TitleBarState.titleWithOptions({
    required this.title,
    this.titleOptions,
  })  : isShowTitleBar = true,
        centerTitle = true,
        showBackButton = false,
        onBackPressed = null,
        backgroundColor = null,
        showXButton = false;


}
