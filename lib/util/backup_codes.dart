//
// void scrollChipToCenter(int index) {
//   WidgetsBinding.instance.addPostFrameCallback((_) {
//     // Is this ScrollController actually attached to a scroll view yet?
//     if (!catScrollCtrl.hasClients) return;
//
//     // Get the two things we need to measure
//     final itemCtx = categoryKeys[index].currentContext;
//     final viewportCtx = catViewportKey.currentContext;
//     if (itemCtx == null || viewportCtx == null) return;
//
//     // Convert widgets into measurable boxes
//     // RenderBox is Flutter’s “real size + position” object.
//     /// how wide is the chip?
//     /// where is it on screen?
//     /// how wide is the viewport?
//     final itemBox = itemCtx.findRenderObject() as RenderBox;
//     final viewportBox = viewportCtx.findRenderObject() as RenderBox;
//
//     // Find the item’s position inside the viewport
//     final itemInViewport = itemBox.localToGlobal(Offset.zero, ancestor: viewportBox);
//
//     final itemCenterInViewport = itemInViewport.dx + itemBox.size.width / 2;
//     final viewportCenter = viewportBox.size.width / 2;
//
//     // how far we need to move so centers match
//     final delta = itemCenterInViewport - viewportCenter;
//
//     final target = catScrollCtrl.offset + delta;
//
//     final min = catScrollCtrl.position.minScrollExtent;
//     final max = catScrollCtrl.position.maxScrollExtent;
//
//     catScrollCtrl.animateTo(
//       target.clamp(min, max).toDouble(),
//       duration: const Duration(milliseconds: 350),
//       curve: Curves.easeOutCubic,
//     );
//   });
// }


/// home_view
/*Widget _buildCartBottomBar(HomeController controller, BuildContext context) {
  return Obx(() {
    if (controller.cartItems.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${controller.totalItems} items',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$${controller.total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6C63FF),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () => _showCartBottomSheet(context, controller),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'View Cart',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  });
}
Widget _buildCartBottomBarBackup(HomeController controller, BuildContext context) {
  return Obx(() {
    if (controller.cartItems.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${controller.totalItems} items',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$${controller.total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6C63FF),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: () => _showCartBottomSheet(context, controller),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'View Cart',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  });
}*/
