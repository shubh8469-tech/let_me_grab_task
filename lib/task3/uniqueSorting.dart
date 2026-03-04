import 'package:flutter/material.dart';

class TaskThreePage extends StatefulWidget {
  const TaskThreePage({super.key});

  @override
  State<TaskThreePage> createState() => _TaskThreePageState();
}

class _TaskThreePageState extends State<TaskThreePage> {
  final TextEditingController _controller = TextEditingController();
  String? _resultText;

  void _processInput() {
    final line = _controller.text.trim();
    if (line.isEmpty) {
      setState(() {
        _resultText = 'Please enter at least one integer.';
      });
      return;
    }
    final parts = line.split(RegExp(r'[,\s]+'));
    final List<int> numbers = [];
    final List<String> invalidTokens = [];

    for (final part in parts) {
      if (part.isEmpty) continue;
      final value = int.tryParse(part);
      if (value == null) {
        invalidTokens.add(part);
      } else {
        numbers.add(value);
      }
    }

    if (numbers.isEmpty) {
      setState(() {
        _resultText =
            'No valid integers found. Please enter values like "10 5 3" or "10,5,3".';
      });
      return;
    }

    if (invalidTokens.isNotEmpty) {
      setState(() {
        _resultText =
            'These values are not valid integers: ${invalidTokens.join(', ')}. Please enter only whole numbers.';
      });
      return;
    }

    final List<int> uniqueNumbers = removeDuplicates(numbers);
    manualSort(uniqueNumbers);

    setState(() {
      _resultText = 'Sorted unique list: $uniqueNumbers';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task 3 - Unique Sort'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text(
              'Enter integers (separated by commas):',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText:
                    'Example: 10,7,6,5,9,3,4,4,2',
              ),
              onSubmitted: (_) => _processInput(),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _processInput,
                child: const Text('Remove duplicates and sort'),
              ),
            ),
            const SizedBox(height: 16),
            if (_resultText != null)
              Text(
                _resultText!,
                style: const TextStyle(fontSize: 16),
              ),
          ],
        ),
      ),
    );
  }
}

List<int> removeDuplicates(List<int> input) {
  List<int> result = [];

  for (int i = 0; i < input.length; i++) {
    int current = input[i];
    bool alreadyExists = false;
    for (int j = 0; j < result.length; j++) {
      if (result[j] == current) {
        alreadyExists = true;
        break;
      }
    }

    if (!alreadyExists) {
      result.add(current);
    }
  }

  return result;
}

void manualSort(List<int> list) {
  for (int i = 0; i < list.length - 1; i++) {
    int minIndex = i;

    for (int j = i + 1; j < list.length; j++) {
      if (list[j] < list[minIndex]) {
        minIndex = j;
      }
    }

    if (minIndex != i) {
      int temp = list[i];
      list[i] = list[minIndex];
      list[minIndex] = temp;
    }
  }
}

