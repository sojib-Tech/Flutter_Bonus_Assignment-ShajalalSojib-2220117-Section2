import 'package:flutter/material.dart';
import 'package:flutter_ui_class/models/task_model.dart';
import 'package:flutter_ui_class/repositories/task_repository.dart';
import 'dart:async';

class TaskManagementProvider with ChangeNotifier {
  TaskManagementProvider({TaskRepository? repository})
      : _repository = repository ?? TaskRepository() {
    _listenToTasks();
  }

  final TaskRepository _repository;
  StreamSubscription<List<TaskModel>>? _taskSubscription;

  List<TaskModel> tasks = <TaskModel>[];
  bool isLoading = true;
  bool isSaving = false;
  String? errorMessage;

  void _listenToTasks() {
    _taskSubscription?.cancel();
    _taskSubscription = _repository.watchTasks().listen(
      (List<TaskModel> taskList) {
        tasks = taskList;
        isLoading = false;
        errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        isLoading = false;
        errorMessage = error.toString();
        notifyListeners();
      },
    );
  }

  Future<void> addTask({
    required String title,
    required String description,
  }) async {
    isSaving = true;
    errorMessage = null;
    notifyListeners();

    try {
      final TaskModel task = TaskModel(
        id: '',
        title: title.trim(),
        description: description.trim(),
        createdAt: DateTime.now(),
      );

      await _repository.addTask(task);
    } catch (error) {
      errorMessage = error.toString();
      rethrow;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<void> updateTask({
    required String id,
    required String title,
    required String description,
    DateTime? createdAt,
  }) async {
    isSaving = true;
    errorMessage = null;
    notifyListeners();

    try {
      final TaskModel task = TaskModel(
        id: id,
        title: title.trim(),
        description: description.trim(),
        createdAt: createdAt,
      );

      await _repository.updateTask(task);
    } catch (error) {
      errorMessage = error.toString();
      rethrow;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<void> deleteTask(String id) async {
    errorMessage = null;
    notifyListeners();

    try {
      await _repository.deleteTask(id);
    } catch (error) {
      errorMessage = error.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> refreshTasks() async {
    try {
      final List<TaskModel> taskList = await _repository.fetchTasks();
      tasks = taskList;
      isLoading = false;
      errorMessage = null;
      notifyListeners();
    } catch (error) {
      isLoading = false;
      errorMessage = error.toString();
      notifyListeners();
      rethrow;
    }
  }

  @override
  void dispose() {
    _taskSubscription?.cancel();
    super.dispose();
  }
}