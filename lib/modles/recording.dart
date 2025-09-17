// lib/models/recording.dart
class Recording {
  String id;
  String filePath;
  String name;
  DateTime createdAt;

  Recording({
    required this.id,
    required this.filePath,
    required this.name,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'filePath': filePath,
      'name': name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Recording.fromMap(Map<String, dynamic> map) {
    return Recording(
      id: map['id'],
      filePath: map['filePath'],
      name: map['name'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
