import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../models/todo.dart';
import '../services/firebase_service.dart';

class CalendarTodoScreen extends StatefulWidget {
  const CalendarTodoScreen({super.key});

  @override
  State<CalendarTodoScreen> createState() => _CalendarTodoScreenState();
}

class _CalendarTodoScreenState extends State<CalendarTodoScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  TimeOfDay _selectedTime = TimeOfDay.now();
  int _selectedColor = 0xFF2196F3; // Default Blue

  // Map to store todos for each day
  Map<DateTime, List<Todo>> _todos = {};

  final FirebaseService _firebaseService = FirebaseService();
  final TextEditingController _todoController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  final List<int> _colors = [
    0xFF2196F3, // Blue
    0xFFF44336, // Red
    0xFF4CAF50, // Green
    0xFFFFC107, // Amber
    0xFF9C27B0, // Purple
    0xFFE91E63, // Pink
  ];

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  void _processTodos(List<Todo> todos) {
    _todos = {};
    for (var todo in todos) {
      final normalizedDay =
          DateTime(todo.date.year, todo.date.month, todo.date.day);
      if (_todos[normalizedDay] == null) {
        _todos[normalizedDay] = [];
      }
      _todos[normalizedDay]!.add(todo);
    }
    // Sort todos by time for each day
    _todos.forEach((key, value) {
      value.sort((a, b) => a.date.compareTo(b.date));
    });
  }

  @override
  void dispose() {
    _todoController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  List<Todo> _getTodosForDay(DateTime day) {
    // Normalize date to remove time part for comparison
    final normalizedDay = DateTime(day.year, day.month, day.day);
    return _todos[normalizedDay] ?? [];
  }

  void _addTodo() async {
    if (_todoController.text.isEmpty) return;
    if (_selectedDay == null) return;

    final dateTime = DateTime(
      _selectedDay!.year,
      _selectedDay!.month,
      _selectedDay!.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final newTodo = Todo(
      id: const Uuid().v4(),
      title: _todoController.text,
      description: _descriptionController.text,
      date: dateTime,
      color: _selectedColor,
    );

    await _firebaseService.addTodo(newTodo);

    Navigator.pop(context);
    _todoController.clear();
    _descriptionController.clear();
    _selectedTime = TimeOfDay.now();
    _selectedColor = 0xFF2196F3;
  }

  void _showAddTodoDialog() {
    _selectedTime = TimeOfDay.now();
    _selectedColor = 0xFF2196F3;
    _descriptionController.clear();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          title: const Text('> ADD_TASK', style: TextStyle(fontSize: 22)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _todoController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                  autofocus: true,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text('Time: '),
                    TextButton(
                      onPressed: () async {
                        final TimeOfDay? picked = await showTimePicker(
                          context: context,
                          initialTime: _selectedTime,
                        );
                        if (picked != null && picked != _selectedTime) {
                          setState(() {
                            _selectedTime = picked;
                          });
                        }
                      },
                      child: Text(
                        _selectedTime.format(context),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('Color:'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _colors.map((color) {
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedColor = color);
                      },
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Color(color),
                          shape: BoxShape.circle,
                          border: _selectedColor == color
                              ? Border.all(color: Colors.white, width: 2)
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: _addTodo,
              child: const Text('ADD'),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleTodo(Todo todo) async {
    todo.isCompleted = !todo.isCompleted;
    await _firebaseService.updateTodo(todo);
  }

  void _deleteTodo(Todo todo) async {
    await _firebaseService.deleteTodo(todo.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('> CALENDAR_&_TODO'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: StreamBuilder<List<Todo>>(
        stream: _firebaseService.getTodos(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            _processTodos(snapshot.data!);
          }
          return Column(
            children: [
              TableCalendar(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                selectedDayPredicate: (day) {
                  return isSameDay(_selectedDay, day);
                },
                onDaySelected: (selectedDay, focusedDay) {
                  if (!isSameDay(_selectedDay, selectedDay)) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                  }
                },
                onFormatChanged: (format) {
                  if (_calendarFormat != format) {
                    setState(() {
                      _calendarFormat = format;
                    });
                  }
                },
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },
                eventLoader: _getTodosForDay,
                calendarStyle: CalendarStyle(
                  defaultTextStyle: const TextStyle(color: Colors.white70),
                  weekendTextStyle: const TextStyle(color: Colors.white54),
                  selectedDecoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondary,
                    shape: BoxShape.circle,
                  ),
                ),
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(height: 30, thickness: 1),
              Expanded(
                child: ListView(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 8.0),
                      child: Text(
                        _selectedDay != null
                            ? '> TASKS_FOR [${DateFormat('yyyy-MM-dd').format(_selectedDay!)}]'
                            : '> SELECT_A_DATE',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    ..._getTodosForDay(_selectedDay ?? DateTime.now())
                        .map((todo) {
                      return Slidable(
                        key: Key(todo.id),
                        endActionPane: ActionPane(
                          motion: const ScrollMotion(),
                          children: [
                            SlidableAction(
                              onPressed: (context) => _deleteTodo(todo),
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              icon: Icons.delete,
                              label: 'Delete',
                            ),
                          ],
                        ),
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 4),
                          decoration: BoxDecoration(
                            color: todo.isCompleted
                                ? Colors.grey.withValues(alpha: 0.1)
                                : Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: todo.isCompleted
                                  ? Colors.grey.withValues(alpha: 0.3)
                                  : Color(todo.color).withValues(alpha: 0.5),
                            ),
                          ),
                          child: ListTile(
                            leading: GestureDetector(
                              onTap: () => _toggleTodo(todo),
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: todo.isCompleted
                                      ? Colors.grey
                                      : Color(todo.color),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    width: 2,
                                  ),
                                ),
                                child: todo.isCompleted
                                    ? const Icon(Icons.check,
                                        size: 16, color: Colors.white)
                                    : null,
                              ),
                            ),
                            title: Text(
                              todo.title,
                              style: TextStyle(
                                decoration: todo.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: todo.isCompleted
                                    ? Colors.grey
                                    : Colors.white,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  DateFormat('HH:mm').format(todo.date),
                                  style: TextStyle(
                                    color: Colors.grey.withValues(alpha: 0.7),
                                    fontSize: 12,
                                  ),
                                ),
                                if (todo.description.isNotEmpty)
                                  Text(
                                    todo.description,
                                    style: TextStyle(
                                      color: Colors.grey.withValues(alpha: 0.9),
                                      fontSize: 13,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                              ],
                            ),
                            trailing: PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert,
                                  color: Colors.grey),
                              onSelected: (value) {
                                if (value == 'delete') {
                                  _deleteTodo(todo);
                                } else if (value == 'toggle') {
                                  _toggleTodo(todo);
                                }
                              },
                              itemBuilder: (BuildContext context) =>
                                  <PopupMenuEntry<String>>[
                                PopupMenuItem<String>(
                                  value: 'toggle',
                                  child: Text(todo.isCompleted
                                      ? 'Mark as Incomplete'
                                      : 'Mark as Complete'),
                                ),
                                const PopupMenuItem<String>(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                    if (_getTodosForDay(_selectedDay ?? DateTime.now()).isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Center(
                          child: Text(
                            '// No tasks found.\n// Tap + to add one.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTodoDialog,
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: const Icon(Icons.add),
      ),
    );
  }
}
