import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../../core/constants/firestore_collections.dart';
import '../../../shared/widgets/feedback/app_snackbar.dart';
import '../models/rate_model.dart';

class RatesController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<RateModel> rates = [];
  bool isLoading = true;
  String? errorMessage;
  String searchQuery = '';
  int selectedStars = 0; // 0 = all

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  @override
  void onInit() {
    super.onInit();
    listenRates();
  }

  void listenRates() {
    _sub?.cancel();
    isLoading = true;
    errorMessage = null;
    update();

    _sub = _firestore
        .collection(FirestoreCollections.rates)
        .snapshots()
        .listen(
          (snap) {
            final list = snap.docs
                .map(RateModel.fromFirestore)
                .toList()
              ..sort((a, b) {
                final da = a.createdAt;
                final db = b.createdAt;
                if (da == null && db == null) return 0;
                if (da == null) return 1;
                if (db == null) return -1;
                return db.compareTo(da);
              });
            rates = list;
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

  List<RateModel> get filteredRates {
    final q = searchQuery.trim().toLowerCase();
    return rates.where((r) {
      if (selectedStars > 0 && r.rate != selectedStars) return false;
      if (q.isEmpty) return true;
      return r.providerEmail.toLowerCase().contains(q) ||
          r.raterEmail.toLowerCase().contains(q) ||
          r.comment.toLowerCase().contains(q) ||
          r.taskId.toLowerCase().contains(q);
    }).toList();
  }

  List<RateModel> ratesForProvider(String providerEmail) => rates
      .where(
        (r) => r.providerEmail.toLowerCase() == providerEmail.toLowerCase(),
      )
      .toList();

  void setSearchQuery(String query) {
    searchQuery = query;
    update();
  }

  void setStarFilter(int stars) {
    selectedStars = stars;
    update();
  }

  /// Deletes a review and recalculates the provider's average rating in Firestore.
  Future<void> deleteRate(RateModel rate) async {
    try {
      await _firestore
          .collection(FirestoreCollections.rates)
          .doc(rate.id)
          .delete();

      if (rate.providerEmail.isNotEmpty) {
        final remaining = await _firestore
            .collection(FirestoreCollections.rates)
            .where('provider_email', isEqualTo: rate.providerEmail)
            .get();

        double avg = 0;
        if (remaining.docs.isNotEmpty) {
          final total = remaining.docs.fold<int>(
            0,
            (acc, d) => acc + ((d.data()['rate'] as num?)?.round() ?? 0),
          );
          avg = double.parse((total / remaining.docs.length).toStringAsFixed(2));
        }

        final providerSnap = await _firestore
            .collection(FirestoreCollections.providers)
            .where('email', isEqualTo: rate.providerEmail)
            .get();
        for (final doc in providerSnap.docs) {
          await doc.reference.update({'rate': avg});
        }
      }

      AppSnackbar.success('recalc_rating'.tr);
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
