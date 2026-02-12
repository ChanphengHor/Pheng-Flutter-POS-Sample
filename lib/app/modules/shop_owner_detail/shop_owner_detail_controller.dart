// shop_owner_detail_controller.dart (add these methods)
import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pos_sample/app/modules/base/base_controller.dart';
import 'package:flutter_pos_sample/app/modules/common/toast/toast_config.dart';
import 'package:flutter_pos_sample/util/get_dialog.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../model/shop_owner_model.dart';
import '../../repo/shop_owner_repo.dart';
import '../home/home_controller.dart';

class ShopOwnerDetailController extends BaseController {
  late ShopOwnerModel shopOwnerModel;
  final nameController = TextEditingController();
  final focusNode = FocusNode();

  final RxList<ShopOwnerRole> ownerRoles = <ShopOwnerRole>[].obs;
  final RxBool isEditing = false.obs;
  final RxString shopName = ''.obs;
  final RxString shopIcon = ''.obs;
  final RxBool iconLoading = false.obs;

  final ShopOwnerRepo _shopOwnerRepo = ShopOwnerRepo();
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    shopOwnerModel = Get.arguments as ShopOwnerModel;
    ownerRoles.value = shopOwnerModel.ownerRoles;
    shopName.value = shopOwnerModel.shopName;
    shopIcon.value = shopOwnerModel.shopIcon;
    nameController.text = shopOwnerModel.shopName;
  }

  @override
  void onClose() {
    super.onClose();

  }

  // Add this method ↓
  String getRoleBadgeColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return '#FF6B6B';  // Red
      case 'manager':
        return '#45B7D1';  // Blue
      case 'staff':
        return '#4ECDC4';  // Teal
      default:
        return '#95E1D3';  // Light green
    }
  }

  void changeRole(String ownerUid, String newRole) {
    final index = ownerRoles.indexWhere((role) => role.ownerUid == ownerUid);
    if (index != -1) {
      ownerRoles[index] = ownerRoles[index].copyWith(ownerRole: newRole);

      // Update in Firestore
      //_updateShopOwnersInFirestore();

      Get.snackbar(
        'Success',
        'Role updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
      );
    }
  }

  void removeOwner(String ownerUid) {
    ownerRoles.removeWhere((role) => role.ownerUid == ownerUid);

    // Update in Firestore
    //_updateShopOwnersInFirestore();

    Get.snackbar(
      'Success',
      'Owner removed successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.withOpacity(0.8),
      colorText: Colors.white,
    );
  }

  Future<void> handleBack() async {
    if (isEditing.value) {
      final discard = await confirmDiscard();
      if (!discard) return;

      isEditing.value = false; // optional
      focusNode.unfocus();     // optional
    }

    Get.back(result: shopOwnerModel);
  }

  Future<bool> confirmDiscard() async {
    final result = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Discard Changes?'),
        content: const Text('Are you sure you want to discard your changes?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> updateShopInfo() async {
    isLoading.value = true;
    try {
      final updatedModel = shopOwnerModel.copyWith(
        shopName: shopName.value,
        shopIcon: shopIcon.value,
      );

      final success = await _shopOwnerRepo.update(
        shopOwnerModel.shopId,
        updatedModel,
      );

      if (!success) {
        showToast(ToastConfig.showError('Failed to update shop information.'));
        return;
      }

      shopOwnerModel = updatedModel;

      // if the item is selected, update the current owner shop selected
      if (shopOwnerModel.isSelected) {
        Get.find<HomeController>().setCurrentOwnerShopSelected(shopOwnerModel);
      }

      showToast(ToastConfig.show('Shop information updated successfully.'));
    } catch (e) {
      e.printError();
      showToast(ToastConfig.showError('An error occurred.'));
    } finally {
      isLoading.value = false;
    }
  }

  void selectForCashier() {
    if (!Get.isRegistered<HomeController>()) return;
    shopOwnerModel = shopOwnerModel.copyWith(isSelected: true);
    Get.find<HomeController>().setCurrentOwnerShopSelected(shopOwnerModel);
    showToast(ToastConfig.show("Shop is selected for doing cashier!"));
    update();
  }

  Future<void> pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null) {
        iconLoading.value = true;
        final imageUrl = await _uploadImageToCloudinary(image.path);
        shopIcon.value = imageUrl;
        iconLoading.value = false;
      }
    } catch (e) {
      iconLoading.value = false;
      Get.snackbar(
        'Error',
        'Failed to pick image: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    }
  }

  Future<void> pickImageFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (image != null) {
        isLoading.value = true;
        // TODO: Upload image to Cloudinary or your storage
        final imageUrl = await _uploadImageToCloudinary(image.path);
        shopIcon.value = imageUrl;
        isLoading.value = false;
      }
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Error',
        'Failed to capture image: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    }
  }

  Future<String> _uploadImageToCloudinary(String imagePath) async {
    final url = Uri.parse('https://api.cloudinary.com/v1_1/dfutpnnyx/upload');
    final request = http.MultipartRequest('POST', url)
      ..fields['upload_preset'] = 'pos_system_img'
      ..files.add(await http.MultipartFile.fromPath('file', imagePath));

    final response = await request.send();
    if (response.statusCode == 200) {
      final responseData = await response.stream.toBytes();
      final responseString = String.fromCharCodes(responseData);
      final jsonMap = jsonDecode(responseString);
      return jsonMap['url'];
    } else {
      throw Exception('Failed to upload image');
    }

  }

  Future<void> setEditing(bool isEdit) async {
    if (isEdit) {
      isEditing.value = true;

      if (nameController.text.isEmpty) {
        nameController.text = shopOwnerModel.shopName;
        shopName.value = shopOwnerModel.shopName;
      }

      focusNode.requestFocus();
      return;
    }

    final oldName = shopOwnerModel.shopName;
    final oldIcon = shopOwnerModel.shopIcon;

    final newName = nameController.text.trim();

    if (newName.isEmpty) {
      alertConfirm(
        title: 'Error',
        message: 'Shop name cannot be empty',
        confirmText: "OK",
      );
      focusNode.requestFocus();
      return;
    }

    // If nothing changed, just exit edit mode
    if (newName == oldName && oldIcon == shopIcon.value) {
      isEditing.value = false;
      focusNode.unfocus();
      return;
    }

    shopName.value = newName;
    focusNode.unfocus();

    // update shop name & shop icon in Firestore
    await updateShopInfo();
    isEditing.value = false;
  }




  void showEditShopDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Edit Shop Info',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3436),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Shop Icon Section
              Center(
                child: Column(
                  children: [
                    Obx(() =>
                        Stack(
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF6C63FF).withOpacity(0.3),
                              width: 3,
                            ),
                          ),
                          child: ClipOval(
                            child: CachedNetworkImage(
                              imageUrl: shopIcon.value,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => const Center(
                                child: CircularProgressIndicator(),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: Colors.grey[200],
                                child: const Icon(
                                  Icons.store,
                                  size: 60,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () => showImageSourceDialog(),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6C63FF),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 3,
                                ),
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )),
                    const SizedBox(height: 12),
                    Text(
                      'Tap to change icon',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Shop Name Field
              const Text(
                'Shop Name',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3436),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  hintText: 'Enter shop name',
                  prefixIcon: const Icon(Icons.store, color: Color(0xFF6C63FF)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF6C63FF),
                      width: 2,
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(color: Color(0xFF6C63FF)),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6C63FF),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Obx(() => ElevatedButton(
                      onPressed: isLoading.value
                          ? null
                          : () {
                        if (nameController.text.trim().isEmpty) {
                          Get.snackbar(
                            'Error',
                            'Shop name cannot be empty',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.red.withOpacity(0.8),
                            colorText: Colors.white,
                          );
                          return;
                        }
                        updateShopInfo();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C63FF),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: isLoading.value
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : const Text(
                        'Save',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    )),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showImageSourceDialog() {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Text(
              'Choose Image Source',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3436),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildImageSourceButton(
                    icon: Icons.photo_library,
                    label: 'Gallery',
                    onTap: () {
                      Get.back();
                      pickImageFromGallery();
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildImageSourceButton(
                    icon: Icons.camera_alt,
                    label: 'Camera',
                    onTap: () {
                      Get.back();
                      pickImageFromCamera();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      isDismissible: true,
      enableDrag: true,
    );
  }

  Widget _buildImageSourceButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.3)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: const Color(0xFF6C63FF)),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2D3436),
              ),
            ),
          ],
        ),
      ),
    );
  }
}