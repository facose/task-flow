class Project {
  final String id;
  final String name;
  final String description;

  Project({
    required this.id,
    required this.name,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
    };
  }

  factory Project.fromMap(String id, Map<String, dynamic> map) {
    return Project(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
    );
  }
}
