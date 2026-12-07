import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../../core/constants/firestore_collections.dart';
import '../../../core/constants/saudi_cities.dart';
import '../../../shared/widgets/feedback/app_snackbar.dart';
import '../models/task_model.dart';

class TasksController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<TaskModel> tasks = [];
  bool isLoading = true;
  String? errorMessage;
  String searchQuery = '';
  String selectedStatus = 'all';
  String selectedCity = 'all';

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  @override
  void onInit() {
    super.onInit();
    listenTasks();
  }

  void listenTasks() {
    _sub?.cancel();
    isLoading = true;
    errorMessage = null;
    update();

    _sub = _firestore
        .collection(FirestoreCollections.tasks)
        .snapshots()
        .listen(
          (snap) {
            final list = snap.docs
                .map(TaskModel.fromFirestore)
                .toList()
              ..sort((a, b) {
                final da = a.createdAt;
                final db = b.createdAt;
                if (da == null && db == null) return 0;
                if (da == null) return 1;
                if (db == null) return -1;
                return db.compareTo(da);
              });
            tasks = list;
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

  List<TaskModel> get filteredTasks {
    final q = searchQuery.trim().toLowerCase();
    return tasks.where((task) {
      if (selectedStatus != 'all' &&
          task.status.toLowerCase() != selectedStatus) {
        return false;
      }
      if (selectedCity != 'all' &&
          !SaudiCities.citiesMatch(task.city, selectedCity)) {
        return false;
      }
      if (q.isEmpty) return true;
      return task.taskName.toLowerCase().contains(q) ||
          task.taskDescription.toLowerCase().contains(q) ||
          task.userEmail.toLowerCase().contains(q) ||
          task.vehicleSummary.toLowerCase().contains(q) ||
          task.dashcamTypeModel.toLowerCase().contains(q) ||
          SaudiCities.labelFor(task.city).toLowerCase().contains(q);
    }).toList();
  }

  int get pendingCount => tasks.where((t) => t.status == 'pending').length;

  void setSearchQuery(String query) {
    searchQuery = query;
    update();
  }

  void setStatusFilter(String status) {
    selectedStatus = status;
    update();
  }

  void setCityFilter(String city) {
    selectedCity = city;
    update();
  }

  Future<bool> updateTaskStatus(String taskId, String newStatus) async {
    try {
      await _firestore
          .collection(FirestoreCollections.tasks)
          .doc(taskId)
          .update({'status': newStatus});
      AppSnackbar.success('${'change_status'.tr}: ${'status_$newStatus'.tr}');
      return true;
    } catch (e) {
      AppSnackbar.error(e.toString());
      return false;
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await _firestore
          .collection(FirestoreCollections.tasks)
          .doc(taskId)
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
