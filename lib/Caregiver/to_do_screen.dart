import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import 'package:grad3/models/user_session.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';

class CaregiverTodoScreen extends StatefulWidget {
  const CaregiverTodoScreen({super.key});

  @override
  State<CaregiverTodoScreen> createState() => _CaregiverTodoScreenState();
}

class Task {
  String title;
  bool isDone;

  Task(this.title, {this.isDone = false});

  Map<String, dynamic> toJson() => {
        'title': title,
        'isDone': isDone,
      };

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      json['title'] ?? '',
      isDone: json['isDone'] ?? false,
    );
  }
}

class _CaregiverTodoScreenState extends State<CaregiverTodoScreen> {
  final _taskController = TextEditingController();
  final List<Task> _tasks = [];

  String get _tasksKey {
    // Store tasks per caregiver account (prevents mixing between users).
    final caregiverId = UserSession.userId;
    return caregiverId == null || caregiverId.isEmpty
        ? 'caregiver_todoTasks'
        : 'caregiver_todoTasks_$caregiverId';
  }

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  // تحميل المهام من SharedPreferences
  Future<void> _loadTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_tasksKey);

      if (data != null && data.isNotEmpty) {
        final List<dynamic> jsonList = jsonDecode(data);
        setState(() {
          _tasks
            ..clear()
            ..addAll(jsonList.map((item) => Task.fromJson(item)).toList());
        });
      } else {
        debugPrint("⚠️ No tasks found in storage");
      }
    } catch (e) {
      debugPrint("❌ Error loading tasks: $e");
    }
  }

  // حفظ المهام
  Future<void> _saveTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encodedData = jsonEncode(_tasks.map((t) => t.toJson()).toList());
      await prefs.setString(_tasksKey, encodedData);
      debugPrint("✅ Tasks saved: $encodedData");
    } catch (e) {
      debugPrint("❌ Error saving tasks: $e");
    }
  }

  // إضافة مهمة جديدة
  void _addTask() async {
    if (_taskController.text.trim().isEmpty) return;
    setState(() {
      _tasks.add(Task(_taskController.text.trim()));
    });
    await _saveTasks();
    _taskController.clear();
    if (mounted) Navigator.pop(context);
  }

  // حذف مهمة
  void _deleteTask(Task task) async {
    setState(() => _tasks.remove(task));
    await _saveTasks();
  }

  // تغيير حالة المهمة
  void _toggleTask(Task task) async {
    setState(() => task.isDone = !task.isDone);
    await _saveTasks();
  }

  // نافذة إضافة مهمة
  void _showAddTaskDialog() {
    _taskController.clear();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: kPrimary,
          title: Text('Add New Reminder', style: TextStyle(color: kTextPrimary)),
          content: TextField(
            controller: _taskController,
            autofocus: true,
            style: TextStyle(color: kTextPrimary),
            decoration: InputDecoration(
              hintText: 'Enter reminder...',
              hintStyle: TextStyle(color: kTextSecondary),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: kTextSecondary),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: kAccent),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel', style: TextStyle(color: kTextSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kAccent),
              onPressed: _addTask,
              child: const Text('Add', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimary,
      appBar: AppBar(
        backgroundColor: kTextPrimary,
        elevation: 0,
        title: const Text('My To-Do List', style: TextStyle(color: Colors.white)),
      ),
      body: _tasks.isEmpty
          ? Center(
              child: Text(
                'No tasks yet! Tap the + button to add one.',
                textAlign: TextAlign.center,
                style: TextStyle(color: kTextSecondary, fontSize: 18),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    color: kSecondary,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                      leading: Checkbox(
                        value: task.isDone,
                        onChanged: (_) => _toggleTask(task),
                        activeColor: kTextPrimary,
                        checkColor: kPrimary,
                      ),
                      title: Text(
                        task.title,
                        style: TextStyle(
                          color: task.isDone ? kTextSecondary : kTextPrimary,
                          fontSize: 18,
                          decoration: task.isDone ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(FeatherIcons.trash, color: Colors.redAccent),
                        onPressed: () => _deleteTask(task),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        backgroundColor: kAccent,
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
    );
  }
}
