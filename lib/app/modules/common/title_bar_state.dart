import 'package:flutter/cupertino.dart';
import 'package:flutter_pos_sample/app/modules/common/title_bar.dart';

class TitleBarState {
  final String title;
  final bool isShowTitleBar;
  final bool showBackButton;
  final bool showXButton;
  final bool centerTitle;
  final VoidCallback? onBackPressed;
  final TitleOptions? titleOptions;

  const TitleBarState({
    this.title = '',
    this.isShowTitleBar = true,
    this.showBackButton = true,
    this.showXButton = false,
    this.centerTitle = true,
    this.onBackPressed,
    this.titleOptions,
  });

  /// No title bar at all (Login, Splash, Onboarding)
  const TitleBarState.hidden()
      : title = '',
        isShowTitleBar = false,
        showBackButton = false,
        showXButton = false,
        centerTitle = true,
        onBackPressed = null,
        titleOptions = null;

  /// Standard page with back button
  const TitleBarState.page({
    required this.title,
    this.centerTitle = true,
    this.onBackPressed,
  })  : isShowTitleBar = true,
        showBackButton = true,
        showXButton = false,
        titleOptions = null;

  /// Modal / dialog-like screen with close (X)
  const TitleBarState.modal({
    required this.title,
    this.centerTitle = true,
    this.onBackPressed,
  })  : isShowTitleBar = true,
        showBackButton = false,
        showXButton = true,
        titleOptions = null;

  /// Modal / dialog-like screen with close (X)
  const TitleBarState.back({
    required this.title,
    this.centerTitle = true,
    this.onBackPressed,
  })  : isShowTitleBar = true,
        showBackButton = true,
        showXButton = false,
        titleOptions = null;


  /// Modal / dialog-like screen with close (X)
  const TitleBarState.titleOnly({
    required this.title,
    this.centerTitle = true,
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
        showXButton = false;


}
