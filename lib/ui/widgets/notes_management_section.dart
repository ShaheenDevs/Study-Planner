import 'package:flutter/material.dart';

import '../../data/local/database/local_database.dart';
import '../common/app_colors.dart';
import '../common/app_bottom_sheet.dart';
import '../views/dashboard/dashboard_viewmodel.dart';
import 'common/glass_surface.dart';

class NotesManagementSection extends StatelessWidget {
  const NotesManagementSection({required this.viewModel, super.key});

  final DashboardViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Subject>>(
      stream: viewModel.subjects,
      builder: (context, subjectSnapshot) {
        final subjects = subjectSnapshot.data ?? const <Subject>[];
        final subjectsById = {
          for (final subject in subjects) subject.id: subject
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Notes',
                      style: Theme.of(context).textTheme.titleLarge),
                ),
                FilledButton.icon(
                  onPressed: () =>
                      _showNoteDialog(context, viewModel, subjects),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add note'),
                  style: FilledButton.styleFrom(
                    backgroundColor: kcPrimaryDark,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            StreamBuilder<List<Note>>(
              stream: viewModel.notes,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const GlassSurface(
                      child: Text('Could not load your notes.'));
                }
                if (!snapshot.hasData) {
                  return const GlassSurface(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final notes = snapshot.data!;
                if (notes.isEmpty) {
                  return const GlassSurface(
                    child: Row(
                      children: [
                        Icon(Icons.sticky_note_2_outlined,
                            color: kcPrimaryDark, size: 25),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Keep revision points and general study notes here. Notes stay on this device.',
                            style: TextStyle(color: kcInk, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final note in notes) ...[
                      GlassSurface(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 3),
                              child: Icon(Icons.note_alt_outlined,
                                  color: kcPrimaryDark),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    note.title,
                                    style: const TextStyle(
                                      color: kcInk,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                  if (note.subjectId != null)
                                    Text(
                                      subjectsById[note.subjectId]?.name ??
                                          'Subject',
                                      style: const TextStyle(
                                          color: kcPrimaryDark, fontSize: 11),
                                    ),
                                  if (note.content.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(
                                        note.content,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            color: kcMuted, height: 1.35),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              tooltip: 'Note actions',
                              onSelected: (action) async {
                                if (action == 'edit') {
                                  await _showNoteDialog(
                                    context,
                                    viewModel,
                                    subjects,
                                    note: note,
                                  );
                                } else if (action == 'delete') {
                                  await _confirmDelete(
                                      context, viewModel, note);
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                    value: 'edit', child: Text('Edit')),
                                PopupMenuItem(
                                    value: 'delete', child: Text('Delete')),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}

Future<void> _showNoteDialog(
  BuildContext context,
  DashboardViewModel viewModel,
  List<Subject> subjects, {
  Note? note,
}) async {
  final titleController = TextEditingController(text: note?.title ?? '');
  final contentController = TextEditingController(text: note?.content ?? '');
  int? selectedSubjectId = note?.subjectId;
  final formKey = GlobalKey<FormState>();

  try {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setDialogState) => AppBottomSheet(
          title: Text(note == null ? 'Add note' : 'Edit note'),
          content: Form(
            key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleController,
                    autofocus: true,
                    maxLength: 180,
                    decoration: const InputDecoration(labelText: 'Note title'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a title'
                        : null,
                  ),
                  DropdownButtonFormField<int?>(
                    initialValue: selectedSubjectId,
                    decoration: const InputDecoration(labelText: 'Subject'),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('General note'),
                      ),
                      for (final subject in subjects)
                        DropdownMenuItem<int?>(
                          value: subject.id,
                          child: Text(subject.name),
                        ),
                    ],
                    onChanged: (value) =>
                        setDialogState(() => selectedSubjectId = value),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: contentController,
                    minLines: 4,
                    maxLines: 7,
                    decoration: const InputDecoration(
                      labelText: 'Note content',
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
            ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(sheetContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(sheetContext, true);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      if (note == null) {
        await viewModel.createNote(
          subjectId: selectedSubjectId,
          title: titleController.text,
          content: contentController.text,
        );
      } else {
        await viewModel.updateNote(
          note: note,
          subjectId: selectedSubjectId,
          title: titleController.text,
          content: contentController.text,
        );
      }
    }
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save note: $error')),
      );
    }
  } finally {
    titleController.dispose();
    contentController.dispose();
  }
}

Future<void> _confirmDelete(
  BuildContext context,
  DashboardViewModel viewModel,
  Note note,
) async {
  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => AppBottomSheet(
      title: const Text('Delete note?'),
      content: Text('“${note.title}” will be permanently removed.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(sheetContext, false),
          child: const Text('Keep note'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(sheetContext, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (confirmed == true) {
    await viewModel.deleteNote(note.id);
  }
}
