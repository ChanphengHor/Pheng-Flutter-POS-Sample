import 'package:flutter/material.dart';

class CommonView extends StatelessWidget{
  final bool loading;
  final Widget child;
  final bool absorbPointer;

  const CommonView({
    super.key,
    required this.loading,
    required this.child,
    this.absorbPointer = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (loading)
          Positioned.fill(
            child: AbsorbPointer(
              absorbing: absorbPointer,
              child: ColoredBox(
                color: const Color(0x73000000),
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
            ),
          ),
      ],
    );
  }

}