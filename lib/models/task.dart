class TaskModel {
  final String id;
  final String projectId;
  final String title;
  final String priority; // Alta, Media, Baja
  final bool completed;

  TaskModel({
    required this.id,
    required this.projectId,
    required this.title,
    required this.priority,
    required this.completed,
  });

  Map<String, dynamic> toMap() {
    return {
      'projectId': projectId,
      'title': title,
      'priority': priority,
      'completed': completed,
    };
  }

  factory TaskModel.fromMap(String id, Map<String, dynamic> map) {
    return TaskModel(
      id: id,
      projectId: map['projectId'] ?? '',
      title: map['title'] ?? '',
      priority: map['priority'] ?? 'Media',
      completed: map['completed'] ?? false,
    );
  }
}
