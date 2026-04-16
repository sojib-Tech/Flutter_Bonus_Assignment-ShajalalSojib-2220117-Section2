class TaskModel {
  final String id;
  final String title;
  final String description;
  final DateTime? createdAt;

  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }

  factory TaskModel.fromMap(String id, Map<String, dynamic> map) {
    final dynamic rawCreatedAt = map['createdAt'];
    DateTime? parsedDate;

    if (rawCreatedAt is String && rawCreatedAt.isNotEmpty) {
      parsedDate = DateTime.tryParse(rawCreatedAt);
    }

    return TaskModel(
      id: id,
      title: (map['title'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      createdAt: parsedDate,
    );
  }
}

