import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/todo_bloc.dart';
import '../models/todo.dart';
import 'todo_form_sheet.dart';

class TodoDetailPage extends StatelessWidget {
  final int todoId;

  const TodoDetailPage({super.key, required this.todoId});

  Todo? _findTodo(TodoState state) {
    try {
      return state.todos.firstWhere((t) => t.id == todoId);
    } catch (_) {
      return null;
    }
  }

  String _formatStatus(TodoStatus status) {
    switch (status) {
      case TodoStatus.todo:
        return 'TODO';
      case TodoStatus.inProgress:
        return 'In-Progress';
      case TodoStatus.done:
        return 'Done';
    }
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    final mm = m.toString().padLeft(2, '0');
    final ss = s.toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: Stream.periodic(
        const Duration(seconds: 1),
        (_) => DateTime.now().millisecondsSinceEpoch,
      ),
      initialData: DateTime.now().millisecondsSinceEpoch,
      builder: (context, snapshot) {
        final now = snapshot.data ?? DateTime.now().millisecondsSinceEpoch;
        return BlocBuilder<TodoBloc, TodoState>(
          builder: (context, state) {
            final todo = _findTodo(state);
            if (todo == null || todo.id == null) {
              return Scaffold(
                appBar: AppBar(
                  title: const Text('Details'),
                ),
                body: const Center(
                  child: Text('Todo not found'),
                ),
              );
            }
            final remaining = todo.remainingSeconds(now);
            if (remaining <= 0 && todo.status != TodoStatus.done) {
              context.read<TodoBloc>().add(CompleteTodo(todo.id!));
            }
            return Scaffold(
              appBar: AppBar(
                title: const Text('Details'),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (ctx) {
                          return BlocProvider.value(
                            value: context.read<TodoBloc>(),
                            child: TodoFormSheet(initial: todo),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      todo.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _formatStatus(todo.status),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: todo.status == TodoStatus.done
                            ? Colors.green
                            : todo.status == TodoStatus.inProgress
                                ? Colors.orange
                                : Colors.blueGrey,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      todo.description,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 32),
                    Center(
                      child: Text(
                        _formatTime(remaining),
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (todo.status != TodoStatus.done)
                          if (!todo.isRunning)
                            IconButton(
                              onPressed: () {
                                context.read<TodoBloc>().add(StartTodo(todo.id!));
                              },
                              iconSize: 32,
                              icon: const Icon(Icons.play_arrow),
                            )
                          else
                            IconButton(
                              onPressed: () {
                                context.read<TodoBloc>().add(PauseTodo(todo.id!, remaining));
                              },
                              iconSize: 32,
                              icon: const Icon(Icons.pause),
                            ),
                        if (todo.status != TodoStatus.done)
                          const SizedBox(width: 16),
                        if (todo.status != TodoStatus.done)
                          IconButton(
                            onPressed: () {
                              context.read<TodoBloc>().add(StopTodo(todo.id!));
                            },
                            iconSize: 32,
                            icon: const Icon(Icons.stop),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: ElevatedButton(
                        onPressed: () {
                          context.read<TodoBloc>().add(CompleteTodo(todo.id!));
                        },
                        child: const Text('Mark as Done'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

