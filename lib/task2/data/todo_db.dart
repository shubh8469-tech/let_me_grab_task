import 'dart:developer';

import 'package:hive_flutter/hive_flutter.dart';

import '../models/todo.dart';

class TodoDb {
  TodoDb._internal();

  static final TodoDb instance = TodoDb._internal();

  Box? _box;

  Future<Box> get box async {
    if (_box != null) {
      return _box!;
    }
    _box = await Hive.openBox('todos');
    return _box!;
  }

  Future<List<Todo>> getTodos() async {
    final b = await box;
    final items = <Todo>[];
    for (final key in b.keys) {
      log('key : $key');
      final value = b.get(key);
      if (value is Map) {
        final map = Map<String, dynamic>.from(value);
        map['id'] = key;
        items.add(Todo.fromMap(map));
      }
    }
    items.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
    return items;
  }

  Future<Todo> insert(Todo todo) async {
    final b = await box;
    final stored = todo.toMap();
    stored['id'] = null;
    final key = await b.add(stored);
    final item = todo.copyWith(id: key);
    await b.put(key, item.toMap());
    return item;
  }

  Future<void> update(Todo todo) async {
    if (todo.id == null) return;
    final b = await box;
    final map = todo.toMap();
    map['id'] = todo.id;
    await b.put(todo.id, map);
  }

  Future<void> delete(int id) async {
    final b = await box;
    await b.delete(id);
  }
}

