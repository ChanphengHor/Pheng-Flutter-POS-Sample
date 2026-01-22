import 'package:flutter_pos_sample/app/core/di/repository_locator.dart';
import 'package:flutter_pos_sample/app/model/shop_model.dart';
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:flutter_pos_sample/util/dev_log.dart';

class AdminController extends BaseController {

  final shopModels = <ShopModel>[
    ShopModel(
      index: 1,
      shopId: 'shop:cafe',
      shopName: 'Cafe',
      shopIcon: "https://res.cloudinary.com/dfutpnnyx/image/upload/v1768352681/cafe_sb6hab.png"
    ),
    ShopModel(
      index: 2,
      shopId: 'shop:restaurant',
      shopName: 'Restaurant',
      shopIcon: 'https://res.cloudinary.com/dfutpnnyx/image/upload/v1768352683/restanrant_ui3qbh.png'
    ),
    ShopModel(
      index: 3,
      shopId: 'shop:mini_mart',
      shopName: 'Mini Mart',
      shopIcon: "https://res.cloudinary.com/dfutpnnyx/image/upload/v1768352683/mart_idved1.png"
    ),
    ShopModel(
      index: 4,
      shopId: 'shop:salon',
      shopName: 'Beauty Salon',
      shopIcon: 'https://res.cloudinary.com/dfutpnnyx/image/upload/v1768352681/salon_geyeat.png'
    ),
    ShopModel(
      index: 5,
      shopId: 'shop:clothing',
      shopName: 'Clothing Shop',
      shopIcon: 'https://res.cloudinary.com/dfutpnnyx/image/upload/v1768352680/clothing_metrxw.png'
    ),
    ShopModel(
      index: 6,
      shopId: 'shop:cake',
      shopName: 'Cake Shop',
      shopIcon: 'https://res.cloudinary.com/dfutpnnyx/image/upload/v1768352680/cake_ylsdjd.png'
    ),
    ShopModel(
      index: 7,
      shopId: 'shop:mobile',
      shopName: 'Mobile Shop',
      shopIcon: 'https://res.cloudinary.com/dfutpnnyx/image/upload/v1768352680/mobile_s600ti.png'
    ),
    ShopModel(
      index: 8,
      shopId: 'shop:barbershop',
      shopName: 'Barbershop',
      shopIcon: 'https://res.cloudinary.com/dfutpnnyx/image/upload/v1768352752/other_rzmsyh.png'
    ),
    ShopModel(
      index: 9,
      shopId: 'shop:pharmacy',
      shopName: 'Pharmacy',
      shopIcon: 'https://res.cloudinary.com/dfutpnnyx/image/upload/v1768542922/pharmacy_yjknqm.png'
    ),
    ShopModel(
      index: 10,
      shopId: 'shop:laundry',
      shopName: 'Laundry',
      shopIcon: 'https://res.cloudinary.com/dfutpnnyx/image/upload/v1768352679/laundry_f420aj.png'
    ),
    ShopModel(
      index: 11,
      shopId: 'shop:other',
      shopName: 'Other Shop',
      shopIcon: 'https://res.cloudinary.com/dfutpnnyx/image/upload/v1768542923/others_ax8pwz.png'
    ),
  ];


  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();

    settingShop();
  }

  @override
  void onClose() {
    super.onClose();
  }

  Future<void> settingShop() async {
    final shopsMap = {
      for (var shop in shopModels) shop.shopId: shop
    };
    await RepositoryLocator.shopRepo.clearCollection();
    await RepositoryLocator.shopRepo.createBatchWithIds(shopsMap);
    final lastestIndex = await RepositoryLocator.shopRepo.getLatestIndex();
    DevLog.eWithTag("Shop List", "Lastest Index: $lastestIndex");
  }
}
