import 'package:flutter/material.dart';

import '../../data/local/database/local_database.dart';
import '../common/app_colors.dart';
import '../common/app_bottom_sheet.dart';
import '../views/dashboard/dashboard_viewmodel.dart';
import 'common/glass_surface.dart';

class ExamManagementSection extends StatelessWidget {
  const ExamManagementSection({required this.viewModel, super.key});

  final DashboardViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Exams & countdowns',
                  style: Theme.of(context).textTheme.titleLarge),
            ),
            FilledButton.icon(
              onPressed: () async {
                final subjects = await viewModel.subjects.first;
                if (context.mounted) {
                  await _showExamDialog(context, viewModel, subjects);
                }
              },
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add exam'),
              style: FilledButton.styleFrom(
                backgroundColor: kcPrimaryDark,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        StreamBuilder<List<Subject>>(
          stream: viewModel.subjects,
          builder: (context, subjectSnapshot) {
            final subjects = subjectSnapshot.data ?? const <Subject>[];
            final subjectNames = {
              for (final subject in subjects) subject.id: subject.name,
            };
            return StreamBuilder<List<Exam>>(
              stream: viewModel.exams,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const GlassSurface(
                    child: Text('Could not load your exams.'),
                  );
                }
                if (!snapshot.hasData) {
                  return const GlassSurface(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final exams = snapshot.data!;
                if (exams.isEmpty) {
                  return const GlassSurface(
                    child: Text(
                      'Add an exam to see its date and countdown here.',
                      style: TextStyle(color: kcMuted),
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final exam in exams) ...[
                      _ExamCard(
                        exam: exam,
                        subjectName: exam.subjectId == null
                            ? null
                            : subjectNames[exam.subjectId],
                        onEdit: () => _editExam(context, viewModel, exam),
                        onDelete: () => _deleteExam(context, viewModel, exam),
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

  Future<void> _editExam(
    BuildContext context,
    DashboardViewModel viewModel,
    Exam exam,
  ) async {
    final subjects = await viewModel.subjects.first;
    if (context.mounted) {
      await _showExamDialog(context, viewModel, subjects, exam: exam);
    }
  }

  Future<void> _deleteExam(
    BuildContext context,
    DashboardViewModel viewModel,
    Exam exam,
  ) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => AppBottomSheet(
        title: const Text('Delete exam?'),
        content: Text('“${exam.title}” will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(sheetContext, false),
            child: const Text('Keep exam'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(sheetContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await _runExamAction(
        context,
        () => viewModel.deleteExam(exam.id),
      );
    }
  }
}

class _ExamCard extends StatelessWidget {
  const _ExamCard({
    required this.exam,
    required this.subjectName,
    required this.onEdit,
    required this.onDelete,
  });

  final Exam exam;
  final String? subjectName;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final difference = DateUtils.dateOnly(exam.examAt)
        .difference(DateUtils.dateOnly(now))
        .inDays;
    final countdown = difference > 1
        ? '$difference days left'
        : difference == 1
            ? 'Tomorrow'
            : difference == 0
                ? 'Today'
                : '${difference.abs()} days ago';
    final countdownColor = difference < 0
        ? kcMuted
        : difference == 0
            ? const Color(0xFFB85C73)
            : kcPrimaryDark;

    return GlassSurface(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: kcLavender,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.school_rounded, color: kcPrimaryDark),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exam.title,
                    style: const TextStyle(
                        color: kcInk, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  '${_dateLabel(exam.examAt)} • ${TimeOfDay.fromDateTime(exam.examAt).format(context)}',
                  style: const TextStyle(color: kcMuted, fontSize: 12),
                ),
                if (subjectName != null)
                  Text(subjectName!,
                      style: const TextStyle(color: kcMuted, fontSize: 11)),
                const SizedBox(height: 5),
                Text(countdown,
                    style: TextStyle(
                        color: countdownColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Exam actions',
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

class StudyCalendarSection extends StatefulWidget {
  const StudyCalendarSection({required this.viewModel, super.key});

  final DashboardViewModel viewModel;

  @override
  State<StudyCalendarSection> createState() => _StudyCalendarSectionState();
}

class _StudyCalendarSectionState extends State<StudyCalendarSection> {
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Study calendar', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        GlassSurface(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: CalendarDatePicker(
            initialDate: _selectedDate,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
            onDateChanged: (date) =>
                setState(() => _selectedDate = DateUtils.dateOnly(date)),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Agenda • ${_dateLabel(_selectedDate)}',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(color: kcInk, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        StreamBuilder<List<Exam>>(
          stream: widget.viewModel.exams,
          builder: (context, examSnapshot) => StreamBuilder<List<Task>>(
            stream: widget.viewModel.tasks,
            builder: (context, taskSnapshot) =>
                StreamBuilder<List<StudySession>>(
              stream: widget.viewModel.studySessions,
              builder: (context, sessionSnapshot) {
                if (examSnapshot.hasError ||
                    taskSnapshot.hasError ||
                    sessionSnapshot.hasError) {
                  return const GlassSurface(
                    child: Text('Could not load calendar events.'),
                  );
                }
                if (!examSnapshot.hasData ||
                    !taskSnapshot.hasData ||
                    !sessionSnapshot.hasData) {
                  return const GlassSurface(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final events = <_CalendarEvent>[];
                for (final exam in examSnapshot.data!) {
                  if (_sameDay(exam.examAt, _selectedDate)) {
                    events.add(_CalendarEvent(
                      title: exam.title,
                      kind: 'Exam',
                      time: exam.examAt,
                    ));
                  }
                }
                for (final task in taskSnapshot.data!) {
                  if (task.dueAt != null &&
                      _sameDay(task.dueAt!, _selectedDate)) {
                    events.add(_CalendarEvent(
                      title: task.title,
                      kind: 'Task due',
                      time: task.dueAt!,
                    ));
                  }
                }
                for (final session in sessionSnapshot.data!) {
                  if (_sameDay(session.plannedStart, _selectedDate)) {
                    events.add(_CalendarEvent(
                      title: session.title,
                      kind: 'Study session',
                      time: session.plannedStart,
                    ));
                  }
                }
                events.sort((a, b) => a.time.compareTo(b.time));
                if (events.isEmpty) {
                  return const GlassSurface(
                    child: Text(
                      'Nothing scheduled for this day. Choose another date or add an exam, task or study session.',
                      style: TextStyle(color: kcMuted, height: 1.4),
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final event in events) ...[
                      GlassSurface(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 13, vertical: 10),
                        child: Row(
                          children: [
                            Icon(
                              event.kind == 'Exam'
                                  ? Icons.school_outlined
                                  : event.kind == 'Task due'
                                      ? Icons.checklist_rounded
                                      : Icons.timer_outlined,
                              color: kcPrimaryDark,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(event.title,
                                      style: const TextStyle(
                                          color: kcInk,
                                          fontWeight: FontWeight.w700)),
                                  Text(event.kind,
                                      style: const TextStyle(
                                          color: kcMuted, fontSize: 11)),
                                ],
                              ),
                            ),
                            Text(
                              TimeOfDay.fromDateTime(event.time)
                                  .format(context),
                              style:
                                  const TextStyle(color: kcMuted, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _CalendarEvent {
  const _CalendarEvent({
    required this.title,
    required this.kind,
    required this.time,
  });

  final String title;
  final String kind;
  final DateTime time;
}

Future<void> _showExamDialog(
  BuildContext context,
  DashboardViewModel viewModel,
  List<Subject> subjects, {
  Exam? exam,
}) async {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController(text: exam?.title ?? '');
  final detailsController = TextEditingController(text: exam?.details ?? '');
  int? subjectId = exam?.subjectId;
  DateTime examAt = exam?.examAt ?? DateTime.now().add(const Duration(days: 7));

  try {
    final draft = await showModalBottomSheet<_ExamDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setDialogState) => AppBottomSheet(
          title: Text(exam == null ? 'Add an exam' : 'Edit exam'),
          content: Form(
            key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleController,
                    maxLength: 180,
                    decoration: const InputDecoration(labelText: 'Exam title'),
                  validator: (value) => value == null || value.trim().isEmpty
                            ? 'Enter an exam title'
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
                        child: Text('General exam'),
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
                  OutlinedButton.icon(
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: examAt,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (date == null) return;
                      if (!context.mounted) return;
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.fromDateTime(examAt),
                      );
                      if (time == null) return;
                      setDialogState(() => examAt = DateTime(
                            date.year,
                            date.month,
                            date.day,
                            time.hour,
                            time.minute,
                          ));
                    },
                    icon: const Icon(Icons.event_outlined, size: 18),
                    label: Text(
                      '${_dateLabel(examAt)} • ${TimeOfDay.fromDateTime(examAt).format(context)}',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: detailsController,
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
                  _ExamDraft(
                    subjectId: subjectId,
                    title: titleController.text.trim(),
                    examAt: examAt,
                    details: detailsController.text.trim(),
                  ),
                );
              },
              child: Text(exam == null ? 'Save exam' : 'Save changes'),
            ),
          ],
        ),
      ),
    );
    if (draft == null) return;
    if (!context.mounted) return;
    await _runExamAction(
      context,
      () => exam == null
          ? viewModel.createExam(
              subjectId: draft.subjectId,
              title: draft.title,
              examAt: draft.examAt,
              details: draft.details,
            )
          : viewModel.updateExam(
              exam: exam,
              subjectId: draft.subjectId,
              title: draft.title,
              examAt: draft.examAt,
              details: draft.details,
            ),
    );
  } finally {
    titleController.dispose();
    detailsController.dispose();
  }
}

class _ExamDraft {
  const _ExamDraft({
    required this.subjectId,
    required this.title,
    required this.examAt,
    required this.details,
  });

  final int? subjectId;
  final String title;
  final DateTime examAt;
  final String details;
}

Future<void> _runExamAction(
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

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String _dateLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
