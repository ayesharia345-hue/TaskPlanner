import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  _AddTaskScreenState createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();

  String _category = 'Study';
  String _priority = 'Medium';
  DateTime? _deadline;

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline ?? DateTime.now()),
    );
    if (time == null) return;

    setState(() {
      _deadline =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  bool get _canSave => _titleCtrl.text.trim().isNotEmpty && _deadline != null;

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate() || _deadline == null) return;

    final newTask = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleCtrl.text.trim(),
      note: _noteCtrl.text.trim(),
      category: _category,
      priority: _priority,
      deadline: _deadline!,
      isCompleted: false,
      createdAt: DateTime.now(),
    );

    Navigator.pop(context, newTask);
  }

  @override
  Widget build(BuildContext context) {
    final deadlineText = _deadline == null
        ? 'No deadline selected'
        : DateFormat.yMMMd().add_jm().format(_deadline!);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Task'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              /// ---------- Title ----------
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'Enter task title',
                  border: OutlineInputBorder(),
                ),
                style: const TextStyle(fontSize: 16),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),

              /// ---------- Note ----------
              TextFormField(
                controller: _noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'Additional details',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),

              /// ---------- Category ----------
              DropdownButtonFormField<String>(
                value: _category,
                items: ['Study', 'Work', 'Personal', 'Health']
                    .map(
                      (c) => DropdownMenuItem(
                    value: c,
                    child: Text(c),
                  ),
                )
                    .toList(),
                onChanged: (v) => setState(() => _category = v!),
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              /// ---------- Priority ----------
              DropdownButtonFormField<String>(
                value: _priority,
                items: ['High', 'Medium', 'Low']
                    .map(
                      (p) => DropdownMenuItem(
                    value: p,
                    child: Text(p),
                  ),
                )
                    .toList(),
                onChanged: (v) => setState(() => _priority = v!),
                decoration: const InputDecoration(
                  labelText: 'Priority',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              /// ---------- Deadline ----------
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  title: const Text(
                    'Deadline',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    deadlineText,
                    style: TextStyle(
                      color: _deadline == null
                          ? Colors.grey
                          : Colors.black87,
                    ),
                  ),
                  trailing: TextButton(
                    onPressed: _pickDateTime,
                    child: const Text('Pick'),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              /// ---------- Save Button ----------
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _canSave ? _saveTask : null,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Save Task',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


