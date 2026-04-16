import 'dart:async';
import 'dart:convert';

import 'package:flutter_ui_class/models/task_model.dart';
import 'package:http/http.dart' as http;

class TaskRepository {
  static const String _baseUrl =
      'https://fbassignmentfinal-default-rtdb.asia-southeast1.firebasedatabase.app';

  Future<List<TaskModel>> fetchTasks() async {
    final Uri uri = Uri.parse('$_baseUrl/tasks.json');
    final http.Response response = await http.get(uri);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _buildHttpException('Failed to load tasks', response);
    }

    if (response.body == 'null') {
      return <TaskModel>[];
    }

    final Map<String, dynamic> data =
        jsonDecode(response.body) as Map<String, dynamic>;

    final List<TaskModel> tasks = data.entries
        .map(
          (MapEntry<String, dynamic> entry) => TaskModel.fromMap(
            entry.key,
            Map<String, dynamic>.from(entry.value as Map),
          ),
        )
        .toList();

    tasks.sort((TaskModel a, TaskModel b) {
      final DateTime aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final DateTime bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });

    return tasks;
  }

  Stream<List<TaskModel>> watchTasks({Duration interval = const Duration(seconds: 2)}) {
    return Stream<void>.periodic(interval, (_) {})
        .asyncMap((_) => fetchTasks())
        .startWith(fetchTasks())
        .distinct(_sameTaskList);
  }

  Future<void> addTask(TaskModel task) async {
    final Uri uri = Uri.parse('$_baseUrl/tasks.json');
    final http.Response response = await http.post(
      uri,
      headers: <String, String>{'Content-Type': 'application/json'},
      body: jsonEncode(task.toMap()),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _buildHttpException('Failed to add task', response);
    }
  }

  Future<void> updateTask(TaskModel task) async {
    final Uri uri = Uri.parse('$_baseUrl/tasks/${task.id}.json');
    final http.Response response = await http.patch(
      uri,
      headers: <String, String>{'Content-Type': 'application/json'},
      body: jsonEncode(task.toMap()),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _buildHttpException('Failed to update task', response);
    }
  }

  Future<void> deleteTask(String id) async {
    final Uri uri = Uri.parse('$_baseUrl/tasks/$id.json');
    final http.Response response = await http.delete(uri);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _buildHttpException('Failed to delete task', response);
    }
  }

  Exception _buildHttpException(String message, http.Response response) {
    String details = response.body.trim();

    if (details.isNotEmpty) {
      try {
        final dynamic decoded = jsonDecode(details);
        if (decoded is Map<String, dynamic> && decoded['error'] != null) {
          details = decoded['error'].toString();
        }
      } catch (_) {}
    }

    if (details.isEmpty) {
      return Exception('$message (HTTP ${response.statusCode})');
    }

    return Exception('$message (HTTP ${response.statusCode}): $details');
  }

  bool _sameTaskList(List<TaskModel> previous, List<TaskModel> current) {
    if (identical(previous, current)) {
      return true;
    }

    if (previous.length != current.length) {
      return false;
    }

    for (int i = 0; i < previous.length; i++) {
      final TaskModel first = previous[i];
      final TaskModel second = current[i];
      if (first.id != second.id ||
          first.title != second.title ||
          first.description != second.description ||
          first.createdAt != second.createdAt) {
        return false;
      }
    }

    return true;
  }
}

extension<T> on Stream<T> {
  Stream<T> startWith(Future<T> firstValue) async* {
    yield await firstValue;
    yield* this;
  }
}

