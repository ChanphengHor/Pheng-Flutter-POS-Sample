import 'package:flutter/cupertino.dart';
import 'package:get/get_navigation/src/routes/custom_transition.dart';

class BottomUpIncomingOnly extends CustomTransition {
  @override
  Widget buildTransition(
      context,
      curve,
      alignment,
      animation,
      secondaryAnimation,
      child,
      ) {
    final anim = CurvedAnimation(
      parent: animation,
      curve: curve ?? Curves.easeOutCubic,
    );

    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).animate(anim),
      child: child,
    );
  }
}
