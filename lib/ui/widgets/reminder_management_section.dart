import 'package:flutter/material.dart';

import '../../data/local/database/local_database.dart';
import '../common/app_colors.dart';
import '../common/app_bottom_sheet.dart';
import '../views/dashboard/dashboard_viewmodel.dart';
import 'common/glass_surface.dart';

class ReminderManagementSection extends StatelessWidget {
  const ReminderManagementSection({required this.viewModel, super.key});

  final DashboardViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Task>>(
      stream: viewModel.tasks,
      builder: (context, taskSnapshot) {
        final tasks = taskSnapshot.data ?? const <Task>[];
        return StreamBuilder<List<Exam>>(
          stream: viewModel.exams,
          builder: (context, examSnapshot) {
            final exams = examSnapshot.data ?? const <Exam>[];
            final targetTitles = <String, String>{
              for (final task in tasks) 'task:${task.id}': task.title,
              for (final exam in exams) 'exam:${exam.id}': exam.title,
            };
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Reminders',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: tasks.isEmpty && exams.isEmpty
                          ? null
                          : () => _showReminderDialog(
                              context, viewModel, tasks, exams),
                      icon: const Icon(Icons.add_alert_rounded, size: 18),
                      label: const Text('Add reminder'),
                      style: FilledButton.styleFrom(
                        backgroundColor: kcPrimaryDark,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                StreamBuilder<List<Reminder>>(
                  stream: viewModel.reminders,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const GlassSurface(
                          child: Text('Could not load reminders.'));
                    }
                    if (!snapshot.hasData) {
                      return const GlassSurface(
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final reminders = snapshot.data!;
                    if (reminders.isEmpty) {
                      return const GlassSurface(
                        child: Row(
                          children: [
                            Icon(Icons.notifications_active_outlined,
                                color: kcPrimaryDark, size: 25),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Set an offline notification for an assignment or exam. Daily and weekly repeats are supported.',
                                style: TextStyle(color: kcInk, height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return Column(
                      children: [
                        for (final reminder in reminders) ...[
                          GlassSurface(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            child: Row(
                              children: [
                                const Icon(Icons.notifications_active_outlined,
                                    color: kcPrimaryDark),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        targetTitles[
                                                '${reminder.targetType}:${reminder.targetId}'] ??
                                            'Study reminder',
                                        style: const TextStyle(
                                          color: kcInk,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        _formatReminder(reminder),
                                        style: const TextStyle(
                                            color: kcMuted, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Delete reminder',
                                  onPressed: () async {
                                    await viewModel.deleteReminder(reminder.id);
                                  },
                                  icon:
                                      const Icon(Icons.delete_outline_rounded),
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
      },
    );
  }
}

class _ReminderTarget {
  const _ReminderTarget({
    required this.type,
    required this.id,
    required this.title,
    this.subjectId,
  });

  final String type;
  final int id;
  final String title;
  final int? subjectId;

  @override
  bool operator ==(Object other) =>
      other is _ReminderTarget && other.type == type && other.id == id;

  @override
  int get hashCode => Object.hash(type, id);
}

class _ReminderDraft {
  const _ReminderDraft({
    required this.target,
    required this.scheduledAt,
    required this.repeatRule,
  });

  final _ReminderTarget target;
  final DateTime scheduledAt;
  final String repeatRule;
}

Future<void> _showReminderDialog(
  BuildContext context,
  DashboardViewModel viewModel,
  List<Task> tasks,
  List<Exam> exams,
) async {
  final targets = [
    for (final task in tasks)
      _ReminderTarget(
        type: 'task',
        id: task.id,
        title: task.title,
        subjectId: task.subjectId,
      ),
    for (final exam in exams)
      _ReminderTarget(
        type: 'exam',
        id: exam.id,
        title: exam.title,
        subjectId: exam.subjectId,
      ),
  ];
  _ReminderTarget? selectedTarget = targets.first;
  DateTime selectedAt = DateTime.now().add(const Duration(hours: 1));
  String repeatRule = 'none';
  String? validationMessage;

  final draft = await showModalBottomSheet<_ReminderDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setDialogState) => AppBottomSheet(
        title: const Text('Add reminder'),
        content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<_ReminderTarget>(
                initialValue: selectedTarget,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Task or exam'),
                items: [
                  for (final target in targets)
                    DropdownMenuItem(
                      value: target,
                      child: Text(
                        '${target.type == 'task' ? 'Task' : 'Exam'} · ${target.title}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              onChanged: (value) =>
                  setDialogState(() => selectedTarget = value),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: selectedAt,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                  );
                  if (date == null || !context.mounted) return;
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(selectedAt),
                  );
                  if (time == null) return;
                  setDialogState(() {
                    selectedAt = DateTime(
                      date.year,
                      date.month,
                      date.day,
                      time.hour,
                      time.minute,
                    );
                    validationMessage = null;
                  });
                },
                icon: const Icon(Icons.schedule_rounded),
                label: Text(_formatDateTime(selectedAt)),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: repeatRule,
                decoration: const InputDecoration(labelText: 'Repeat'),
                items: const [
                  DropdownMenuItem(value: 'none', child: Text('Does not repeat')),
                  DropdownMenuItem(value: 'daily', child: Text('Daily')),
                  DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                ],
                onChanged: (value) {
                  if (value != null) setDialogState(() => repeatRule = value);
                },
              ),
              if (validationMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    validationMessage!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
            ],
          ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(sheetContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (selectedTarget == null ||
                  !selectedAt.isAfter(DateTime.now())) {
                setDialogState(() {
                  validationMessage = 'Choose a reminder time in the future.';
                });
                return;
              }
              Navigator.pop(
                sheetContext,
                _ReminderDraft(
                  target: selectedTarget!,
                  scheduledAt: selectedAt,
                  repeatRule: repeatRule,
                ),
              );
            },
            child: const Text('Schedule'),
          ),
        ],
      ),
    ),
  );

  if (draft != null) {
    try {
      await viewModel.createReminder(
        targetType: draft.target.type,
        targetId: draft.target.id,
        subjectId: draft.target.subjectId,
        targetTitle: draft.target.title,
        scheduledAt: draft.scheduledAt,
        repeatRule: draft.repeatRule,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reminder scheduled on this device.')),
        );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not schedule reminder: $error')),
        );
      }
    }
  }
}

String _formatReminder(Reminder reminder) {
  final date = reminder.scheduledAt;
  final dateText =
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  final timeText =
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  final repeat = reminder.repeatRule == null
      ? 'Once'
      : reminder.repeatRule == 'daily'
          ? 'Daily'
          : 'Weekly';
  return '$dateText · $timeText · $repeat';
}

String _formatDateTime(DateTime date) {
  final dateText =
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  final timeText =
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  return '$dateText at $timeText';
}
