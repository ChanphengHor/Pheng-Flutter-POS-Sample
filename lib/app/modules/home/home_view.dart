import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pos_sample/app/modules/base/base_view.dart';
import 'package:flutter_pos_sample/app/modules/side_menu/side_menu_view.dart';
import 'package:flutter_pos_sample/app/theme/app_colors.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../../controllers/user_controller.dart';
import '../../model/cart_item.dart';
import '../../model/product.dart';
import '../common/title_bar.dart';
import '../side_menu/side_menu_controller.dart';
import 'flying_product_widget.dart';
import 'home_controller.dart';

class HomeView extends BaseView<HomeController> {
  const HomeView({super.key});

  @override
  Widget buildPage(BuildContext context) {
    var auth = Get.find<UserController>();
    return Scaffold(
      key: controller.scaffoldKey,
      backgroundColor: AppColors.backgroundColor,
      drawerEnableOpenDragGesture: false,
      drawer: Drawer(
        width: MediaQuery.of(context).size.width,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        elevation: 0,
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeLeft: true,
          removeRight: true,
          removeBottom: true,
          child: ColoredBox(
            color: AppColors.primary, // Drawer Status bar color
            child: Column(
              children: [
                SizedBox(
                  height: MediaQueryData.fromView(View.of(context)).padding.top,
                ),
                Expanded(
                  child: GetBuilder<SideMenuController>(
                    init: SideMenuController(),
                    builder: (_) => const SideMenuView(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      endDrawer: Drawer(
        width: MediaQuery.of(context).size.width,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
      onDrawerChanged: (isOpened) => {
        //controller.setStatusBarTheme(
        //    (isOpened) ? ThemeController.statusBarDarkIcons : ThemeController.statusBarLightIcons
        //)
      },
      body: Container(
        color: AppColors.backgroundColor,
        child: Column(
          children: [
            Obx(() {
              final hasShop = controller.shopOwnerList.isNotEmpty;
              return TitleBar(
                title: _manageTitle(hasShop),
                showBackButton: false,
                showXButton: false,
                centerTitle: false,
                titleOptions: [
                  TitleOptions.left(
                    _manageLeftTitleOptions(!hasShop),
                  )
                ],
              );
            }),

            Expanded(
              child: Obx(() {
                final hasShop = controller.shopOwnerList.isNotEmpty;

                return RefreshIndicator(
                  onRefresh: () async {
                    await Future.wait([
                      Future.delayed(const Duration(seconds: 1)), // keep indicator visible
                      // controller.fetchShopOwners(),
                    ]);
                  },
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    switchInCurve: Curves.easeIn,
                    switchOutCurve: Curves.easeOut,
                    transitionBuilder: (child, animation) {
                      return ScaleTransition(
                        scale: Tween<double>(begin: 0.95, end: 1.0).animate(animation),
                        child: FadeTransition(
                          opacity: animation,
                          child: child,
                        ),
                      );
                    },
                    child: hasShop
                        ? KeyedSubtree(
                      key: const ValueKey('shopList'),
                      child: _shopOwnerList(),
                    )
                        : KeyedSubtree(
                      key: const ValueKey('emptyView'),
                      child: _emptyView(),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildCartBottomBar(controller, context),
      floatingActionButton: Obx(() {
        if (controller.cartItems.isEmpty) return const SizedBox.shrink();

        // Rebuild the bounce animation each time tick changes
        final tick = controller.fabBounceTick.value;

        return TweenAnimationBuilder<double>(
          key: ValueKey('fab_bounce_$tick'),
          tween: Tween(begin: 1.0, end: 1.0),
          duration: const Duration(milliseconds: 380),
          curve: Curves.elasticOut,
          builder: (context, value, child) {
            // When elasticOut runs, it overshoots naturally if begin < end.
            // So we start slightly smaller by using a separate tween trick:
            return Transform.scale(
              scale: value,
              child: child,
            );
          },
          // child is the actual FAB
          child: Transform.scale(
            scale: 0.92, // start point for the elastic bounce
            child: FloatingActionButton.extended(
              key: controller.fabKey,
              onPressed: () => _showCartBottomSheet(context, controller),
              backgroundColor: const Color(0xFF6C63FF),
              icon: const Icon(Icons.shopping_cart, color: Colors.white),
              label: Text(
                '${controller.totalItems}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  String _manageTitle(bool hasShop) => (hasShop) ? controller.currentOwnerShopSelected?.shopName??'' : 'Choose your business';

  List<Widget> _manageLeftTitleOptions(bool hasShop) {
    if (hasShop) {
      return [
        IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: controller.openDrawer,
          padding: EdgeInsets.zero,
        ),
      ];
    } else {
      return [
        IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: controller.openDrawer,
          padding: EdgeInsets.zero,
        ),
      ];
    }
  }

  Widget _shopOwnerList() {
    return Column(
      children: [
        _buildSearchAndFilters(controller),
        Expanded(child: _buildProductGrid(controller)),
      ],
    );
  }

  Widget _buildCartBottomBar(HomeController controller, BuildContext context) {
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
  }

  void _showCartBottomSheet(BuildContext context, HomeController controller) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                // Handle bar
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Your Order',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),

                const Divider(height: 1),

                // Cart Items
                Expanded(
                  child: Obx(() => ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: controller.cartItems.length,
                    itemBuilder: (context, index) {
                      final item = controller.cartItems[index];
                      return _buildCartItem(item, controller);
                    },
                  )),
                ),

                // Summary and Actions
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Obx(() => Column(
                      children: [
                        _buildSummaryRow('Subtotal', controller.subtotal),
                        const SizedBox(height: 8),
                        _buildSummaryRow('Tax (10%)', controller.tax),
                        const Divider(height: 24),
                        _buildSummaryRow('Total', controller.total, isTotal: true),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  controller.clearCart();
                                  Navigator.pop(context);
                                },
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  side: const BorderSide(color: Colors.red),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Clear',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  controller.processPayment();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF6C63FF),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 0,
                                ),
                                child: const Text(
                                  'Payment',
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
                      ],
                    )),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchAndFilters(HomeController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          // Search Bar
          TextField(
            onChanged: controller.searchProducts,
            decoration: InputDecoration(
              hintText: 'Search products...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF6C63FF)),
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          const SizedBox(height: 12),

          // Category Filters - Remove Obx, wrap only the selected state
          SizedBox(
            height: 45,
            child: ListView.builder(  // ← Remove Obx here
              scrollDirection: Axis.horizontal,
              itemCount: controller.categories.length,
              itemBuilder: (context, index) {
                final category = controller.categories[index];

                // Only wrap the part that needs to observe
                return Obx(() {
                  final isSelected = controller.selectedCategory.value == category;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(category),
                      selected: isSelected,
                      onSelected: (_) => controller.filterByCategory(category),
                      backgroundColor: Colors.grey[200],
                      selectedColor: const Color(0xFF6C63FF),
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      checkmarkColor: Colors.white,
                    ),
                  );
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductGrid(HomeController controller) {
    return Obx(() {
      if (controller.filteredProducts.isEmpty) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'No products found',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        );
      }

      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 0.75,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: controller.filteredProducts.length,
        itemBuilder: (context, index) {
          final product = controller.filteredProducts[index];
          return _buildProductCard(product, controller);
        },
      );
    });
  }

  Widget _buildProductCard(Product product, HomeController controller) {
    return Obx(() {
      final isPressed = controller.pressedProductId.value == product.id;

      return GestureDetector(
        onTapDown: (details) {
          // We'll use the widget renderBox for exact position
        },
        onTap: () {
          // We'll do everything here with renderBox
        },
        child: AnimatedScale(
          scale: isPressed ? 0.9 : 1.0,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
          child: Builder(
            builder: (cardContext) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  // 1) Start rect (product card)
                  final cardBox = cardContext.findRenderObject() as RenderBox?;
                  if (cardBox == null) return;
                  final startPos = cardBox.localToGlobal(Offset.zero);
                  final startSize = cardBox.size;

                  // 2) End position (FAB)
                  final fabBox = controller.fabKey.currentContext?.findRenderObject() as RenderBox?;
                  final endPos = fabBox != null
                      ? fabBox.localToGlobal(fabBox.size.center(Offset.zero))
                      : Offset(
                    MediaQuery.of(cardContext).size.width - 60,
                    MediaQuery.of(cardContext).size.height - 120,
                  );

                  // 3) Show flying overlay FIRST (so user sees it immediately)
                  _showFlyingProductAnimation(
                    context: cardContext,
                    product: product,
                    startPosition: startPos,
                    startSize: startSize,
                    endPosition: endPos,
                  );

                  // 4) Normal actions (press anim + add to cart + haptics)
                  controller.tapProduct(product);
                },
                child: _productCardUi(product), // extract your UI into a method
              );
            },
          ),
        ),
      );
    });
  }

  Widget _productCardUi(Product product) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.fastfood,
                  size: 48,
                  color: Colors.grey[400],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6C63FF),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: product.stock > 0
                            ? Colors.green.withValues(alpha: 0.1)
                            : Colors.red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${product.stock}',
                        style: TextStyle(
                          fontSize: 10,
                          color: product.stock > 0 ? Colors.green : Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  // Add this method to show flying animation
  void _showFlyingProductAnimation({
    required BuildContext context,
    required Product product,
    required Offset startPosition,
    required Size startSize,
    required Offset endPosition,
  }) {
    final overlay = Overlay.of(context, rootOverlay: true);

    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (_) => FlyingProductWidget(
        product: product,
        startPosition: startPosition,
        startSize: startSize,
        endPosition: endPosition,
        onComplete: () {
          entry.remove();
          controller.triggerFabBounce(); // ✅ bounce on landing
        },
      ),
    );

    overlay.insert(entry);
  }

  Widget _buildCartItem(CartItem item, HomeController controller) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Product Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${item.product.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Quantity Controls
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                color: const Color(0xFF6C63FF),
                iconSize: 24,
                onPressed: () {
                  if (item.quantity > 1) {
                    controller.updateQuantity(item.product.id, item.quantity - 1);
                  } else {
                    controller.removeFromCart(item.product.id);
                  }
                },
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Text(
                  '${item.quantity}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                color: const Color(0xFF6C63FF),
                iconSize: 24,
                onPressed: () {
                  controller.updateQuantity(item.product.id, item.quantity + 1);
                },
              ),
            ],
          ),

          // Total Price
          SizedBox(
            width: 70,
            child: Text(
              '\$${item.totalPrice.toStringAsFixed(2)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Color(0xFF6C63FF),
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? Colors.black : Colors.grey[600],
          ),
        ),
        Text(
          '\$${amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: isTotal ? 20 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
            color: isTotal ? const Color(0xFF6C63FF) : Colors.black,
          ),
        ),
      ],
    );
  }


  Widget _emptyView() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSlide(
              offset: controller.isShowingTextNotFound.value
                  ? const Offset(0, 0)
                  : const Offset(0, 0.2),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOut,
              child: AnimatedOpacity(
                opacity: controller.isShowingTextNotFound.value ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 400),
                child: Transform.translate(
                  offset: const Offset(-14, 110),
                  child: const Text(
                    'No Shop found!',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: SizedBox(
                width: 300,
                height: 300,
                child: Transform.scale(
                  scale: 1.3,
                  child: Lottie.asset(
                    'assets/lottie/lottie_searching_items.json',
                    fit: BoxFit.contain,
                    controller: controller.animLoadingController,
                    repeat: true,
                    onLoaded: (composition) {
                      controller.animLoadingController.duration = composition.duration;
                      controller.playAnimNotFound();
                    },
                  ),
                ),
              ),
            ),

            /// Because of Lottie widget has padding vertical
            Transform.translate(
              offset: const Offset(0, -24),
              child: IgnorePointer(
                ignoring: !controller.isShowingTextNotFound.value,
                child: AnimatedScale(
                  alignment: Alignment.center,
                  scale: controller.isShowingTextNotFound.value ? 1 : 0.8,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                  child: AnimatedOpacity(
                    opacity: controller.isShowingTextNotFound.value ? 1 : 0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    child: ElevatedButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        controller.gotoShopList();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Create a business'),
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      );
    });
  }
}
