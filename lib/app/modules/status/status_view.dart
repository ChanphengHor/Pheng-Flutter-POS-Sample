import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/status/status_view_config.dart';
import 'package:lottie/lottie.dart';

class StatusView extends StatefulWidget {
  final StatusViewConfig config;
  const StatusView({super.key, required this.config});

  @override
  State<StatusView> createState() => _StatusViewState();
}

class _StatusViewState extends State<StatusView> with TickerProviderStateMixin {

  late final AnimationController _animSuccess = AnimationController(
    vsync: this,
    lowerBound: 0.0,
    upperBound: 0.60,
  );

  late final AnimationController _animFailed = AnimationController(
    vsync: this,
    lowerBound: 0.0,
    upperBound: 1,
  );

  @override
  void dispose() {
    _animSuccess.dispose();
    _animFailed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;

    return Scaffold(
      backgroundColor: config.layoutBgColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _lottieWidget(config),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.only(left: 24, right: 24),
              child: Text(
                config.message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  color: config.messageColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 20),
            _addButton(config),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  SizedBox _lottieWidget(StatusViewConfig config) {
    if (config.isError) {
      return SizedBox(
        width: 124,
        height: 124,
        child: Lottie.asset(
          'assets/lottie/lottie_failed.json',
          fit: BoxFit.contain,
          controller: _animFailed,
          repeat: false,
          onLoaded: (composition) {
            _animFailed.duration = composition.duration;
            _animFailed.forward(from: 0.0);
          },
        ),
      );
    } else {
      return SizedBox(
        width: 124,
        height: 124,
        child: Lottie.asset(
          'assets/lottie/lottie_success.json',
          fit: BoxFit.contain,
          controller: _animSuccess,
          repeat: false,
          onLoaded: (composition) {
            _animSuccess.duration = composition.duration;
            _animSuccess.forward(from: 0.0);
          },
        ),
      );
    }
  }

  Widget _addButton(StatusViewConfig config) {
    final button = config.button;
    if (button == null) return const SizedBox.shrink();

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: button.buttonColor,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        minimumSize: const Size(0, 0),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      onPressed: button.onPressed,
      child: Text(
        button.text,
        style: TextStyle(
          color: button.textColor,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

}


