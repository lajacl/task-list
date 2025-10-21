import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:task_list/task.dart';

enum Priority {
  low(label: 'Low'),
  medium(label: 'Medium'),
  high(label: 'High');

  const Priority({required this.label});

  final String label;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(TaskAdapter());
  await Hive.openBox<Task>('taskBox');
  runApp(TaskListScreen());
}

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  var box = Hive.box<Task>('taskBox');
  final TextEditingController _textEditingController = TextEditingController();
  Priority _priority = Priority.low;
  bool isLightTheme = true;

  void _toggleTheme() {
    setState(() {
      isLightTheme = !isLightTheme;
    });
  }

  void _setPriority(Priority? newPriority) {
    setState(() {
      _priority = newPriority ?? Priority.low;
    });
  }

  void _addTask() async {
    String trimmedTask = _textEditingController.text.trim();
    if (trimmedTask.isNotEmpty) {
      var newTask = Task(name: trimmedTask, priority: _priority.index);
      await box.add(newTask);
      _textEditingController.clear();
    }
  }

  void _onCheckedChanged(Task task, bool? isChecked) async {
    task.isCompleted = isChecked ?? false;
    await task.save();
  }

  void _updatePriority(Task task, Priority newPriority) async {
    task.priority = newPriority.index;
    await task.save();
  }

  void _deleteTask(int id) async {
    await box.delete(id);
  }

  @override
  void dispose() {
    _textEditingController.dispose();
    Hive.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task List',
      theme: isLightTheme ? ThemeData.light() : ThemeData.dark(),
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: Text('Task List'),
          actions: [
            IconButton(
              onPressed: _toggleTheme,
              icon: Icon(isLightTheme ? Icons.mode_night : Icons.sunny),
            ),
            SizedBox(width: 20),
          ],
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  spacing: 20,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _textEditingController,
                        decoration: InputDecoration(
                          labelText: 'Enter a new task',
                        ),
                      ),
                    ),
                    DropdownButton(
                      value: _priority,
                      onChanged: (Priority? newPriority) =>
                          _setPriority(newPriority),
                      items: Priority.values.map((Priority priority) {
                        return DropdownMenuItem(
                          value: priority,
                          child: Text(priority.label),
                        );
                      }).toList(),
                    ),
                    ElevatedButton(onPressed: _addTask, child: Text('Add')),
                  ],
                ),
              ),
              SizedBox(height: 20),
              Expanded(
                child: ValueListenableBuilder(
                  valueListenable: Hive.box<Task>('taskBox').listenable(),
                  builder: (context, box, _) {
                    List<Task> tasks = box.values.toList();
                    tasks.sort((a, b) => b.priority.compareTo(a.priority));
                    return ListView.builder(
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        Task? task = tasks[index];
                        return ListTile(
                          leading: Checkbox(
                            value: task.isCompleted,
                            onChanged: (bool? value) =>
                                _onCheckedChanged(task, value),
                          ),
                          title: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            spacing: 20,
                            children: [
                              Expanded(child: Text(task.name)),
                              DropdownButton<Priority>(
                                value: Priority.values[task.priority],
                                onChanged: (Priority? newPriority) =>
                                    _updatePriority(task, newPriority!),
                                items: Priority.values.map((Priority priority) {
                                  return DropdownMenuItem(
                                    value: priority,
                                    child: Text(priority.label),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            onPressed: () => _deleteTask(task.key),
                            icon: Icon(Icons.delete),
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
      ),
    );
  }
}
