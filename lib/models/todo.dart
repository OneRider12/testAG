class Todo {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  bool isCompleted;
  final int color;

  Todo({
    required this.id,
    required this.title,
    this.description = '',
    required this.date,
    this.isCompleted = false,
    this.color = 0xFF2196F3, // Default Blue
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date.toIso8601String(),
      'isCompleted': isCompleted ? 1 : 0,
      'color': color,
    };
  }

  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'],
      title: map['title'],
      description: map['description'] ?? '',
      date: DateTime.parse(map['date']),
      isCompleted: map['isCompleted'] == 1,
      color: map['color'] ?? 0xFF2196F3,
    );
  }

  factory Todo.fromFirestore(Map<String, dynamic> data, String id) {
    return Todo(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      date: (data['date'] != null)
          ? DateTime.parse(data['date'])
          : DateTime.now(),
      isCompleted: data['isCompleted'] ?? false,
      color: data['color'] ?? 0xFF2196F3,
    );
  }
}
