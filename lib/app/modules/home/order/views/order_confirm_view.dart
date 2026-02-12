import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_pos_sample/app/modules/home/home_controller.dart';

class OrderConfirmView extends StatefulWidget {
  final double total;
  final HomeController homeController;

  const OrderConfirmView({
    super.key,
    required this.homeController,
    required this.total,
  });

  @override
  State<OrderConfirmView> createState() => _OrderConfirmViewState();
}

class _OrderConfirmViewState extends State<OrderConfirmView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lottieAnim;
  bool _played = false;

  @override
  void initState() {
    super.initState();
    _lottieAnim = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _lottieAnim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 50,
            height: 50,
            child: Transform.scale(
              scale: 1.3,
              child: Lottie.asset(
                'assets/lottie/lottie_done_payment.json',
                fit: BoxFit.contain,
                controller: _lottieAnim,
                repeat: false,
                onLoaded: (composition) async {
                  if (_played) return; // prevent replay on rebuild
                  _played = true;

                  _lottieAnim.duration = composition.duration;
                  _lottieAnim.reset();
                  await _lottieAnim.forward();

                  if (!mounted) return;
                  await Future.delayed(const Duration(seconds: 2));
                  if (!mounted) return;
                  widget.homeController.clearCart();
                  Get.back();
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Payment completed successfully',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
