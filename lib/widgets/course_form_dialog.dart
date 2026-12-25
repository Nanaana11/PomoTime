import 'package:flutter/material.dart';

import '../models/course.dart';
import '../services/pomodoro_service.dart';

class CourseFormDialog extends StatefulWidget {
  final Course? course; // null = tambah, terisi = ubah
  final List<String> existingNames;

  const CourseFormDialog({super.key, this.course, required this.existingNames});

  @override
  State<CourseFormDialog> createState() => _CourseFormDialogState();
}

class _CourseFormDialogState extends State<CourseFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _sksController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.course?.name ?? '');
    _sksController = TextEditingController(
      text: widget.course?.sks?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _sksController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final sksText = _sksController.text.trim();
    final result = Course(
      id: widget.course?.id,
      name: _nameController.text.trim(),
      sks: sksText.isEmpty ? null : int.parse(sksText),
    );
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.course != null;

    return AlertDialog(
      title: Text(isEdit ? 'Ubah Mata Kuliah' : 'Tambah Mata Kuliah'),
      content: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nama mata kuliah'),
              textCapitalization: TextCapitalization.words,
              validator: (value) => validateCourseName(
                value,
                widget.existingNames,
                currentName: widget.course?.name,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _sksController,
              decoration: const InputDecoration(labelText: 'SKS (Opsional)'),
              keyboardType: TextInputType.number,
              validator: validateSks,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _save, child: const Text('Simpan')),
      ],
    );
  }
}
