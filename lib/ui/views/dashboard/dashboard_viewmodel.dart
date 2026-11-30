import 'package:drift/drift.dart' show Value;
import 'package:stacked/stacked.dart';

import '../../../data/local/database/local_database.dart';
import '../../../data/repositories/subject_repository.dart';

class DashboardViewModel extends BaseViewModel {
  DashboardViewModel(this._subjectRepository);

  final SubjectRepository _subjectRepository;

  String get greeting => 'Ready for a focused day?';

  late final Stream<List<Subject>> subjects =
      _subjectRepository.watchActive();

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
}
