import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../../core/constants/firestore_collections.dart';
import '../../../shared/widgets/feedback/app_snackbar.dart';
import '../models/offer_model.dart';

class OffersController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<OfferModel> offers = [];
  bool isLoading = true;
  String? errorMessage;
  String searchQuery = '';
  String selectedStatus = 'all';

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  @override
  void onInit() {
    super.onInit();
    listenOffers();
  }

  void listenOffers() {
    _sub?.cancel();
    isLoading = true;
    errorMessage = null;
    update();

    _sub = _firestore
        .collection(FirestoreCollections.offers)
        .snapshots()
        .listen(
          (snap) {
            final list = snap.docs
                .map(OfferModel.fromFirestore)
                .toList()
              ..sort((a, b) {
                final da = a.createdAt;
                final db = b.createdAt;
                if (da == null && db == null) return 0;
                if (da == null) return 1;
                if (db == null) return -1;
                return db.compareTo(da);
              });
            offers = list;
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

  List<OfferModel> get filteredOffers {
    final q = searchQuery.trim().toLowerCase();
    return offers.where((offer) {
      if (selectedStatus != 'all' &&
          offer.status.toLowerCase() != selectedStatus) {
        return false;
      }
      if (q.isEmpty) return true;
      return offer.providerEmail.toLowerCase().contains(q) ||
          offer.taskId.toLowerCase().contains(q) ||
          offer.description.toLowerCase().contains(q) ||
          offer.installationType.toLowerCase().contains(q);
    }).toList();
  }

  List<OfferModel> offersForTask(String taskId) =>
      offers.where((o) => o.taskId == taskId).toList();

  List<OfferModel> doneOffersForProvider(String providerEmail) => offers
      .where(
        (o) =>
            o.providerEmail.toLowerCase() == providerEmail.toLowerCase() &&
            o.status == 'done',
      )
      .toList();

  int get doneOffersCount => offers.where((o) => o.status == 'done').length;

  double get doneOffersGross => offers
      .where((o) => o.status == 'done')
      .fold<double>(0, (acc, o) => acc + o.price);

  void setSearchQuery(String query) {
    searchQuery = query;
    update();
  }

  void setStatusFilter(String status) {
    selectedStatus = status;
    update();
  }

  Future<bool> updateOfferStatus(String offerId, String newStatus) async {
    try {
      await _firestore
          .collection(FirestoreCollections.offers)
          .doc(offerId)
          .update({'status': newStatus});
      AppSnackbar.success('${'change_status'.tr}: ${'status_$newStatus'.tr}');
      return true;
    } catch (e) {
      AppSnackbar.error(e.toString());
      return false;
    }
  }

  Future<void> deleteOffer(String offerId) async {
    try {
      await _firestore
          .collection(FirestoreCollections.offers)
          .doc(offerId)
          .delete();
      AppSnackbar.success('delete'.tr);
    } catch (e) {
      AppSnackbar.error(e.toString());
    }
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
