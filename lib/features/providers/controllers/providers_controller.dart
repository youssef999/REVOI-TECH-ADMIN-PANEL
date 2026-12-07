import 'dart:async';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../../core/constants/firestore_collections.dart';
import '../../../core/constants/saudi_cities.dart';
import '../../../core/services/storage_service.dart';
import '../../../shared/widgets/feedback/app_snackbar.dart';
import '../models/portfolio_model.dart';
import '../models/provider_model.dart';

class ProvidersController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<ProviderModel> providers = [];
  bool isLoading = true;
  String? errorMessage;
  String searchQuery = '';
  String selectedCity = 'all';

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  @override
  void onInit() {
    super.onInit();
    listenProviders();
  }

  void listenProviders() {
    _sub?.cancel();
    isLoading = true;
    errorMessage = null;
    update();

    _sub = _firestore
        .collection(FirestoreCollections.providers)
        .snapshots()
        .listen(
          (snap) {
            final list = snap.docs
                .map(ProviderModel.fromFirestore)
                .toList()
              ..sort((a, b) => b.rate.compareTo(a.rate));
            providers = list;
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

  List<ProviderModel> get filteredProviders {
    final q = searchQuery.trim().toLowerCase();
    return providers.where((p) {
      if (selectedCity != 'all' &&
          !SaudiCities.citiesMatch(p.city, selectedCity)) {
        return false;
      }
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) ||
          p.email.toLowerCase().contains(q) ||
          p.phone.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q) ||
          SaudiCities.labelFor(p.city).toLowerCase().contains(q);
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

  Future<bool> addProvider(ProviderModel provider) async {
    try {
      await _firestore
          .collection(FirestoreCollections.providers)
          .add(provider.toFirestore(isNew: true));
      AppSnackbar.success('add_provider'.tr);
      return true;
    } catch (e) {
      AppSnackbar.error(e.toString());
      return false;
    }
  }

  Future<bool> updateProvider(ProviderModel provider) async {
    try {
      await _firestore
          .collection(FirestoreCollections.providers)
          .doc(provider.id)
          .update(provider.toFirestore(isNew: false));
      AppSnackbar.success('edit_provider'.tr);
      return true;
    } catch (e) {
      AppSnackbar.error(e.toString());
      return false;
    }
  }

  Future<void> deleteProvider(String id) async {
    try {
      await _firestore
          .collection(FirestoreCollections.providers)
          .doc(id)
          .delete();
      AppSnackbar.success('delete'.tr);
    } catch (e) {
      AppSnackbar.error(e.toString());
    }
  }

  Future<String?> uploadProviderImage(
    Uint8List bytes,
    String fileName, {
    String? oldUrl,
  }) async {
    try {
      return await StorageService.replaceBytes(
        folder: 'providers',
        bytes: bytes,
        fileName: fileName,
        oldUrl: oldUrl,
      );
    } catch (e) {
      AppSnackbar.error(e.toString());
      return null;
    }
  }

  Future<List<PortfolioModel>> fetchPortfolio(String providerEmail) async {
    try {
      final snap = await _firestore
          .collection(FirestoreCollections.portfolio)
          .where('provider_email', isEqualTo: providerEmail)
          .get();
      return snap.docs.map(PortfolioModel.fromFirestore).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<bool> deletePortfolioItem(String portfolioId) async {
    try {
      await _firestore
          .collection(FirestoreCollections.portfolio)
          .doc(portfolioId)
          .delete();
      AppSnackbar.success('delete'.tr);
      return true;
    } catch (e) {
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
