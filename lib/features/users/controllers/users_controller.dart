import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../../core/constants/firestore_collections.dart';
import '../../../core/constants/saudi_cities.dart';
import '../../../shared/widgets/feedback/app_snackbar.dart';
import '../models/user_location_model.dart';
import '../models/user_model.dart';

class UsersController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<UserModel> users = [];
  bool isLoading = true;
  String? errorMessage;
  String searchQuery = '';
  String selectedCity = 'all';

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  @override
  void onInit() {
    super.onInit();
    listenUsers();
  }

  void listenUsers() {
    _sub?.cancel();
    isLoading = true;
    errorMessage = null;
    update();

    _sub = _firestore
        .collection(FirestoreCollections.users)
        .snapshots()
        .listen(
          (snap) {
            final list = snap.docs
                .map(UserModel.fromFirestore)
                .toList()
              ..sort((a, b) {
                final da = a.createdAt;
                final db = b.createdAt;
                if (da == null && db == null) return 0;
                if (da == null) return 1;
                if (db == null) return -1;
                return db.compareTo(da);
              });
            users = list;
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

  List<UserModel> get filteredUsers {
    final q = searchQuery.trim().toLowerCase();
    return users.where((u) {
      if (selectedCity != 'all' &&
          !SaudiCities.citiesMatch(u.city, selectedCity)) {
        return false;
      }
      if (q.isEmpty) return true;
      return u.name.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q) ||
          u.phone.toLowerCase().contains(q) ||
          SaudiCities.labelFor(u.city).toLowerCase().contains(q);
    }).toList();
  }

  void setSearchQuery(String query) {
    searchQuery = query;
    update();
  }

  void setCityFilter(String city) {
    selectedCity = city;
    update();
  }

  Future<bool> updateUser(UserModel user) async {
    try {
      await _firestore
          .collection(FirestoreCollections.users)
          .doc(user.id)
          .update(user.toUpdateMap());
      AppSnackbar.success('edit_user'.tr);
      return true;
    } catch (e) {
      AppSnackbar.error(e.toString());
      return false;
    }
  }

  Future<void> deleteUser(String id) async {
    try {
      await _firestore
          .collection(FirestoreCollections.users)
          .doc(id)
          .delete();
      AppSnackbar.success('delete'.tr);
    } catch (e) {
      AppSnackbar.error(e.toString());
    }
  }

  Future<List<UserLocationModel>> fetchLocations(String userEmail) async {
    try {
      final snap = await _firestore
          .collection(FirestoreCollections.userLocations)
          .where('user_email', isEqualTo: userEmail)
          .get();
      return snap.docs.map(UserLocationModel.fromFirestore).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
