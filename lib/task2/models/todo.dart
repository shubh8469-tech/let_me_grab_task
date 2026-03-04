import 'package:equatable/equatable.dart';

enum TodoStatus { todo, inProgress, done }

class Todo extends Equatable {
  final int? id;
  final String title;
  final String description;
  final int totalSeconds;
  final int elapsedSeconds;
  final TodoStatus status;
  final int? lastStartMillis;

  const Todo({
    this.id,
    required this.title,
    required this.description,
    required this.totalSeconds,
    this.elapsedSeconds = 0,
    this.status = TodoStatus.todo,
    this.lastStartMillis,
  });

  bool get isDone => status == TodoStatus.done;

  bool get isRunning => status == TodoStatus.inProgress && lastStartMillis != null;

  int remainingSeconds(int nowMillis) {
    var used = elapsedSeconds;
    if (isRunning && lastStartMillis != null) {
      final extra = ((nowMillis - lastStartMillis!) ~/ 1000).clamp(0, totalSeconds);
      used += extra;
    }
    if (used >= totalSeconds) {
      return 0;
    }
    return totalSeconds - used;
  }

  Todo copyWith({
    int? id,
    String? title,
    String? description,
    int? totalSeconds,
    int? elapsedSeconds,
    TodoStatus? status,
    int? lastStartMillis,
    bool resetLastStartMillis = false,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      status: status ?? this.status,
      lastStartMillis: resetLastStartMillis ? null : (lastStartMillis ?? this.lastStartMillis),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'totalSeconds': totalSeconds,
      'elapsedSeconds': elapsedSeconds,
      'status': status.index,
      'lastStartMillis': lastStartMillis,
    };
  }

  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'] as int?,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      totalSeconds: map['totalSeconds'] as int? ?? 0,
      elapsedSeconds: map['elapsedSeconds'] as int? ?? 0,
      status: TodoStatus.values[(map['status'] as int?)?.clamp(0, TodoStatus.values.length - 1) ?? 0],
      lastStartMillis: map['lastStartMillis'] as int?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        totalSeconds,
        elapsedSeconds,
        status,
        lastStartMillis,
      ];
}

