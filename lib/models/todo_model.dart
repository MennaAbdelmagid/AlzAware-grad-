class Todo {
  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final bool isDone;
  final String createdByRole;

  Todo({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.isDone,
    required this.createdByRole,
  });

  factory Todo.fromJson(Map<String, dynamic> json) {
  return Todo(
    id: (json['todo_id'] ?? json['id'] ?? '').toString(), 
    title: json['title']?.toString() ?? '',
    description: json['description']?.toString() ?? '',
    dueDate: DateTime.parse(json['due_date'] ?? DateTime.now().toString()),
    isDone: json['is_done'] ?? false,
    createdByRole: json['created_by_role']?.toString() ?? '',
  );
}
}