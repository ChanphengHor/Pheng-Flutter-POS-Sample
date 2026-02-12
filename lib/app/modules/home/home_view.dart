import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
import '../shop_list/pager/select_shop_pager.dart';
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
            _titleBarSearchBar(),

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
      // bottomNavigationBar: _buildCartBottomBar(controller, context),
//       floatingActionButton: Obx(() {
//         if (controller.cartItems.isEmpty) return const SizedBox.shrink();
//
//         // Rebuild the bounce animation each time tick changes
//         final tick = controller.fabBounceTick.value;
//
//         return TweenAnimationBuilder<double>(
//           key: ValueKey('fab_bounce_$tick'),
//           tween: Tween(begin: 1.0, end: 1.0),
//           duration: const Duration(milliseconds: 380),
//           curve: Curves.elasticOut,
//           builder: (context, value, child) {
//             // When elasticOut runs, it overshoots naturally if begin < end.
//             // So we start slightly smaller by using a separate tween trick:
//             return Transform.scale(
//               scale: value,
//               child: child,
//             );
//           },
//           // child is the actual FAB
//           child: Transform.scale(
//             scale: 0.92, // start point for the elastic bounce
//             child: FloatingActionButton.extended(
//               key: controller.fabKey,
//               onPressed: () => _showCartBottomSheet(context, controller),
//               backgroundColor: AppColors.primary,
//               icon: const Icon(Icons.shopping_cart, color: Colors.white),
//               label: Text(
//                 '${controller.totalItems}',
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//           ),
//         );
//       }),
// // Custom location with offset
//       floatingActionButtonLocation: FloatingActionButtonLocation.centerTop,
    );
  }

  Widget _titleBarSearchBar() {
    return Obx(() {
      return TitleBar(
        title: '',
        showBackButton: false,
        showXButton: false,
        centerTitle: false,
        titleOptions: [
          TitleOptions.left(
            [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.menu, color: Colors.white),
                    onPressed: controller.openDrawer,
                    padding: EdgeInsets.zero,
                  ),
                  Flexible(
                    fit: FlexFit.loose,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: controller
                                .currentOwnerShopSelected?.shopIcon ??
                                '',
                            width: 36,
                            height: 36,
                            fit: BoxFit.cover,
                            placeholder: (context, url) =>
                                iconPlaceholder(),
                            errorWidget: (context, url, error) =>
                                iconPlaceholder(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          fit: FlexFit.loose,
                          child: Text(
                            controller.currentOwnerShopSelected
                                ?.shopName ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          TitleOptions.right(
              [
                SizedBox(
                  width: 32,
                  height: 32,
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => controller.toggleSearchBar(),
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 180),
                          switchInCurve: Curves.easeOut,
                          switchOutCurve: Curves.easeIn,
                          transitionBuilder: (child, anim) {
                            return ScaleTransition(
                              scale: Tween<double>(begin: 0.85, end: 1.0)
                                  .animate(anim),
                              child: FadeTransition(
                                  opacity: anim, child: child),
                            );
                          },
                          child: Icon(
                            controller.isSearchEnabled.value
                                ? Icons.close
                                : Icons.search,
                            key: ValueKey(controller.isSearchEnabled.value),
                            // important
                            color: AppColors.primary,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(width: 16,)
              ]
          )
        ],
      );
    });
  }

  Widget _shopOwnerList() {
    return Column(
      children: [
        _animatedSearchBar(controller),
        Expanded(child: _buildProductGrid(controller)),
      ],
    );
  }

  Widget _animatedSearchBar(HomeController controller) {
    return Obx(() {
      final isSearchShow = controller.isSearchEnabled.value;
      return Container(
        decoration: BoxDecoration(
          color: AppColors.primary,
        ),
        child: TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeInOutCubic,
          tween: Tween(begin: 0.0, end: isSearchShow ? 1.0 : 0.0),
          builder: (context, t, child) {
            return ClipRect(
              clipBehavior: Clip.hardEdge,
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: t,
                child: Opacity(
                  opacity: t.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: 0.98 + (0.02 * t),
                    alignment: Alignment.topCenter,
                    child: child,
                  ),
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                SizedBox(
                  height: 46,
                  child: TextField(
                    controller: controller.searchController,
                    focusNode: controller.searchFocusNode,
                    onChanged: controller.searchProducts,
                    decoration: InputDecoration(
                      hintText: 'Search products...',
                      prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                      suffixIcon: IconButton(
                          color: Colors.grey,
                          iconSize: 24,
                          onPressed: () {
                            controller.searchController.clear();
                            controller.searchProducts('');
                          },
                          icon: Icon(Icons.close, color: Colors.grey)
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildProductGrid(HomeController controller) {
    return Obx(() {
      double _lastTriggerOffset = 0;
      bool _hidden = false;
      return Stack(
        children: [
          if (controller.filteredProducts.isEmpty)
            const Center(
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
            )
          else
            GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16 + 48, 16, 16 + 80),
              cacheExtent: 1000,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.75,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: controller.filteredProducts.length,
              itemBuilder: (context, index) {
                final product = controller.filteredProducts[index];
                return RepaintBoundary(
                  child: _buildProductCard(product, controller),
                );
              },
            ),

          _categoryFilters(),
          _bottomBarCart()
        ]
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
              return
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    // 1) Add to cart FIRST (so the FAB appears)
                    controller.addToCart(product);

                    // 2) Wait a frame for the FAB to render
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      // 3) Start rect (product card)
                      final cardBox = cardContext.findRenderObject() as RenderBox?;
                      if (cardBox == null) return;
                      final startPos = cardBox.localToGlobal(Offset.zero);
                      final startSize = cardBox.size;

                      // 4) End position (FAB) - now it exists!
                      RenderBox? fabBox = controller.fabKey.currentContext?.findRenderObject() as RenderBox?;
                      var endPos = fabBox != null
                          ? fabBox.localToGlobal(fabBox.size.center(Offset.zero))
                          : Offset(50, MediaQuery.of(cardContext).size.height - 50,
                      );

                      if (!controller.isCartWidgetAnimated.value) {
                        endPos = Offset(50, MediaQuery.of(cardContext).size.height - 80);
                      }

                      // 5) Show flying animation
                      _showFlyingProductAnimation(
                        context: cardContext,
                        product: product,
                        startPosition: startPos,
                        startSize: startSize,
                        endPosition: endPos,
                      );
                    });

                    // 6) Haptic feedback
                    HapticFeedback.lightImpact();
                  },
                  child: productCardUi(product),
                );

            },
          ),
        ),
      );
    });
  }

  Widget productCardUi(Product product) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide.none,
      ),
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        child: CachedNetworkImage(
                          imageUrl: product.imageUrl,
                          fit: BoxFit.cover,
                          alignment: Alignment.center,
                          httpHeaders: const {
                            'User-Agent': 'Mozilla/5.0',
                            'Accept':
                            'image/avif,image/webp,image/apng,image/*,*/*;q=0.8',
                          },
                          placeholder: (context, url) => const Center(
                            child: Icon(
                              Icons.fastfood,
                              size: 48,
                              color: Colors.grey,
                            ),
                          ),
                          errorWidget: (context, url, error) => const Center(
                            child: Icon(
                              Icons.fastfood,
                              size: 48,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          // Price badge
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              margin: const EdgeInsets.all(4),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: const BorderRadius.all(Radius.circular(16)),
              ),
              child: Text(
                '\$${product.price.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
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

  Widget _bottomBarCart() {
    final isShowingCart = controller.cartItems.isNotEmpty;
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      left: 0,
      right: 0,
      bottom: isShowingCart ? 0 : -100, // ← Slide up/down based on cart state
      onEnd: () {
        controller.isCartWidgetAnimated.value = isShowingCart;
        controller.setSafeAreaColor(isShowingCart ? Colors.white : AppColors.backgroundColor);
      },
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isShowingCart ? 1.0 : 0.0,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16 + 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.0),
                Colors.white.withValues(alpha: 0.9),
              ],
              stops: const [0.0, 1],
            ),
          ),
          child: Center(
            child: Row(
              children: [
                // left pill (cart count)
                InkWell(
                  onTap: () => controller.startCheckout(),
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    key: controller.fabKey,
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.shopping_cart, color: Colors.white),
                        const SizedBox(width: 6),
                        Text(
                          '${controller.totalItems}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // right pill (fills remaining width)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // price (ellipsizes)
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Total:',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                softWrap: false,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              Text(
                                '\$${controller.total.toStringAsFixed(2)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                softWrap: false,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 12),

                        // button pinned to the end
                        ElevatedButton(
                          onPressed: () {
                            controller.startCheckout();
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'View Cart',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _categoryFilters() {
    return Obx(() {
      final selectedCategory = controller.selectedCategory.value;
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: 0.9),
              Colors.white.withValues(alpha: 0.0),
            ],
            stops: const [0.0, 1],
          ),
        ),
        child: Card(
            margin: const EdgeInsets.only(top: 8, bottom: 8, left: 16, right: 16),
            elevation: 4,
            shadowColor: Colors.black.withValues(alpha: 0.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide.none,
            ),
            color: Colors.white,
            clipBehavior: Clip.antiAlias,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: SingleChildScrollView(
              controller: controller.catScrollCtrl,
              scrollDirection: Axis.horizontal,
              child: Row(
                key: controller.catRowKey,
                children: controller.categories
                    .asMap()
                    .entries
                    .map((entry) {
                  final index = entry.key;
                  final category = entry.value;
                  final isSelected = selectedCategory == category;
                  final showCrossBtn = (index != 0 && isSelected);

                  return Padding(
                    // make the item padding
                    padding: EdgeInsets.only(left: 5, right: 3 + ((index == controller.categories.length - 1) ? 2 : 0)),

                    // attach a Key to a whole group of widgets
                    child: KeyedSubtree(
                      key: controller.categoryKeys[index],
                      child: Material(
                        color: Colors.transparent,
                        // InkWell needs a Material ancestor to draw its ripple (ink) effect.
                        child: InkWell(
                          onTap: () {
                            controller.filterByCategory(category);
                            controller.scrollChipToCenter(index); // center the item
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeOutCubic,
                            constraints: const BoxConstraints(
                                minWidth: 48, minHeight: 34),
                            padding: EdgeInsets.fromLTRB(
                              14,
                              8,
                              showCrossBtn ? 8 : 14,
                              8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : Colors.grey.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.easeOut,
                                  style: TextStyle(
                                      color: isSelected ? Colors.white : Colors
                                          .black87,
                                      fontWeight:
                                      isSelected ? FontWeight.bold : FontWeight
                                          .w600,
                                      fontSize: 14
                                  ),
                                  child: Text(category),
                                ),

                                AnimatedSize(
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeOut,
                                  alignment: Alignment.centerLeft,
                                  child: showCrossBtn
                                      ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const SizedBox(width: 6),

                                      // Close button with its own ink + proper shape
                                      InkResponse(
                                        onTap: () {
                                          controller.filterByCategory('All');
                                          controller.scrollChipToCenter(0);
                                        },
                                        radius: 18,
                                        containedInkWell: true,
                                        highlightShape: BoxShape.circle,
                                        child: Container(
                                          padding: const EdgeInsets.all(2),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.3),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.close,
                                            size: 14,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                      : const SizedBox.shrink(),
                                ),


                                if (showCrossBtn) ...[
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
                      ),
            ),
        ),
      );
    }
    );
  }
}
