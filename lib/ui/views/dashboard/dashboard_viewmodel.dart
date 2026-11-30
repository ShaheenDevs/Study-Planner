import 'package:drift/drift.dart' show Value;
import 'package:stacked/stacked.dart';

import '../../../data/local/database/local_database.dart';
import '../../../data/repositories/subject_repository.dart';
import '../../../data/repositories/timetable_repository.dart';

class DashboardViewModel extends BaseViewModel {
  DashboardViewModel(this._subjectRepository, this._timetableRepository);

  final SubjectRepository _subjectRepository;
  final TimetableRepository _timetableRepository;

  String get greeting => 'Ready for a focused day?';

  late final Stream<List<Subject>> subjects =
      _subjectRepository.watchActive();

  int selectedWeekday = DateTime.now().weekday;

  Stream<List<TimetableEntry>> timetableFor(int weekday) =>
      _timetableRepository.watchForWeekday(weekday);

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
}
