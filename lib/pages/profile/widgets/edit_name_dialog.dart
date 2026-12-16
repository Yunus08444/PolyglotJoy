import 'package:flutter/material.dart';

/// Asks for a new first and last name; returns null when cancelled.
Future<(String, String)?> showEditNameDialog(
  BuildContext context, {
  required String firstName,
  required String lastName,
}) {
  return showDialog<(String, String)>(
    context: context,
    builder: (_) => _EditNameDialog(firstName: firstName, lastName: lastName),
  );
}

class _EditNameDialog extends StatefulWidget {
  const _EditNameDialog({required this.firstName, required this.lastName});

  final String firstName;
  final String lastName;

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final _first = TextEditingController(text: widget.firstName);
  late final _last = TextEditingController(text: widget.lastName);

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Редактировать профиль'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _first,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Имя',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _last,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Фамилия',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        ElevatedButton(
          onPressed: () =>
              Navigator.pop(context, (_first.text.trim(), _last.text.trim())),
          child: const Text('Сохранить'),
        ),
      ],
    );
  }
}
