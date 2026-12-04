import 'package:flutter/material.dart';
import 'package:grad3/constants.dart';
import 'package:grad3/models/todo_model.dart';
import 'package:grad3/services/todo_service.dart';

class TodoListScreen extends StatefulWidget {
  final String role; // "patient" or "caregiver"
  final String patientId;

  const TodoListScreen({
    required this.role,
    required this.patientId,
  });

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  List<Todo> todos = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadTodos();
  }

  void _showAddDialog() {
  final titleController = TextEditingController();
  final descController = TextEditingController();
  DateTime selectedDate = DateTime.now(); // Default to now

  showDialog(
    context: context,
    builder: (context) => StatefulBuilder( // Use StatefulBuilder to update the date text inside the dialog
      builder: (context, setDialogState) {
        return AlertDialog(
          title: const Text("New Task"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(hintText: "Title")),
              TextField(controller: descController, decoration: const InputDecoration(hintText: "Description")),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 18),
                  const SizedBox(width: 8),
                  Text("Due: ${selectedDate.toLocal()}".split(' ')[0]),
                  const Spacer(),
                  TextButton(
                    onPressed: () async {
                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null && picked != selectedDate) {
                        setDialogState(() {
                          selectedDate = picked;
                        });
                      }
                    },
                    child: const Text("Select Date"),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.isNotEmpty) {
                  await TodoService.addTodo(
                    title: titleController.text,
                    description: descController.text,
                    dueDate: selectedDate, // Use the selected date!
                    patientId: widget.patientId,
                    role: widget.role,
                  );
                  Navigator.pop(context);
                  loadTodos();
                }
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    ),
  );
}

  Future<void> loadTodos() async {
    setState(() => isLoading = true);

    todos = await TodoService.getTodos(widget.patientId);

    

    setState(() => isLoading = false);
  }

  Future<void> toggleDone(Todo todo) async {
    try{
    await TodoService.updateTodo(
      todoId: todo.id,
      title: todo.title,
      description: todo.description,
      dueDate: todo.dueDate,
      isDone: !todo.isDone, 
      patientId: widget.patientId, 
      role: widget.role,
    );

    loadTodos();
  }
  catch (e) {
    print("Error toggling todo: $e");
  }}

  @override
  Widget build(BuildContext context) {
    final isCaregiver = widget.role == "caregiver";

    return Scaffold(
      appBar: AppBar(title: const Text("To Do List")),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : todos.isEmpty
              ? const Center(child: Text("No tasks yet"))
              : RefreshIndicator(
                  onRefresh: loadTodos,
                  child: ListView.builder(
                    itemCount: todos.length,
                    itemBuilder: (context, index) {
                      final todo = todos[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        child: ListTile(
                          title: Text(
                            todo.title,
                            style: TextStyle(
                              decoration: todo.isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),

                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(todo.description),

                              Text(
                                "Due: ${todo.dueDate.toLocal()}",
                                style: TextStyle(
                                    fontSize: 12,
                                    color: kTextPrimary.withOpacity(0.55)),
                              ),

                              Text(
                                "By: ${todo.createdByRole}",
                                style: TextStyle(
                                  fontSize: 11,
                                  color: todo.createdByRole == "caregiver"
                                      ? kTextPrimary
                                      : kTextSecondary,
                                ),
                              ),
                            ],
                          ),

                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // ✅ BOTH can toggle
                              Checkbox(
                                value: todo.isDone,
                                onChanged: (_) => toggleDone(todo),
                              ),

                              // ❌ only caregiver deletes
                              if (isCaregiver)
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () async {
                                    try{
                                    await TodoService.deleteTodo(todo.id, widget.patientId, widget.role);
                                    loadTodos();
                                  }catch (e) {
                                    print("Error deleting todo: $e");
                                  }
                                  },
                                ),
                            ],
                          ),

                          // 👉 caregiver edits, patient just views
                          onTap: isCaregiver
                              ? () {
                                  Navigator.pushNamed(
                                    context,
                                    "/editTodo",
                                    arguments: todo,
                                  ).then((_) => loadTodos());
                                }
                              : null,
                        ),
                      );
                    },
                  ),
                ),

      // ➕ ONLY caregiver can add
      floatingActionButton: isCaregiver
          ? FloatingActionButton(
              onPressed: _showAddDialog,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}