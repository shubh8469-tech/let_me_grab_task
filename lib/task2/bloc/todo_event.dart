part of 'todo_bloc.dart';

abstract class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object?> get props => [];
}

class LoadTodos extends TodoEvent {
  const LoadTodos();
}

class AddTodo extends TodoEvent {
  final String title;
  final String description;
  final int totalSeconds;

  const AddTodo({
    required this.title,
    required this.description,
    required this.totalSeconds,
  });

  @override
  List<Object?> get props => [title, description, totalSeconds];
}

class UpdateTodoEvent extends TodoEvent {
  final Todo todo;

  const UpdateTodoEvent(this.todo);

  @override
  List<Object?> get props => [todo];
}

class DeleteTodoEvent extends TodoEvent {
  final int id;

  const DeleteTodoEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class StartTodo extends TodoEvent {
  final int id;

  const StartTodo(this.id);

  @override
  List<Object?> get props => [id];
}

class PauseTodo extends TodoEvent {
  final int id;
  final int remainingSeconds;

  const PauseTodo(this.id, this.remainingSeconds);

  @override
  List<Object?> get props => [id, remainingSeconds];
}

class StopTodo extends TodoEvent {
  final int id;

  const StopTodo(this.id);

  @override
  List<Object?> get props => [id];
}

class CompleteTodo extends TodoEvent {
  final int id;

  const CompleteTodo(this.id);

  @override
  List<Object?> get props => [id];
}
