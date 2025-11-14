import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:todolisthive/models/task.dart';

class TodoListPage extends StatefulWidget {
  const TodoListPage({super.key});
  @override
  State<TodoListPage> createState() {
    return _TodoListPageState();
  }
}

class _TodoListPageState extends State<TodoListPage> {
  late Box<Task> taskBox;
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    taskBox = Hive.box<Task>('tasks');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addTask() {
    if (_controller.text.trim().isEmpty) return;

    final task = Task(
      title: _controller.text.trim(),
      createdAt: DateTime.now(),
    );

    taskBox.add(task);
    _controller.clear();
    FocusScope.of(context).unfocus();
  }

  void _toggleTask(int index) {
    final task = taskBox.getAt(index);
    if (task != null) {
      task.isCompleted = !task.isCompleted;
      task.save();
    }
  }

  void _deleteTask(int index) {
    taskBox.deleteAt(index);
  }

  void _editTask(int index) {
    final task = taskBox.getAt(index);
    if (task == null) return;

    _controller.text = task.title;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('แก้ไขงาน'),
        content: TextField(
          controller: _controller,
          decoration: const InputDecoration(hintText: 'ชื่องาน'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () {
              _controller.clear();
              Navigator.pop(context);
            },
            child: const Text('ยกเลิก'),
          ),
          TextButton(
            onPressed: () {
              if (_controller.text.trim().isNotEmpty) {
                task.title = _controller.text.trim();
                task.save();
                _controller.clear();
                Navigator.pop(context);
              }
            },
            child: const Text('บันทึก'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('To-Do List'),
        elevation: 0,
        actions: [
          ValueListenableBuilder(
            valueListenable: taskBox.listenable(),
            builder: (context, Box<Task> box, _) {
              final completed = box.values.where((t) => t.isCompleted).length;
              final total = box.length;
              return Center(
                child: Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Text(
                    '$completed/$total',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'เพิ่มงานใหม่...',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onSubmitted: (_) => _addTask(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addTask,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                  ),
                  child: const Icon(Icons.add),
                ),
              ],
            ),
          ),

          Expanded(
            child: ValueListenableBuilder(
              valueListenable: taskBox.listenable(),
              builder: (context, Box<Task> box, _) {
                if (box.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.task_alt, size: 80, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'ยังไม่มีงาน',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: box.length,
                  padding: const EdgeInsets.all(8),
                  itemBuilder: (context, index) {
                    final task = box.getAt(index);
                    if (task == null) return SizedBox();
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: ListTile(
                        leading: Checkbox(
                          value: task.isCompleted,
                          onChanged: (_) => _toggleTask(index),
                        ),
                        title: Text(
                          task.title,
                          style: TextStyle(
                            decoration: task.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                            color: task.isCompleted
                                ? Colors.grey
                                : Colors.black,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () => _editTask(index),
                              icon: const Icon(Icons.edit, size: 20),
                              color: Colors.blue,
                            ),
                            IconButton(
                              onPressed: () => _deleteTask(index),
                              icon: const Icon(Icons.delete, size: 20),
                              color: Colors.red,
                            ),
                          ],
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
      floatingActionButton: ValueListenableBuilder(
        valueListenable: taskBox.listenable(),
        builder: (context, Box<Task> box, _) {
          if (box.isEmpty) return const SizedBox();

          return FloatingActionButton.extended(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('ล้างข้อมูล'),
                  content: const Text('คุณต้องการลบงานทั้งหมดใช่หรือไม่?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('ยกเลิก'),
                    ),
                    TextButton(
                      onPressed: () {
                        taskBox.clear();
                        Navigator.pop(context);
                      },
                      child: const Text(
                        'ลบทั้งหมด',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(Icons.delete_sweep),
            label: const Text('ล้างทั้งหมด'),
            backgroundColor: Colors.red,
          );
        },
      ),
    );
  }
}
