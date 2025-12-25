import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/firestore_service.dart';
import 'add_task_screen.dart';
import 'completed_screen.dart';
import '../utils/notification_service.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  String? _categoryFilter;
  bool _focusToday = false;
  bool _sortByDeadline = false;

  int completedCount(List<Task> tasks) =>
      tasks.where((t) => t.isCompleted).length;

  int pendingCount(List<Task> tasks) =>
      tasks.where((t) => !t.isCompleted).length;

  Future<void> _openAddTask() async {
    final result = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (_) => const AddTaskScreen()),
    );

    if (result != null) {
      await _firestoreService.addTask(result);

      if (result.deadline.isAfter(DateTime.now())) {
        NotificationService.scheduleNotification(
          id: result.hashCode,
          title: 'Task Reminder',
          body: '${result.title} is due soon!',
          scheduledDate:
          result.deadline.subtract(const Duration(minutes: 5)),
        );
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Task added')));
    }
  }

  List<Task> _applyFilters(List<Task> tasks) {
    List<Task> filtered = tasks;

    if (_categoryFilter != null) {
      filtered =
          filtered.where((t) => t.category == _categoryFilter).toList();
    }

    if (_focusToday) {
      final today = DateTime.now();
      filtered = filtered
          .where((t) =>
      t.deadline.year == today.year &&
          t.deadline.month == today.month &&
          t.deadline.day == today.day)
          .toList();
    }

    if (_sortByDeadline) {
      filtered.sort((a, b) => a.deadline.compareTo(b.deadline));
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 2,
        title: const Text('Task Planner'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                if (value == 'Study' ||
                    value == 'Work' ||
                    value == 'Personal' ||
                    value == 'Health') {
                  _categoryFilter = value;
                } else if (value == 'Focus') {
                  _focusToday = !_focusToday;
                } else if (value == 'SmartSort') {
                  _sortByDeadline = !_sortByDeadline;
                } else if (value == 'AllTasks') {
                  _categoryFilter = null;
                  _focusToday = false;
                  _sortByDeadline = false;
                } else if (value == 'CompletedPage') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CompletedScreen()),
                  );
                }
              });
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'Study', child: Text('Study')),
              PopupMenuItem(value: 'Work', child: Text('Work')),
              PopupMenuItem(value: 'Personal', child: Text('Personal')),
              PopupMenuItem(value: 'Health', child: Text('Health')),
              PopupMenuDivider(),
              PopupMenuItem(value: 'Focus', child: Text('Focus Mode')),
              PopupMenuItem(value: 'SmartSort', child: Text('Smart Sort')),
              PopupMenuItem(value: 'AllTasks', child: Text('All Tasks')),
              PopupMenuDivider(),
              PopupMenuItem(
                  value: 'CompletedPage', child: Text('Completed Tasks')),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            StreamBuilder<List<Task>>(
              stream: _firestoreService.getTasks(),
              builder: (context, snapshot) {
                final tasks = snapshot.data ?? [];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _summaryItem(
                          'Pending', pendingCount(tasks).toString()),
                      _summaryItem(
                          'Completed', completedCount(tasks).toString()),
                      _summaryItem('Total', tasks.length.toString()),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Expanded(
              child: StreamBuilder<List<Task>>(
                stream: _firestoreService.getTasks(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  final tasks = snapshot.data ?? [];
                  final displayedTasks = _applyFilters(tasks);

                  if (displayedTasks.isEmpty) {
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.task_alt,
                            size: 64, color: Colors.grey),
                        SizedBox(height: 12),
                        Text(
                          'No Tasks Found',
                          style: TextStyle(
                              color: Colors.grey, fontSize: 16),
                        ),
                      ],
                    );
                  }

                  return ListView.builder(
                    itemCount: displayedTasks.length,
                    itemBuilder: (context, index) {
                      final task = displayedTasks[index];
                      final deadlineText =
                      DateFormat.yMMMd().add_jm().format(task.deadline);

                      return Dismissible(
                        key: Key(task.id),
                        direction: DismissDirection.startToEnd,

                        // 🔴 RED SWIPE BACKGROUND
                        background: Container(
                          alignment: Alignment.centerLeft,
                          padding:
                          const EdgeInsets.only(left: 20),
                          color: Colors.red,
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),

                        confirmDismiss: (_) async {
                          return await showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Delete Task?'),
                              content: const Text(
                                  'This action cannot be undone.'),
                              actions: [
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Cancel')),
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('Delete')),
                              ],
                            ),
                          ) ??
                              false;
                        },

                        onDismissed: (_) async {
                          await _firestoreService
                              .deleteTask(task.id);
                          ScaffoldMessenger.of(context)
                              .showSnackBar(const SnackBar(
                              content: Text('Task deleted')));
                        },

                        child: Card(
                          margin:
                          const EdgeInsets.symmetric(vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            contentPadding:
                            const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            leading: Checkbox(
                              value: task.isCompleted,
                              onChanged: (value) async {
                                await _firestoreService
                                    .updateTaskStatus(
                                    task.id, value ?? false);
                              },
                            ),
                            title: Text(
                              task.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                decoration: task.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                    "${task.note} • ${task.category}",
                                    style: const TextStyle(
                                        fontSize: 13)),
                                const SizedBox(height: 2),
                                Text(
                                  deadlineText,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey),
                                ),
                              ],
                            ),
                            isThreeLine: true,
                            trailing: Container(
                              padding:
                              const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: task.priority == 'High'
                                    ? Colors.red
                                    : task.priority == 'Medium'
                                    ? Colors.orange
                                    : Colors.green,
                                borderRadius:
                                BorderRadius.circular(8),
                              ),
                              child: Text(
                                task.priority,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddTask,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _summaryItem(String title, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(title,
            style: const TextStyle(color: Colors.white70)),
      ],
    );
  }
}
