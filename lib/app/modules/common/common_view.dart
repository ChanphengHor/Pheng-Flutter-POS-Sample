import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/common/toast/toast_config.dart';
import 'package:flutter_pos_sample/app/modules/common/toast/toast_view.dart';

import '../../theme/app_colors.dart';

class CommonView extends StatelessWidget{
  final bool loading;
  final Widget child;
  final bool absorbPointer;
  final ToastConfig toastConfig;

  const CommonView({
    super.key,
    required this.loading,
    required this.child,
    this.absorbPointer = true,
    required this.toastConfig,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        AnimatedPositioned(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          top: toastConfig.isShow
              ? MediaQuery.of(context).padding.top + 12
              : -200,
          left: 0,
          right: 0,
          onEnd: () {
            if (!toastConfig.isShow) {

            }

          },
          child: IgnorePointer(
            ignoring: true,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 160),
              opacity: toastConfig.isShow ? 1 : 0,
              child: Align(
                alignment: Alignment.topCenter,
                child: _commonToast(context),
              ),
            ),
          ),
        ),

        if (loading)                   // modal loading overlay (blocking)
          _loadingDialog(),
      ],
    );
  }

  Widget _commonToast(BuildContext context) {
    return IgnorePointer(
      ignoring: true,
      child: Align(
        alignment: Alignment.topCenter,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          constraints: const BoxConstraints(minWidth: 220, maxWidth: 420),
          decoration: BoxDecoration(
            color: AppColors.primaryDark.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.20),
                blurRadius: 12,
                spreadRadius: 1,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ToastView(toastConfig: toastConfig, onFinished: () {

          }),
        ),
      ),
    );
  }

  Widget _loadingDialog() {
    return Positioned.fill(
      child:
      /// User cannot tap anything behind this overlay
      AbsorbPointer(
        absorbing: absorbPointer,
        child: ColoredBox(
          color: const Color(0x73000000),
          child: const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        ),
      ),
    );
  }
}