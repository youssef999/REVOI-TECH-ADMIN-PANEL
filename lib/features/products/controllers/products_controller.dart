import 'dart:async';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../../core/constants/firestore_collections.dart';
import '../../../core/services/storage_service.dart';
import '../../../shared/widgets/feedback/app_snackbar.dart';
import '../models/product_model.dart';

class ProductsController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<ProductModel> products = [];
  bool isLoading = true;
  String? errorMessage;
  String searchQuery = '';
  String selectedCategory = 'all';

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  @override
  void onInit() {
    super.onInit();
    listenProducts();
  }

  void listenProducts() {
    _sub?.cancel();
    isLoading = true;
    errorMessage = null;
    update();

    _sub = _firestore
        .collection(FirestoreCollections.products)
        .snapshots()
        .listen(
          (snap) {
            final list = snap.docs
                .map(ProductModel.fromFirestore)
                .toList()
              ..sort((a, b) {
                final da = a.createdAt;
                final db = b.createdAt;
                if (da == null && db == null) return 0;
                if (da == null) return 1;
                if (db == null) return -1;
                return db.compareTo(da);
              });
            products = list;
            isLoading = false;
            errorMessage = null;
            update();
          },
          onError: (Object e) {
            isLoading = false;
            errorMessage = e.toString();
            update();
          },
        );
  }

  List<String> get categories {
    final set = <String>{};
    for (final p in products) {
      if (p.category.trim().isNotEmpty) set.add(p.category.trim());
    }
    final list = set.toList()..sort();
    return list;
  }

  List<ProductModel> get filteredProducts {
    final q = searchQuery.trim().toLowerCase();
    return products.where((p) {
      if (selectedCategory != 'all' &&
          p.category.trim().toLowerCase() != selectedCategory.toLowerCase()) {
        return false;
      }
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) ||
          p.nameAr.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q) ||
          p.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    update();
  }

  void setCategoryFilter(String category) {
    selectedCategory = category;
    update();
  }

  Future<bool> addProduct(ProductModel product) async {
    try {
      await _firestore
          .collection(FirestoreCollections.products)
          .add(product.toFirestore(isNew: true));
      AppSnackbar.success('add_product'.tr);
      return true;
    } catch (e) {
      AppSnackbar.error(e.toString());
      return false;
    }
  }

  Future<bool> updateProduct(ProductModel product) async {
    try {
      await _firestore
          .collection(FirestoreCollections.products)
          .doc(product.id)
          .update(product.toFirestore(isNew: false));
      AppSnackbar.success('edit_product'.tr);
      return true;
    } catch (e) {
      AppSnackbar.error(e.toString());
      return false;
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      await _firestore
          .collection(FirestoreCollections.products)
          .doc(id)
          .delete();
      AppSnackbar.success('delete'.tr);
    } catch (e) {
      AppSnackbar.error(e.toString());
    }
  }

  Future<String?> uploadProductImage(
    Uint8List bytes,
    String fileName, {
    String? oldUrl,
  }) async {
    try {
      return await StorageService.replaceBytes(
        folder: 'products',
        bytes: bytes,
        fileName: fileName,
        oldUrl: oldUrl,
      );
    } catch (e) {
      AppSnackbar.error(e.toString());
      return null;
    }
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
