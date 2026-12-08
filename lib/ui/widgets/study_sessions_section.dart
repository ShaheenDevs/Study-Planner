import 'package:flutter/material.dart';

import '../../data/local/database/local_database.dart';
import '../../data/repositories/study_session_repository.dart';
import '../common/app_colors.dart';
import '../common/app_bottom_sheet.dart';
import 'common/glass_surface.dart';
import '../views/dashboard/dashboard_viewmodel.dart';

class StudySessionsSection extends StatelessWidget {
  const StudySessionsSection({required this.viewModel, super.key});

  final DashboardViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Study sessions',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            FilledButton.icon(
              onPressed: () async {
                final subjects = await viewModel.subjects.first;
                if (context.mounted) {
                  await _showSessionDialog(context, viewModel, subjects);
                }
              },
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Plan session'),
              style: FilledButton.styleFrom(
                backgroundColor: kcPrimaryDark,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        StreamBuilder<List<StudySession>>(
          stream: viewModel.studySessions,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const GlassSurface(
                child: Text('Could not load your study sessions.'),
              );
            }
            if (!snapshot.hasData) {
              return const GlassSurface(
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final sessions = snapshot.data!;
            if (sessions.isEmpty) {
              return const GlassSurface(
                child: Row(
                  children: [
                    Icon(Icons.timer_outlined, color: kcPrimaryDark, size: 24),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Plan a focused study session and track the time you actually spend learning.',
                        style: TextStyle(color: kcInk, height: 1.4),
                      ),
                    ),
                  ],
                ),
              );
            }
            return Column(
              children: [
                for (final session in sessions) ...[
                  GlassSurface(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: session.status ==
                                    StudySessionRepository.completed
                                ? kcMint
                                : kcLavender,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            session.status == StudySessionRepository.completed
                                ? Icons.check_rounded
                                : session.status ==
                                        StudySessionRepository.running
                                    ? Icons.play_arrow_rounded
                                    : Icons.menu_book_rounded,
                            color: kcPrimaryDark,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                session.title,
                                style: const TextStyle(
                                  color: kcInk,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${_dateLabel(session.plannedStart)} • ${_clock(session.plannedStart)}–${_clock(session.plannedEnd)}',
                                style: const TextStyle(
                                    color: kcMuted, fontSize: 11),
                              ),
                              if (session.status ==
                                  StudySessionRepository.completed)
                                Text(
                                  'Completed • ${session.durationMinutes ?? 0} min tracked',
                                  style: const TextStyle(
                                      color: kcPrimaryDark, fontSize: 11),
                                )
                              else if (session.status ==
                                  StudySessionRepository.running)
                                const Text(
                                  'In progress',
                                  style: TextStyle(
                                      color: kcPrimaryDark, fontSize: 11),
                                )
                              else if (session.status ==
                                  StudySessionRepository.cancelled)
                                const Text(
                                  'Cancelled',
                                  style:
                                      TextStyle(color: kcMuted, fontSize: 11),
                                ),
                            ],
                          ),
                        ),
                        if (session.status == StudySessionRepository.planned)
                          PopupMenuButton<String>(
                            tooltip: 'Session actions',
                            onSelected: (action) async {
                              if (action == 'start') {
                                await _perform(
                                    context,
                                    () => viewModel
                                        .startStudySession(session.id));
                              } else if (action == 'cancel') {
                                await _perform(
                                    context,
                                    () => viewModel
                                        .cancelStudySession(session.id));
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                  value: 'start', child: Text('Start session')),
                              PopupMenuItem(
                                  value: 'cancel', child: Text('Cancel')),
                            ],
                          )
                        else if (session.status ==
                            StudySessionRepository.running)
                          IconButton(
                            tooltip: 'Complete session',
                            onPressed: () => _perform(
                              context,
                              () => viewModel.completeStudySession(session.id),
                            ),
                            icon: const Icon(Icons.check_circle_outline_rounded,
                                color: kcPrimaryDark),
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
  }
}

Future<void> _perform(
    BuildContext context, Future<void> Function() action) async {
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

Future<void> _showSessionDialog(
  BuildContext context,
  DashboardViewModel viewModel,
  List<Subject> subjects,
) async {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final notesController = TextEditingController();
  int? subjectId;
  var selectedDate = DateUtils.dateOnly(DateTime.now());
  var startTime = const TimeOfDay(hour: 16, minute: 0);
  var endTime = const TimeOfDay(hour: 17, minute: 0);

  try {
    final draft = await showModalBottomSheet<_SessionDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setDialogState) => AppBottomSheet(
          title: const Text('Plan a study session'),
          content: Form(
            key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleController,
                    maxLength: 160,
                    decoration: const InputDecoration(labelText: 'Session title'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a session title'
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
                        child: Text('General study'),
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
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                    if (date != null) {
                      setDialogState(
                        () => selectedDate = DateUtils.dateOnly(date),
                      );
                    }
                    },
                    icon: const Icon(Icons.calendar_today_rounded),
                    label: Text(_dateLabel(selectedDate)),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                          final value = await showTimePicker(
                              context: context, initialTime: startTime);
                          if (value != null) {
                            setDialogState(() => startTime = value);
                          }
                          },
                          child: Text('Start ${startTime.format(context)}'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                          final value = await showTimePicker(
                              context: context, initialTime: endTime);
                          if (value != null) {
                            setDialogState(() => endTime = value);
                          }
                          },
                          child: Text('End ${endTime.format(context)}'),
                        ),
                      ),
                    ],
                  ),
                  TextField(
                    controller: notesController,
                    maxLines: 2,
                  decoration:
                      const InputDecoration(labelText: 'Notes (optional)'),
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
                final start = DateTime(
                  selectedDate.year,
                  selectedDate.month,
                  selectedDate.day,
                  startTime.hour,
                  startTime.minute,
                );
                final end = DateTime(
                  selectedDate.year,
                  selectedDate.month,
                  selectedDate.day,
                  endTime.hour,
                  endTime.minute,
                );
                if (!end.isAfter(start)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content:
                            Text('End time must be later than start time.')),
                  );
                  return;
                }
                Navigator.pop(
                  sheetContext,
                  _SessionDraft(
                    subjectId: subjectId,
                    title: titleController.text.trim(),
                    start: start,
                    end: end,
                    notes: notesController.text.trim(),
                  ),
                );
              },
              child: const Text('Save session'),
            ),
          ],
        ),
      ),
    );

    if (draft != null) {
      await viewModel.scheduleStudySession(
        subjectId: draft.subjectId,
        title: draft.title,
        plannedStart: draft.start,
        plannedEnd: draft.end,
        notes: draft.notes.isEmpty ? null : draft.notes,
      );
    }
  } finally {
    titleController.dispose();
    notesController.dispose();
  }
}

class _SessionDraft {
  const _SessionDraft({
    required this.subjectId,
    required this.title,
    required this.start,
    required this.end,
    required this.notes,
  });

  final int? subjectId;
  final String title;
  final DateTime start;
  final DateTime end;
  final String notes;
}

String _dateLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

String _clock(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${date.hour < 12 ? 'AM' : 'PM'}';
}
