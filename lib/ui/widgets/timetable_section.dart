import 'package:flutter/material.dart';

import '../../data/local/database/local_database.dart';
import '../../data/repositories/timetable_repository.dart';
import '../common/app_colors.dart';
import '../common/app_bottom_sheet.dart';
import 'common/glass_surface.dart';
import '../views/dashboard/dashboard_viewmodel.dart';

class TimetableSection extends StatelessWidget {
  const TimetableSection({required this.viewModel, super.key});

  final DashboardViewModel viewModel;

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Weekly timetable',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            FilledButton.icon(
              onPressed: () async {
                final subjects = await viewModel.subjects.first;
                if (subjects.isNotEmpty && context.mounted) {
                  await _showEntryDialog(context, viewModel, subjects);
                }
              },
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add session'),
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
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: List.generate(_weekdays.length, (index) {
            final weekday = index + 1;
            return ChoiceChip(
              label: Text(_weekdays[index]),
              selected: viewModel.selectedWeekday == weekday,
              onSelected: (_) => viewModel.selectWeekday(weekday),
              selectedColor: kcLavender,
              labelStyle: TextStyle(
                color: viewModel.selectedWeekday == weekday
                    ? kcPrimaryDark
                    : kcInk,
                fontWeight: FontWeight.w700,
              ),
              side: BorderSide.none,
            );
          }),
        ),
        const SizedBox(height: 12),
        StreamBuilder<List<Subject>>(
          stream: viewModel.subjects,
          builder: (context, subjectSnapshot) {
            if (subjectSnapshot.hasError) {
              return const GlassSurface(
                child: Text('Could not load subjects for the timetable.'),
              );
            }
            if (!subjectSnapshot.hasData) {
              return const GlassSurface(
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final subjects = subjectSnapshot.data!;
            if (subjects.isEmpty) {
              return const GlassSurface(
                child: Text(
                  'Add a subject first, then you can place it in your weekly timetable.',
                  style: TextStyle(color: kcMuted, height: 1.4),
                ),
              );
            }
            return StreamBuilder<List<TimetableEntry>>(
              stream: viewModel.timetableFor(viewModel.selectedWeekday),
              builder: (context, entrySnapshot) {
                if (entrySnapshot.hasError) {
                  return const GlassSurface(
                    child: Text('Could not load this day\'s timetable.'),
                  );
                }
                if (!entrySnapshot.hasData) {
                  return const GlassSurface(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final entries = entrySnapshot.data!;
                if (entries.isEmpty) {
                  return const GlassSurface(
                    child: Row(
                      children: [
                        Icon(Icons.event_available_rounded,
                            color: kcPrimaryDark, size: 24),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Nothing planned for this day yet. Add a study period to build your weekly routine.',
                            style: TextStyle(color: kcInk, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                final subjectsById = {
                  for (final subject in subjects) subject.id: subject,
                };
                return Column(
                  children: [
                    for (final entry in entries) ...[
                      GlassSurface(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        child: Row(
                          children: [
                            Container(
                              width: 68,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 8),
                              decoration: BoxDecoration(
                                color: kcLavender,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    _formatMinutes(entry.startMinutes),
                                    style: const TextStyle(
                                      color: kcPrimaryDark,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 3),
                                    child: Divider(height: 1),
                                  ),
                                  Text(
                                    _formatMinutes(entry.endMinutes),
                                    style: const TextStyle(
                                      color: kcMuted,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    subjectsById[entry.subjectId]?.name ??
                                        'Archived subject',
                                    style: const TextStyle(
                                      color: kcInk,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  if ((entry.label ?? '').isNotEmpty)
                                    Text(
                                      entry.label!,
                                      style: const TextStyle(
                                          color: kcMuted, fontSize: 12),
                                    ),
                                  if ((entry.location ?? '').isNotEmpty)
                                    Text(
                                      entry.location!,
                                      style: const TextStyle(
                                          color: kcMuted, fontSize: 11),
                                    ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              tooltip: 'Timetable actions',
                              onSelected: (action) async {
                                if (action == 'edit') {
                                  await _showEntryDialog(
                                    context,
                                    viewModel,
                                    subjects,
                                    entry: entry,
                                  );
                                } else if (action == 'delete') {
                                  final confirmed =
                                      await showModalBottomSheet<bool>(
                                    context: context,
                                    isScrollControlled: true,
                                    useSafeArea: true,
                                    builder: (sheetContext) => AppBottomSheet(
                                      title: const Text('Remove study period?'),
                                      content: const Text(
                                        'This will remove the period from your weekly timetable.',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(
                                              sheetContext, false),
                                          child: const Text('Cancel'),
                                        ),
                                        FilledButton(
                                          onPressed: () =>
                                              Navigator.pop(sheetContext, true),
                                          child: const Text('Remove'),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirmed == true) {
                                    await viewModel
                                        .deleteTimetableEntry(entry.id);
                                  }
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                    value: 'edit', child: Text('Edit')),
                                PopupMenuItem(
                                    value: 'delete', child: Text('Remove')),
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
            );
          },
        ),
      ],
    );
  }
}

Future<void> _showEntryDialog(
  BuildContext context,
  DashboardViewModel viewModel,
  List<Subject> subjects, {
  TimetableEntry? entry,
}) async {
  final formKey = GlobalKey<FormState>();
  int? subjectId = entry?.subjectId ?? subjects.first.id;
  var weekday = entry?.weekday ?? viewModel.selectedWeekday;
  var startMinutes = entry?.startMinutes ?? 9 * 60;
  var endMinutes = entry?.endMinutes ?? 10 * 60;
  var timeError = false;
  final labelController = TextEditingController(text: entry?.label ?? '');
  final locationController = TextEditingController(text: entry?.location ?? '');

  try {
    final draft = await showModalBottomSheet<_TimetableDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setDialogState) => AppBottomSheet(
          title: Text(entry == null ? 'Add study period' : 'Edit study period'),
          content: Form(
            key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: subjectId,
                    isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Subject'),
                    items: [
                      for (final subject in subjects)
                        DropdownMenuItem(
                          value: subject.id,
                        child:
                            Text(subject.name, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                  onChanged: (value) => setDialogState(() => subjectId = value),
                    validator: (value) =>
                        value == null ? 'Choose a subject' : null,
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<int>(
                    initialValue: weekday,
                    decoration: const InputDecoration(labelText: 'Day'),
                    items: const [
                      DropdownMenuItem(value: 1, child: Text('Monday')),
                      DropdownMenuItem(value: 2, child: Text('Tuesday')),
                      DropdownMenuItem(value: 3, child: Text('Wednesday')),
                      DropdownMenuItem(value: 4, child: Text('Thursday')),
                      DropdownMenuItem(value: 5, child: Text('Friday')),
                      DropdownMenuItem(value: 6, child: Text('Saturday')),
                      DropdownMenuItem(value: 7, child: Text('Sunday')),
                    ],
                    onChanged: (value) =>
                        setDialogState(() => weekday = value ?? weekday),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final selected = await showTimePicker(
                              context: context,
                              initialTime: _timeOfDay(startMinutes),
                            );
                            if (selected != null) {
                              setDialogState(() {
                                startMinutes =
                                    selected.hour * 60 + selected.minute;
                                timeError = false;
                              });
                            }
                          },
                          child: Text('Start\n${_formatMinutes(startMinutes)}',
                              textAlign: TextAlign.center),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final selected = await showTimePicker(
                              context: context,
                              initialTime: _timeOfDay(endMinutes),
                            );
                            if (selected != null) {
                              setDialogState(() {
                              endMinutes = selected.hour * 60 + selected.minute;
                                timeError = false;
                              });
                            }
                          },
                          child: Text('End\n${_formatMinutes(endMinutes)}',
                              textAlign: TextAlign.center),
                        ),
                      ),
                    ],
                  ),
                  if (timeError)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text(
                        'End time must be later than start time.',
                        style: TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: labelController,
                    maxLength: 100,
                    decoration: const InputDecoration(
                      labelText: 'Label (optional)',
                      hintText: 'e.g. Chapter review',
                    ),
                  ),
                  TextField(
                    controller: locationController,
                    maxLength: 100,
                    decoration: const InputDecoration(
                      labelText: 'Location (optional)',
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
                if (endMinutes <= startMinutes) {
                  setDialogState(() => timeError = true);
                  return;
                }
                Navigator.pop(
                  sheetContext,
                  _TimetableDraft(
                    subjectId: subjectId!,
                    weekday: weekday,
                    startMinutes: startMinutes,
                    endMinutes: endMinutes,
                    label: labelController.text.trim(),
                    location: locationController.text.trim(),
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (draft == null) return;
    try {
      if (entry == null) {
        await viewModel.addTimetableEntry(
          subjectId: draft.subjectId,
          weekday: draft.weekday,
          startMinutes: draft.startMinutes,
          endMinutes: draft.endMinutes,
          label: draft.label.isEmpty ? null : draft.label,
          location: draft.location.isEmpty ? null : draft.location,
        );
      } else {
        await viewModel.updateTimetableEntry(
          entry: entry,
          subjectId: draft.subjectId,
          weekday: draft.weekday,
          startMinutes: draft.startMinutes,
          endMinutes: draft.endMinutes,
          label: draft.label.isEmpty ? null : draft.label,
          location: draft.location.isEmpty ? null : draft.location,
        );
      }
    } on TimetableConflictException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
    }
  } finally {
    labelController.dispose();
    locationController.dispose();
  }
}

class _TimetableDraft {
  const _TimetableDraft({
    required this.subjectId,
    required this.weekday,
    required this.startMinutes,
    required this.endMinutes,
    required this.label,
    required this.location,
  });

  final int subjectId;
  final int weekday;
  final int startMinutes;
  final int endMinutes;
  final String label;
  final String location;
}

TimeOfDay _timeOfDay(int minutes) =>
    TimeOfDay(hour: (minutes ~/ 60) % 24, minute: minutes % 60);

String _formatMinutes(int minutes) {
  final hour = (minutes ~/ 60) % 24;
  final minute = minutes % 60;
  final suffix = hour < 12 ? 'AM' : 'PM';
  final displayHour = hour % 12 == 0 ? 12 : hour % 12;
  return '$displayHour:${minute.toString().padLeft(2, '0')} $suffix';
}
