import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pos_sample/app/core/di/controller_locator.dart';
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:flutter_pos_sample/app/modules/common/title_bar_state.dart';
import 'package:flutter_pos_sample/app/modules/home/payment_dialog.dart';
import 'package:flutter_pos_sample/app/modules/shop_list/shop_list_view.dart';
import 'package:flutter_pos_sample/app/modules/status/status_screen.dart';
import 'package:flutter_pos_sample/app/network/firestore_service.dart';
import 'package:flutter_pos_sample/util/shared_pref.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_navigation/src/snackbar/snackbar.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_ticket_provider_mixin.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';

import '../../../util/dev_log.dart';
import '../../../util/fullscreen_menu.dart';
import '../../../util/utils.dart';
import '../../core/di/repository_locator.dart';
import '../../model/cart_item.dart';
import '../../model/product.dart';
import '../../model/shop_owner_model.dart';
import '../../theme/app_colors.dart';
import '../side_menu/side_menu_controller.dart';
import '../side_menu/side_menu_view.dart';
import 'order/items/checkout_step.dart';
import 'order/order_cart_screen.dart';

class HomeController extends BaseController with GetSingleTickerProviderStateMixin {

  /// place holder animation controller
  late AnimationController animLoadingController;

  final scaffoldKey = GlobalKey<ScaffoldState>();
  void openDrawer() => scaffoldKey.currentState?.openDrawer();
  Future<void> closeDrawer() async {
    if (scaffoldKey.currentState?.isDrawerOpen == true) {
      Get.back(); // closes the drawer
      await Future.delayed(const Duration(milliseconds: 180));
    }
  }

  /// ShopOwner List
  final RxList<ShopOwnerModel> shopOwnerList = <ShopOwnerModel>[].obs;
  int get shopOwnerCount => shopOwnerList.length;
  final isShowingTextNotFound = false.obs;
  late final owerListFetched = false.obs;
  final _currentOwnerShopSelected = Rxn<ShopOwnerModel>();


  /// UI States
  final isSearchEnabled = false.obs;

  /// Cashier
  final RxList<Product> products = <Product>[].obs;
  final RxList<Product> filteredProducts = <Product>[].obs;
  final RxList<CartItem> cartItems = <CartItem>[].obs;
  final isCartWidgetAnimated = false.obs;
  final RxString selectedCategory = 'All'.obs;
  final RxString searchQuery = ''.obs;
  final TextEditingController searchController = TextEditingController();
  final searchFocusNode = FocusNode();
  final pressedProductId = RxnString();
  final fabKey = GlobalKey();
  final fabBounceTick = 0.obs;
  final Rx<CheckoutStep> checkoutStep = CheckoutStep.cart.obs;

  final List<String> categories = ['All', 'Food', 'Drinks', 'Snacks', 'Other', 'Foods', 'Drinsks', 'Snacsks', 'Othser'];
  final ScrollController catScrollCtrl = ScrollController();
  final GlobalKey catRowKey = GlobalKey();
  late final List<GlobalKey> categoryKeys;

  void initCategoryKeys(List<String> categories) {
    categoryKeys = List.generate(categories.length, (_) => GlobalKey());
  }

  void addToCart2(ShopOwnerModel product) {
    shopOwnerList.add(product);
  }

  void toggleSearchBar() {
    isSearchEnabled.value = !isSearchEnabled.value;
    if (isSearchEnabled.value) {
      searchFocusNode.requestFocus();
    } else {
      searchFocusNode.unfocus();
      searchController.clear();
      searchProducts('');
    }
  }

  void setCurrentOwnerShopSelected(ShopOwnerModel shopOwnerModel) {
    _currentOwnerShopSelected.value = shopOwnerModel;
    SharedPref.setString(ShopOwnerModel.kSelectedShopId, shopOwnerModel.shopId);
  }

  ShopOwnerModel? get currentOwnerShopSelected => _currentOwnerShopSelected.value;

  void triggerFabBounce() {
    fabBounceTick.value++;
  }

  void tapProduct(Product product) {
    pressedProductId.value = product.id;

    addToCart(product);
    HapticFeedback.lightImpact();

    Future.delayed(const Duration(milliseconds: 100), () {
      // reset only if still same product
      if (pressedProductId.value == product.id) {
        pressedProductId.value = null;
      }
    });
  }

  @override
  void onInit() {
    super.onInit();

    animLoadingController = AnimationController(
      vsync: this,
      lowerBound: 0.0,
      upperBound: 1,
    );
    initCategoryKeys(categories);
  }

  void loadProducts() {
    // TODO: Load from Firestore
    products.value = [
      // Food
      Product(
        id: '1',
        name: 'BurgerBurgerBurgerBurger',
        categoryId: 'Food',
        price: 5.99,
        imageUrl: 'https://i0.wp.com/cdn-prod.medicalnewstoday.com/content/images/articles/272/272782/oranges-in-a-box.jpg?w=1155&h=1444',
        stock: 50,
      ),
      Product(
        id: '2',
        name: 'Pizza',
        categoryId: 'Food',
        price: 8.99,
        imageUrl: 'https://res.cloudinary.com/dfutpnnyx/image/upload/v1768352681/cafe_sb6hab.png',
        stock: 30,
      ),
      Product(
        id: '3',
        name: 'Sandwich',
        categoryId: 'Food',
        price: 4.99,
        imageUrl: 'https://res.cloudinary.com/dfutpnnyx/image/upload/v1768352683/mart_idved1.png',
        stock: 40,
      ),
      Product(
        id: '4',
        name: 'Hot Dog',
        categoryId: 'Food',
        price: 3.99,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 60,
      ),
      Product(
        id: '5',
        name: 'Pasta',
        categoryId: 'Food',
        price: 7.49,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 35,
      ),
      Product(
        id: '6',
        name: 'Steak',
        categoryId: 'Food',
        price: 12.99,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 20,
      ),
      Product(
        id: '7',
        name: 'Salad',
        categoryId: 'Food',
        price: 6.49,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 45,
      ),
      Product(
        id: '8',
        name: 'Fried Rice',
        categoryId: 'Food',
        price: 5.49,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 55,
      ),

      // Drinks
      Product(
        id: '9',
        name: 'Coke',
        categoryId: 'Drinks',
        price: 1.99,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 100,
      ),
      Product(
        id: '10',
        name: 'Pepsi',
        categoryId: 'Drinks',
        price: 1.99,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 95,
      ),
      Product(
        id: '11',
        name: 'Sprite',
        categoryId: 'Drinks',
        price: 1.99,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 90,
      ),
      Product(
        id: '12',
        name: 'Coffee',
        categoryId: 'Drinks',
        price: 2.99,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 80,
      ),
      Product(
        id: '13',
        name: 'Tea',
        categoryId: 'Drinks',
        price: 2.49,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 75,
      ),
      Product(
        id: '14',
        name: 'Water',
        categoryId: 'Drinks',
        price: 0.99,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 200,
      ),
      Product(
        id: '15',
        name: 'Orange Juice',
        categoryId: 'Drinks',
        price: 3.49,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 70,
      ),
      Product(
        id: '16',
        name: 'Smoothie',
        categoryId: 'Drinks',
        price: 4.99,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 40,
      ),
      Product(
        id: '17',
        name: 'Milkshake',
        categoryId: 'Drinks',
        price: 4.49,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 50,
      ),
      Product(
        id: '18',
        name: 'Lemonade',
        categoryId: 'Drinks',
        price: 2.99,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 65,
      ),

      // Snacks
      Product(
        id: '19',
        name: 'Chips',
        categoryId: 'Snacks',
        price: 1.49,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 120,
      ),
      Product(
        id: '20',
        name: 'Cookies',
        categoryId: 'Snacks',
        price: 2.49,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 85,
      ),
      Product(
        id: '21',
        name: 'Popcorn',
        categoryId: 'Snacks',
        price: 1.99,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 100,
      ),
      Product(
        id: '22',
        name: 'Candy Bar',
        categoryId: 'Snacks',
        price: 1.29,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 150,
      ),
      Product(
        id: '23',
        name: 'Nuts',
        categoryId: 'Snacks',
        price: 3.49,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 70,
      ),
      Product(
        id: '24',
        name: 'Pretzels',
        categoryId: 'Snacks',
        price: 1.79,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 90,
      ),
      Product(
        id: '25',
        name: 'Crackers',
        categoryId: 'Snacks',
        price: 2.29,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 80,
      ),
      Product(
        id: '26',
        name: 'Chocolate',
        categoryId: 'Snacks',
        price: 1.99,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 110,
      ),

      // Other
      Product(
        id: '27',
        name: 'Ice Cream',
        categoryId: 'Other',
        price: 3.99,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 60,
      ),
      Product(
        id: '28',
        name: 'Cake Slice',
        categoryId: 'Other',
        price: 4.49,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 25,
      ),
      Product(
        id: '29',
        name: 'Donut',
        categoryId: 'Other',
        price: 1.49,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 95,
      ),
      Product(
        id: '30',
        name: 'Muffin',
        categoryId: 'Other',
        price: 2.49,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 70,
      ),
      Product(
        id: '31',
        name: 'Brownie',
        categoryId: 'Other',
        price: 2.99,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 50,
      ),
      Product(
        id: '32',
        name: 'Pie Slice',
        categoryId: 'Other',
        price: 3.49,
        imageUrl: 'https://via.placeholder.com/150',
        stock: 30,
      ),
    ];
    filteredProducts.value = products;
  }

  void filterByCategory(String category) {
    selectedCategory.value = category;
    applyFilters();
  }

  void scrollChipToCenter(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!catScrollCtrl.hasClients) return;

      // Get the thing we need to measure
      final ctx = categoryKeys[index].currentContext;
      if (ctx == null) return;

      // Convert widgets into measurable boxes
      // RenderBox is Flutter’s “real size + position” object.
      /// how wide is the chip?
      /// where is it on screen?
      /// how wide is the viewport?
      final renderObject = ctx.findRenderObject();
      if (renderObject == null) return;

      final viewport = RenderAbstractViewport.of(renderObject);

      final reveal = viewport.getOffsetToReveal(renderObject, 0.5); // center
      final min = catScrollCtrl.position.minScrollExtent;
      final max = catScrollCtrl.position.maxScrollExtent;

      final target = reveal.offset.clamp(min, max).toDouble();

      catScrollCtrl.animateTo(
        target,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void searchProducts(String query) {
    searchQuery.value = query;
    applyFilters();
  }

  void applyFilters() {
    filteredProducts.value = products.where((product) {
      final matchesCategory = selectedCategory.value == 'All' || product.categoryId == selectedCategory.value;
      final matchesSearch = product.name.toLowerCase()
          .contains(searchQuery.value.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  void addToCart(Product product) {
    final existingIndex = cartItems.indexWhere((item) => item.product.id == product.id);

    if (existingIndex != -1) {
      if (cartItems[existingIndex].quantity < product.stock) {
        cartItems[existingIndex].quantity++;
        cartItems.refresh();
      } else {
        Get.snackbar(
          'Out of Stock',
          'Maximum available quantity reached',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.withValues(alpha: 0.8),
          colorText: Colors.white,
        );
      }
    } else {
      cartItems.add(CartItem(product: product));
    }
  }

  void removeFromCart(String productId) {
    cartItems.removeWhere((item) => item.product.id == productId);
  }

  void updateQuantity(String productId, int newQuantity) {
    final index = cartItems.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      if (newQuantity <= 0) {
        removeFromCart(productId);
      } else if (newQuantity <= cartItems[index].product.stock) {
        cartItems[index].quantity = newQuantity;
        cartItems.refresh();
      }
    }
  }

  double get subtotal => cartItems.fold(0, (sum, item) => sum + item.totalPrice);
  double get tax => subtotal * 0.1; // 10% tax
  double get total => subtotal + tax;
  int get totalItems => cartItems.fold(0, (sum, item) => sum + item.quantity);

  void clearCart() {
    cartItems.clear();
  }

  void processPayment() {
    // TODO: Implement payment processing
    Get.dialog(
      PaymentDialog(total: total),
    );
  }

  Future<void> goNextStep() async {
    setLoading(true);
    await Future.delayed(const Duration(milliseconds: 500));
    setLoading(false);
    checkoutStep.value = switch (checkoutStep.value) {
      CheckoutStep.cart => CheckoutStep.selectPayment,
      CheckoutStep.selectPayment => CheckoutStep.confirm,
      CheckoutStep.confirm => CheckoutStep.confirm,
    };
  }

  void goPreviousStep() {
    checkoutStep.value = switch (checkoutStep.value) {
      CheckoutStep.confirm => CheckoutStep.selectPayment,
      CheckoutStep.selectPayment => CheckoutStep.cart,
      CheckoutStep.cart => CheckoutStep.cart,
    };
  }

  void resetCheckout() {
    checkoutStep.value = CheckoutStep.cart;
  }

  void startCheckout() {
    resetCheckout();
    OrderCartScreen.show(Get.context!);
  }

  void playAnimNotFound() {
    animLoadingController
        .forward(from: 0.0)
        .whenComplete(() {
          if (owerListFetched.value) {
            isShowingTextNotFound.value = shopOwnerList.isEmpty;
            return;
          }
          playAnimNotFound();
        }
    );
  }

  // void playAnimLoading() {
  //   animLoadingController
  //       .forward(from: 0.0)
  //       .whenComplete(() => playAnimLoading());
  // }

  void clearCart2() {
    shopOwnerList.clear();
  }

  @override
  void onClose() {
    animLoadingController.dispose();
    super.onClose();
  }

  void openMenu() {
    FullscreenMenu.open(
      child: GetBuilder<SideMenuController>(
        init: SideMenuController(),
        builder: (_) => SideMenuView(),
      ),
    );
  }
  void closeMenu() => FullscreenMenu.close();

  @override
  Future<void> onReady() async {
    super.onReady();
    // configureTitleBar(TitleBarState.hidden());

    setSafeAreaColor(AppColors.backgroundColor);
    loadProducts();
    await checkOwnerShop();
    // if (!isShopExist) {
    //   alertConfirm(
    //       title: 'No shops',
    //       message: 'You don’t have any shops yet. Create one now?',
    //       actionsBuilder: (handle) => [
    //         TextButton(
    //             child: const Text('Cancel'),
    //             onPressed: () {
    //               handle.dismiss();
    //             }
    //         ),
    //         TextButton(
    //             child: const Text('Create'),
    //             onPressed: () {
    //               handle.dismiss();
    //               gotoShopList();
    //             }
    //         ),
    //       ]
    //   );
    // }
  }

  Future<void> gotoShopList() async {
    final result = await ShopListView.routeTo();

    // ✅ Check if shop was created successfully
    if (result != null) {
      // Navigate to Status Screen
      // await Get.toNamed(Routes.STATUS, arguments: config);
      await StatusScreen.launch(result.config);

      playAnimNotFound();

      await checkOwnerShop();
    }
  }

  void removeTitle() {
    configureTitleBar(TitleBarState.hidden());
  }

  void onTapMenu() {
    openDrawer();
    // openMenu();

  }

  Future<bool> checkOwnerShop() async {
    isShowingTextNotFound.value = false;
    owerListFetched.value = false;
    final shopRepo = RepositoryLocator.shopOwnerRepo;
    final shopOwner = await shopRepo.fetchListBy(
        ShopOwnerModel.kOwnerUids,
        ControllerLocator.userController.userInfo.uid,
        queryCondition: QueryCondition.arrayContains,
        orderBy: ShopOwnerModel.kCreatedAt,
        descending: true
    );
    var result = false;
    if (shopOwner != null) {
      DevLog.eWithTag("ShopOwner", "Has Shop");
      for (final entry in shopOwner.asMap().entries) {
        final index = entry.key;
        final element = entry.value;

        final pretty = Utils.prettify(element.toJson());
        DevLog.eWithTag("ShopOwner Item [$index]", pretty);
      }

      await Future.delayed(const Duration(seconds: 1));
      shopOwnerList.addAll(shopOwner);

      // set the saved ShopID
      if (await SharedPref.containsKey(ShopOwnerModel.kSelectedShopId)) {
        final selectedShopId = await SharedPref.getString(ShopOwnerModel.kSelectedShopId);
        final shopOwnerModel = shopOwnerList.firstWhere((element) => element.shopId == selectedShopId);

        // select shop where the saved shopId the same
        setCurrentOwnerShopSelected(shopOwnerModel);
      } else {

        // select first shop
        setCurrentOwnerShopSelected(shopOwnerList.first);
      }
      result = true;
    } else {
      result = false;
    }

    owerListFetched.value = true;
    return result;



    // DevLog.eWithTag("ShopOwner", "No Shop");
    // final creating = await shopRepo.createWithId("meow",
    //     ShopOwnerModel(
    //       shopId: "meow",
    //       shopName: "shopName",
    //       shopOwnerUIds: [ControllerLocator.userController.userInfo.uid],
    //     )
    // );
    //
    // if (creating) {
    //   DevLog.eWithTag("ShopOwner", "Created");
    // } else {
    //   DevLog.eWithTag("ShopOwner", "Create Failed");
    // }
    // final UserModel userModel = await RepositoryLocator.userRepo.getById(userController.userInfo.uid) ?? UserModel();
    //
    // final UserModel updatedUser = userModel.copyWith(
    //   username: "pheng1",
    // );
    //
    // RepositoryLocator.userRepo.update(userController.userInfo.uid, updatedUser);
  }

}
