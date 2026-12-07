import 'dart:async';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../../core/constants/firestore_collections.dart';
import '../../../core/services/storage_service.dart';
import '../../../shared/widgets/feedback/app_snackbar.dart';
import '../models/ad_model.dart';

class AdsController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<AdModel> ads = [];
  bool isLoading = true;
  String? errorMessage;
  String searchQuery = '';

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  @override
  void onInit() {
    super.onInit();
    listenAds();
  }

  void listenAds() {
    _sub?.cancel();
    isLoading = true;
    errorMessage = null;
    update();

    _sub = _firestore
        .collection(FirestoreCollections.ads)
        .snapshots()
        .listen(
          (snap) {
            ads = snap.docs.map(AdModel.fromFirestore).toList();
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

  List<AdModel> get filteredAds {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return ads;
    return ads
        .where(
          (ad) =>
              ad.name.toLowerCase().contains(q) ||
              ad.providerEmail.toLowerCase().contains(q) ||
              ad.link.toLowerCase().contains(q),
        )
        .toList();
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    update();
  }

  Future<bool> addAd(AdModel ad) async {
    try {
      await _firestore
          .collection(FirestoreCollections.ads)
          .add(ad.toFirestore());
      AppSnackbar.success('add_ad'.tr);
      return true;
    } catch (e) {
      AppSnackbar.error(e.toString());
      return false;
    }
  }

  Future<bool> updateAd(AdModel ad) async {
    try {
      await _firestore
          .collection(FirestoreCollections.ads)
          .doc(ad.id)
          .update(ad.toFirestore());
      AppSnackbar.success('edit_ad'.tr);
      return true;
    } catch (e) {
      AppSnackbar.error(e.toString());
      return false;
    }
  }

  Future<void> deleteAd(String id) async {
    try {
      await _firestore
          .collection(FirestoreCollections.ads)
          .doc(id)
          .delete();
      AppSnackbar.success('delete'.tr);
    } catch (e) {
      AppSnackbar.error(e.toString());
    }
  }

  Future<String?> uploadAdImage(
    Uint8List bytes,
    String fileName, {
    String? oldUrl,
  }) async {
    try {
      return await StorageService.replaceBytes(
        folder: 'ads',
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
