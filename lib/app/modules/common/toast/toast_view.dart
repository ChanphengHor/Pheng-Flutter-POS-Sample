import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'toast_config.dart';

class ToastView extends StatefulWidget {
  final ToastConfig toastConfig;
  final VoidCallback onFinished;

  const ToastView({
    super.key,
    required this.toastConfig,
    required this.onFinished,
  });

  @override
  State<ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<ToastView> with TickerProviderStateMixin {
  late final AnimationController _successCtrl = AnimationController(
    vsync: this,
    lowerBound: 0.0,
    upperBound: 0.60, // ✅ success plays only 60%
  );

  late final AnimationController _failCtrl = AnimationController(
    vsync: this,
    lowerBound: 0.0,
    upperBound: 1.0, // ✅ fail plays full
  );

  LottieComposition? _successComp;
  LottieComposition? _failComp;

  bool _didFinish = false;

  // -------- readable "selectors" --------
  bool get _isError => widget.toastConfig.isError;

  AnimationController get _ctrl => _isError ? _failCtrl : _successCtrl;

  LottieComposition? get _comp => _isError ? _failComp : _successComp;

  String get _assetPath => _isError
      ? 'assets/lottie/lottie_failed.json'
      : 'assets/lottie/lottie_success.json';

  // -------- lifecycle --------
  @override
  void initState() {
    super.initState();
    _successCtrl.addStatusListener(_onStatus);
    _failCtrl.addStatusListener(_onStatus);
  }

  @override
  void didUpdateWidget(covariant ToastView oldWidget) {
    super.didUpdateWidget(oldWidget);

    final becameVisible = !oldWidget.toastConfig.isShow && widget.toastConfig.isShow;

    final becameHidden = oldWidget.toastConfig.isShow && !widget.toastConfig.isShow;

    final typeChanged = oldWidget.toastConfig.isError != widget.toastConfig.isError;

    if (becameHidden) _resetAll();

    // If it becomes visible OR type changed while visible -> play current
    if ((becameVisible || (typeChanged && widget.toastConfig.isShow))) {
      _playIfReady();
    }
  }

  void _onStatus(AnimationStatus status) {
    if (_didFinish) return;
    if (status == AnimationStatus.completed) {
      _didFinish = true;
      widget.onFinished();
    }
  }

  // -------- helpers --------
  void _playIfReady() {
    final composition = _comp;
    if (composition == null) return; // not loaded yet

    _didFinish = false;
    _ctrl
      ..duration = composition.duration
      ..reset()
      ..forward();
  }

  void _resetAll() {
    _successCtrl.reset();
    _failCtrl.reset();
    _didFinish = false;
  }

  @override
  void dispose() {
    _successCtrl.removeStatusListener(_onStatus);
    _failCtrl.removeStatusListener(_onStatus);
    _successCtrl.dispose();
    _failCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.toastConfig;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 48,
          height: 48,
          child: Lottie.asset(
            _assetPath,
            controller: _ctrl,     // ✅ uses correct controller (0.6 vs 1.0)
            animate: false,        // ✅ important when using controller
            repeat: false,
            fit: BoxFit.contain,
            onLoaded: (composition) {
              if (_isError) {
                _failComp = composition;
              } else {
                _successComp = composition;
              }

              // If toast already visible when loaded, play immediately
              if (widget.toastConfig.isShow) {
                _playIfReady();
              }
            },
          ),
        ),
        const SizedBox(height: 8),
        Text(
          config.message,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, color: config.messageColor),
        ),
      ],
    );
  }
}
