// class Task {
//   int id;               // Unique ID for task
//   String title;         // Task title
//   String note;          // Optional note
//   String category;      // Study, Work, Personal
//   String priority;      // High, Medium, Low
//   DateTime deadline;    // Task deadline
//   bool isCompleted;     // Completed or not
//
//   Task({
//     required this.id,
//     required this.title,
//     required this.note,
//     required this.category,
//     required this.priority,
//     required this.deadline,
//     this.isCompleted = false,
//   });
// }

class Task {
  final String id;
  final String title;
  final String note;
  final String category;
  final String priority;
  final DateTime deadline;
  bool isCompleted; // Changed to non-final
  final DateTime createdAt;

  Task({
    required this.id,
    required this.title,
    this.note = '',
    this.category = 'General',
    this.priority = 'Medium',
    required this.deadline,
    required this.isCompleted,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'note': note,
      'category': category,
      'priority': priority,
      'deadline': deadline.toIso8601String(),
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Task.fromMap(String id, Map<String, dynamic> map) {
    return Task(
      id: id,
      title: map['title'] ?? '',
      note: map['note'] ?? '',
      category: map['category'] ?? 'General',
      priority: map['priority'] ?? 'Medium',
      deadline: map['deadline'] != null
          ? DateTime.parse(map['deadline'])
          : DateTime.now(),
      isCompleted: map['isCompleted'] ?? false,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }
}

