import 'package:flutter/material.dart';

import '../../data/local/database/local_database.dart';
import '../common/app_colors.dart';
import '../common/app_bottom_sheet.dart';
import '../views/dashboard/dashboard_viewmodel.dart';
import 'common/glass_surface.dart';

class TaskManagementSection extends StatefulWidget {
  const TaskManagementSection({required this.viewModel, super.key});

  final DashboardViewModel viewModel;

  @override
  State<TaskManagementSection> createState() => _TaskManagementSectionState();
}

class _TaskManagementSectionState extends State<TaskManagementSection> {
  String _filter = 'open';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Tasks & assignments',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            FilledButton.icon(
              onPressed: () async {
                final subjects = await widget.viewModel.subjects.first;
                if (context.mounted) {
                  await _showTaskDialog(context, widget.viewModel, subjects);
                }
              },
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add task'),
              style: FilledButton.styleFrom(
                backgroundColor: kcPrimaryDark,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            _filterChip('Open', 'open'),
            _filterChip('Completed', 'completed'),
            _filterChip('All', 'all'),
          ],
        ),
        const SizedBox(height: 12),
        StreamBuilder<List<Subject>>(
          stream: widget.viewModel.subjects,
          builder: (context, subjectSnapshot) {
            final subjects = subjectSnapshot.data ?? const <Subject>[];
            final subjectsById = {
              for (final subject in subjects) subject.id: subject
            };
            return StreamBuilder<List<Task>>(
              stream: widget.viewModel.tasks,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const GlassSurface(
                    child: Text('Could not load your tasks.'),
                  );
                }
                if (!snapshot.hasData) {
                  return const GlassSurface(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final allTasks = snapshot.data!;
                final tasks = allTasks.where((task) {
                  if (_filter == 'open') return !task.isCompleted;
                  if (_filter == 'completed') return task.isCompleted;
                  return true;
                }).toList();
                if (tasks.isEmpty) {
                  return GlassSurface(
                    child: Row(
                      children: [
                        const Icon(Icons.checklist_rounded,
                            color: kcPrimaryDark, size: 25),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _filter == 'completed'
                                ? 'Completed tasks will appear here.'
                                : 'Add an assignment or task to keep your next steps organized.',
                            style: const TextStyle(color: kcInk, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final task in tasks) ...[
                      _TaskCard(
                        task: task,
                        subjectName: task.subjectId == null
                            ? null
                            : subjectsById[task.subjectId]?.name,
                        onToggle: (completed) => _perform(
                          context,
                          () => widget.viewModel.setTaskCompleted(
                            task.id,
                            completed: completed,
                          ),
                        ),
                        onEdit: () async {
                          final latestSubjects =
                              await widget.viewModel.subjects.first;
                          if (context.mounted) {
                            await _showTaskDialog(
                              context,
                              widget.viewModel,
                              latestSubjects,
                              task: task,
                            );
                          }
                        },
                        onDelete: () => _confirmDelete(context, task),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _filterChip(String label, String value) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter == value,
      onSelected: (_) => setState(() => _filter = value),
      selectedColor: kcLavender,
      labelStyle: TextStyle(
        color: _filter == value ? kcPrimaryDark : kcMuted,
        fontWeight: FontWeight.w700,
      ),
      side: BorderSide(
        color: _filter == value
            ? kcPrimaryDark.withValues(alpha: 0.25)
            : Colors.white,
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Task task) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => AppBottomSheet(
        title: const Text('Delete task?'),
        content: Text('“${task.title}” will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(sheetContext, false),
            child: const Text('Keep task'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(sheetContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await _perform(context, () => widget.viewModel.deleteTask(task.id));
    }
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.subjectName,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final Task task;
  final String? subjectName;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final overdue = !task.isCompleted &&
        task.dueAt != null &&
        DateUtils.dateOnly(task.dueAt!)
            .isBefore(DateUtils.dateOnly(DateTime.now()));
    final priorityLabel = switch (task.priority) {
      2 => 'High',
      0 => 'Low',
      _ => 'Normal',
    };
    final priorityColor = task.priority == 2
        ? const Color(0xFFB85C73)
        : task.priority == 0
            ? kcMuted
            : kcPrimaryDark;

    return GlassSurface(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: task.isCompleted,
            onChanged: (value) {
              if (value != null) onToggle(value);
            },
            activeColor: kcPrimaryDark,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    color: kcInk,
                    fontWeight: FontWeight.w700,
                    decoration:
                        task.isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
                if ((task.description ?? '').isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    task.description!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: kcMuted, fontSize: 12),
                  ),
                ],
                const SizedBox(height: 6),
                Wrap(
                  spacing: 7,
                  runSpacing: 4,
                  children: [
                    _MetaPill(label: priorityLabel, color: priorityColor),
                    if (subjectName != null)
                      _MetaPill(label: subjectName!, color: kcPrimaryDark),
                    if (task.dueAt != null)
                      _MetaPill(
                        label: 'Due ${_dateLabel(task.dueAt!)}',
                        color: overdue ? const Color(0xFFB85C73) : kcMuted,
                      ),
                    if (overdue)
                      const _MetaPill(
                          label: 'Overdue', color: Color(0xFFB85C73)),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Task actions',
            onSelected: (value) {
              if (value == 'edit') onEdit();
              if (value == 'delete') onDelete();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

Future<void> _perform(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
  } on Object catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }
}

Future<void> _showTaskDialog(
  BuildContext context,
  DashboardViewModel viewModel,
  List<Subject> subjects, {
  Task? task,
}) async {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController(text: task?.title ?? '');
  final descriptionController =
      TextEditingController(text: task?.description ?? '');
  int? subjectId = task?.subjectId;
  int priority = task?.priority ?? 1;
  DateTime? dueAt = task?.dueAt;

  try {
    final draft = await showModalBottomSheet<_TaskDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setDialogState) => AppBottomSheet(
          title: Text(task == null ? 'Add a task' : 'Edit task'),
          content: Form(
            key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleController,
                    maxLength: 180,
                    decoration: const InputDecoration(labelText: 'Task title'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a task title'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int?>(
                    initialValue: subjectId,
                    isExpanded: true,
                  decoration:
                      const InputDecoration(labelText: 'Subject (optional)'),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('General task'),
                      ),
                      for (final subject in subjects)
                        DropdownMenuItem<int?>(
                          value: subject.id,
                        child:
                            Text(subject.name, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (value) => setDialogState(() => subjectId = value),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    initialValue: priority,
                    decoration: const InputDecoration(labelText: 'Priority'),
                    items: const [
                      DropdownMenuItem(value: 0, child: Text('Low')),
                      DropdownMenuItem(value: 1, child: Text('Normal')),
                      DropdownMenuItem(value: 2, child: Text('High')),
                    ],
                    onChanged: (value) {
                      if (value != null) setDialogState(() => priority = value);
                    },
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () async {
                            final selected = await showDatePicker(
                              context: context,
                              initialDate: dueAt ?? DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100),
                            );
                            if (selected != null) {
                              setDialogState(() => dueAt = DateTime(
                                    selected.year,
                                    selected.month,
                                    selected.day,
                                    23,
                                    59,
                                  ));
                            }
                          },
                          icon: const Icon(Icons.event_outlined, size: 17),
                        label: Text(dueAt == null
                            ? 'Set due date'
                            : _dateLabel(dueAt!)),
                        ),
                        if (dueAt != null)
                          TextButton(
                            onPressed: () => setDialogState(() => dueAt = null),
                            child: const Text('Clear'),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: descriptionController,
                    maxLines: 3,
                    maxLength: 1000,
                    decoration: const InputDecoration(
                      labelText: 'Details (optional)',
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
            ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(sheetContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(
                  sheetContext,
                  _TaskDraft(
                    subjectId: subjectId,
                    title: titleController.text.trim(),
                    description: descriptionController.text.trim(),
                    dueAt: dueAt,
                    priority: priority,
                  ),
                );
              },
              child: Text(task == null ? 'Save task' : 'Save changes'),
            ),
          ],
        ),
      ),
    );
    if (draft == null) return;
    if (!context.mounted) return;
    await _perform(
      context,
      () => task == null
          ? viewModel.createTask(
              subjectId: draft.subjectId,
              title: draft.title,
              description: draft.description,
              dueAt: draft.dueAt,
              priority: draft.priority,
            )
          : viewModel.updateTask(
              task: task,
              subjectId: draft.subjectId,
              title: draft.title,
              description: draft.description,
              dueAt: draft.dueAt,
              priority: draft.priority,
            ),
    );
  } finally {
    titleController.dispose();
    descriptionController.dispose();
  }
}

class _TaskDraft {
  const _TaskDraft({
    required this.subjectId,
    required this.title,
    required this.description,
    required this.dueAt,
    required this.priority,
  });

  final int? subjectId;
  final String title;
  final String description;
  final DateTime? dueAt;
  final int priority;
}

String _dateLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
