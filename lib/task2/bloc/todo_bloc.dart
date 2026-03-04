import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../data/todo_db.dart';
import '../models/todo.dart';

part 'todo_event.dart';
part 'todo_state.dart';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  final TodoDb db;

  TodoBloc({required this.db}) : super(const TodoState()) {
    on<LoadTodos>(_onLoadTodos);
    on<AddTodo>(_onAddTodo);
    on<UpdateTodoEvent>(_onUpdateTodo);
    on<DeleteTodoEvent>(_onDeleteTodo);
    on<StartTodo>(_onStartTodo);
    on<PauseTodo>(_onPauseTodo);
    on<StopTodo>(_onStopTodo);
    on<CompleteTodo>(_onCompleteTodo);
  }

  Future<void> _onLoadTodos(LoadTodos event, Emitter<TodoState> emit) async {
    emit(state.copyWith(isLoading: true));
    final items = await db.getTodos();
    emit(state.copyWith(
      isLoading: false,
      todos: items,
    ));
  }

  Future<void> _onAddTodo(AddTodo event, Emitter<TodoState> emit) async {
    final todo = Todo(
      title: event.title.trim(),
      description: event.description.trim(),
      totalSeconds: event.totalSeconds,
    );
    await db.insert(todo);
    final items = await db.getTodos();
    emit(state.copyWith(todos: items));
  }

  Future<void> _onUpdateTodo(UpdateTodoEvent event, Emitter<TodoState> emit) async {
    await db.update(
      event.todo.copyWith(
        title: event.todo.title.trim(),
        description: event.todo.description.trim(),
      ),
    );
    final items = await db.getTodos();
    emit(state.copyWith(todos: items));
  }

  Future<void> _onDeleteTodo(DeleteTodoEvent event, Emitter<TodoState> emit) async {
    await db.delete(event.id);
    final items = await db.getTodos();
    emit(state.copyWith(todos: items));
  }

  Future<void> _onStartTodo(StartTodo event, Emitter<TodoState> emit) async {
    final index = state.todos.indexWhere((t) => t.id == event.id);
    if (index == -1) return;
    final current = state.todos[index];
    if (current.isDone) return;
    final updatedTodo = current.copyWith(
      status: TodoStatus.inProgress,
      lastStartMillis: DateTime.now().millisecondsSinceEpoch,
    );
    await db.update(updatedTodo);
    final list = List<Todo>.from(state.todos);
    list[index] = updatedTodo;
    emit(state.copyWith(todos: list));
  }

  Future<void> _onPauseTodo(PauseTodo event, Emitter<TodoState> emit) async {
    final index = state.todos.indexWhere((t) => t.id == event.id);
    if (index == -1) return;
    final current = state.todos[index];
    if (!current.isRunning || current.lastStartMillis == null) return;
    var elapsed = current.totalSeconds - event.remainingSeconds;
    if (elapsed < 0) elapsed = 0;
    if (elapsed > current.totalSeconds) elapsed = current.totalSeconds;
    var updatedTodo = current.copyWith(
      elapsedSeconds: elapsed,
      resetLastStartMillis: true,
    );
    if (elapsed >= current.totalSeconds) {
      updatedTodo = updatedTodo.copyWith(status: TodoStatus.done);
    }
    await db.update(updatedTodo);
    final list = List<Todo>.from(state.todos);
    list[index] = updatedTodo;
    emit(state.copyWith(todos: list));
  }

  Future<void> _onStopTodo(StopTodo event, Emitter<TodoState> emit) async {
    final index = state.todos.indexWhere((t) => t.id == event.id);
    if (index == -1) return;
    var current = state.todos[index];
    current = current.copyWith(
      elapsedSeconds: 0,
      status: TodoStatus.todo,
      resetLastStartMillis: true,
    );
    await db.update(current);
    final list = List<Todo>.from(state.todos);
    list[index] = current;
    emit(state.copyWith(todos: list));
  }

  Future<void> _onCompleteTodo(CompleteTodo event, Emitter<TodoState> emit) async {
    final index = state.todos.indexWhere((t) => t.id == event.id);
    if (index == -1) return;
    var current = state.todos[index];
    current = current.copyWith(
      elapsedSeconds: current.totalSeconds,
      status: TodoStatus.done,
      resetLastStartMillis: true,
    );
    await db.update(current);
    final list = List<Todo>.from(state.todos);
    list[index] = current;
    emit(state.copyWith(todos: list));
  }
}

