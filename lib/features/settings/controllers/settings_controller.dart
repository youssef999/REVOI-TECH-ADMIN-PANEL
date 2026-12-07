import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../../core/constants/firestore_collections.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/feedback/app_snackbar.dart';

class SettingsController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// App commission as a percentage of completed-offer gross (e.g. 10 = 10%).
  double commissionPercent = 0;
  bool isLoading = true;
  bool isSaving = false;
  String? errorMessage;

  double commissionOf(double gross) {
    if (gross <= 0 || commissionPercent <= 0) return 0;
    return gross * (commissionPercent / 100.0);
  }

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;

  @override
  void onInit() {
    super.onInit();
    listenCommission();
  }

  void listenCommission() {
    _sub?.cancel();
    isLoading = true;
    errorMessage = null;
    update();

    _sub = _firestore
        .collection(FirestoreCollections.appCommission)
        .doc(FirestoreCollections.commissionDocId)
        .snapshots()
        .listen(
          (doc) {
            commissionPercent =
                AppFormatters.parseDouble(doc.data()?['value']);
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

  Future<bool> saveCommission(double value) async {
    final clamped = value.clamp(0, 100).toDouble();
    isSaving = true;
    update();
    try {
      await _firestore
          .collection(FirestoreCollections.appCommission)
          .doc(FirestoreCollections.commissionDocId)
          .set({'value': clamped}, SetOptions(merge: true));
      commissionPercent = clamped;
      isSaving = false;
      update();
      AppSnackbar.success('save_commission'.tr);
      return true;
    } catch (e) {
      isSaving = false;
      update();
      AppSnackbar.error(e.toString());
      return false;
    }
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
