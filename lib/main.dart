import 'package:flutter/material.dart';

enum Priority {
  low(label: 'Low'),
  medium(label: 'Medium'),
  high(label: 'High');

  const Priority({required this.label});

  final String label;
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task List',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const TaskListScreen(title: 'Task List'),
      debugShowCheckedModeBanner: false,
    );
  }
}

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key, required this.title});

  final String title;

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TextEditingController _textEditingController = TextEditingController();
  final List<Map<String, Object>> _taskList = [
    {'name': 'wash car', 'isCompleted': false, 'priority': Priority.low},
  ];
  Priority _priority = Priority.low;

  void _addTask(String task) {
    String trimmedTask = task.trim();
    if (trimmedTask.isNotEmpty) {
      setState(() {
        _taskList.add({
          'name': trimmedTask,
          'isCompleted': false,
          'priority': _priority,
        });
        _textEditingController.clear();
      });
    }
  }

  void _onCheckedChanged(int index, bool? value) {
    setState(() {
      _taskList[index]['isCompleted'] = value ?? false;
    });
  }

  void _deleteTask(int index) {
    setState(() {
      _taskList.removeAt(index);
    });
  }

  void _setPriority(Priority? newPriority) {
    setState(() {
      _priority = newPriority ?? Priority.low;
    });
  }

  void _updatePriority(int index, Priority? newPriority) {
    if (newPriority != null) {
      setState(() {
        _taskList[index]['priority'] = newPriority;
      });
    }
  }

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: EdgeInsets.symmetric(vertical: 20, horizontal: 40),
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
                  ElevatedButton(
                    onPressed: () => _addTask(_textEditingController.text),
                    child: Text('Add'),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: _taskList.length,
                itemBuilder: (BuildContext context, int index) {
                  return ListTile(
                    leading: Checkbox(
                      value: _taskList[index]['isCompleted'] as bool,
                      onChanged: (bool? value) =>
                          _onCheckedChanged(index, value),
                    ),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      spacing: 20,
                      children: [
                        Expanded(
                          child: Text(_taskList[index]['name'].toString()),
                        ),
                        DropdownButton<Priority>(
                          value: _taskList[index]['priority'] as Priority,
                          onChanged: (Priority? newPriority) =>
                              _updatePriority(index, newPriority),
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
                      onPressed: () => _deleteTask(index),
                      icon: Icon(Icons.delete),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
