import 'package:drift/drift.dart' show Value;
import 'package:stacked/stacked.dart';

import '../../../data/local/database/local_database.dart';
import '../../../data/repositories/subject_repository.dart';
import '../../../data/repositories/timetable_repository.dart';
import '../../../data/repositories/study_session_repository.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../data/repositories/exam_repository.dart';
import '../../../data/repositories/note_repository.dart';
import '../../../data/repositories/reminder_repository.dart';
import '../../../data/repositories/study_progress_repository.dart';
import '../../../services/local_notification_service.dart';

class DashboardViewModel extends BaseViewModel {
  DashboardViewModel(this._subjectRepository, this._timetableRepository, this._studySessionRepository, this._taskRepository, this._examRepository, this._noteRepository, this._reminderRepository, this._notificationService, this._studyProgressRepository);

  final SubjectRepository _subjectRepository;
  final TimetableRepository _timetableRepository;
  final StudySessionRepository _studySessionRepository;
  final TaskRepository _taskRepository;
  final ExamRepository _examRepository;
  final NoteRepository _noteRepository;
  final ReminderRepository _reminderRepository;
  final LocalNotificationService _notificationService;
  final StudyProgressRepository _studyProgressRepository;

  String get greeting => 'Ready for a focused day?';

  late final Stream<List<Subject>> subjects =
      _subjectRepository.watchActive();

  int selectedWeekday = DateTime.now().weekday;

  Stream<List<TimetableEntry>> timetableFor(int weekday) =>
      _timetableRepository.watchForWeekday(weekday);

  late final Stream<List<StudySession>> studySessions =
      _studySessionRepository.watchAll();

  late final Stream<List<Task>> tasks = _taskRepository.watchAll();

  late final Stream<List<Exam>> exams = _examRepository.watchAll();

  late final Stream<List<Note>> notes = _noteRepository.watchAll();

  late final Stream<List<Reminder>> reminders = _reminderRepository.watchAll();

  late final Stream<StudyProgressSnapshot> studyProgress =
      _studyProgressRepository.watchProgress();

  void selectWeekday(int weekday) {
    selectedWeekday = weekday;
    notifyListeners();
  }

  Future<void> addSubject(String name, {String? description}) async {
    await runBusyFuture(
      _subjectRepository.create(name: name, description: description),
    );
  }

  Future<void> updateSubject(
    Subject subject,
    String name, {
    String? description,
  }) async {
    await runBusyFuture(
      _subjectRepository.update(
        subject.copyWith(name: name, description: Value(description)),
      ),
    );
  }

  Future<void> archiveSubject(int subjectId) async {
    await runBusyFuture(_subjectRepository.archive(subjectId));
  }

  Future<void> addTimetableEntry({
    required int subjectId,
    required int weekday,
    required int startMinutes,
    required int endMinutes,
    String? label,
    String? location,
  }) async {
    await runBusyFuture(
      _timetableRepository.create(
        subjectId: subjectId,
        weekday: weekday,
        startMinutes: startMinutes,
        endMinutes: endMinutes,
        label: label,
        location: location,
      ),
    );
  }

  Future<void> updateTimetableEntry({
    required TimetableEntry entry,
    required int subjectId,
    required int weekday,
    required int startMinutes,
    required int endMinutes,
    String? label,
    String? location,
  }) async {
    await runBusyFuture(
      _timetableRepository.update(
        entry: entry,
        subjectId: subjectId,
        weekday: weekday,
        startMinutes: startMinutes,
        endMinutes: endMinutes,
        label: label,
        location: location,
      ),
    );
  }

  Future<void> deleteTimetableEntry(int entryId) async {
    await runBusyFuture(_timetableRepository.delete(entryId));
  }

  Future<void> scheduleStudySession({
    int? subjectId,
    required String title,
    required DateTime plannedStart,
    required DateTime plannedEnd,
    String? notes,
  }) async {
    await runBusyFuture(_studySessionRepository.schedule(
      subjectId: subjectId,
      title: title,
      plannedStart: plannedStart,
      plannedEnd: plannedEnd,
      notes: notes,
    ));
  }

  Future<void> startStudySession(int sessionId) async {
    await runBusyFuture(_studySessionRepository.start(sessionId));
  }

  Future<void> completeStudySession(int sessionId) async {
    await runBusyFuture(_studySessionRepository.complete(sessionId));
  }

  Future<void> cancelStudySession(int sessionId) async {
    await runBusyFuture(_studySessionRepository.cancel(sessionId));
  }

  Future<void> createTask({
    int? subjectId,
    required String title,
    String? description,
    DateTime? dueAt,
    int priority = 1,
  }) async {
    await runBusyFuture(_taskRepository.create(
      subjectId: subjectId,
      title: title,
      description: description,
      dueAt: dueAt,
      priority: priority,
    ));
  }

  Future<void> updateTask({
    required Task task,
    int? subjectId,
    required String title,
    String? description,
    DateTime? dueAt,
    required int priority,
  }) async {
    await runBusyFuture(_taskRepository.update(
      task: task,
      subjectId: subjectId,
      title: title,
      description: description,
      dueAt: dueAt,
      priority: priority,
    ));
  }

  Future<void> setTaskCompleted(int taskId, {required bool completed}) async {
    await runBusyFuture(
      _taskRepository.setCompleted(taskId, completed: completed),
    );
  }

  Future<void> deleteTask(int taskId) async {
    await runBusyFuture(_removeTargetReminders('task', taskId));
    await runBusyFuture(_taskRepository.delete(taskId));
  }

  Future<void> createExam({
    int? subjectId,
    required String title,
    required DateTime examAt,
    String? details,
  }) async {
    await runBusyFuture(_examRepository.create(
      subjectId: subjectId,
      title: title,
      examAt: examAt,
      details: details,
    ));
  }

  Future<void> updateExam({
    required Exam exam,
    int? subjectId,
    required String title,
    required DateTime examAt,
    String? details,
  }) async {
    await runBusyFuture(_examRepository.update(
      exam: exam,
      subjectId: subjectId,
      title: title,
      examAt: examAt,
      details: details,
    ));
  }

  Future<void> deleteExam(int examId) async {
    await runBusyFuture(_removeTargetReminders('exam', examId));
    await runBusyFuture(_examRepository.delete(examId));
  }

  Future<void> createNote({
    int? subjectId,
    required String title,
    required String content,
  }) async {
    await runBusyFuture(_noteRepository.create(
      subjectId: subjectId,
      title: title,
      content: content,
    ));
  }

  Future<void> updateNote({
    required Note note,
    int? subjectId,
    required String title,
    required String content,
  }) async {
    await runBusyFuture(_noteRepository.update(
      note: note,
      subjectId: subjectId,
      title: title,
      content: content,
    ));
  }

  Future<void> deleteNote(int noteId) async {
    await runBusyFuture(_noteRepository.delete(noteId));
  }

  Future<void> createReminder({
    required String targetType,
    required int targetId,
    int? subjectId,
    required String targetTitle,
    required DateTime scheduledAt,
    String repeatRule = 'none',
  }) async {
    final reminderId = await runBusyFuture(_reminderRepository.create(
      targetType: targetType,
      targetId: targetId,
      subjectId: subjectId,
      scheduledAt: scheduledAt,
      repeatRule: repeatRule,
    ));
    try {
      await runBusyFuture(_notificationService.schedule(
        id: reminderId,
        targetTitle: targetTitle,
        scheduledAt: scheduledAt,
        repeatRule: repeatRule == 'none' ? null : repeatRule,
      ));
    } catch (_) {
      await _reminderRepository.delete(reminderId);
      rethrow;
    }
  }

  Future<void> deleteReminder(int reminderId) async {
    await runBusyFuture(_notificationService.cancel(reminderId));
    await runBusyFuture(_reminderRepository.delete(reminderId));
  }

  Future<void> _removeTargetReminders(String targetType, int targetId) async {
    final matching = (await _reminderRepository.watchAll().first)
        .where((reminder) =>
            reminder.targetType == targetType && reminder.targetId == targetId)
        .toList();
    for (final reminder in matching) {
      await _notificationService.cancel(reminder.id);
    }
    await _reminderRepository.deleteForTarget(targetType, targetId);
  }
}
