import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/data/local/database/local_database.dart';
import 'package:study_planner/data/repositories/exam_repository.dart';
import 'package:study_planner/data/repositories/subject_repository.dart';

void main() {
  late LocalDatabase database;
  late ExamRepository repository;

  setUp(() async {
    database = LocalDatabase.forTesting(NativeDatabase.memory());
    repository = ExamRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('creates an exam with normalized title and details', () async {
    final examAt = DateTime(2026, 12, 15, 9, 30);
    final id = await repository.create(
      title: '  Physics final  ',
      examAt: examAt,
      details: '  Chapters 1–8  ',
    );

    final exam = (await repository.watchAll().first).single;
    expect(exam.id, id);
    expect(exam.title, 'Physics final');
    expect(exam.examAt, examAt);
    expect(exam.details, 'Chapters 1–8');
  });

  test('orders exams by scheduled date and supports editing and deletion',
      () async {
    await repository.create(
      title: 'Later exam',
      examAt: DateTime(2026, 12, 20),
    );
    await repository.create(
      title: 'Earlier exam',
      examAt: DateTime(2026, 12, 10),
    );
    var exams = await repository.watchAll().first;
    expect(exams.first.title, 'Earlier exam');

    final earlier = exams.first;
    final updatedAt = DateTime(2026, 12, 11, 11);
    await repository.update(
      exam: earlier,
      title: 'Updated exam',
      examAt: updatedAt,
      details: 'Bring calculator',
    );
    exams = await repository.watchAll().first;
    expect(exams.first.title, 'Updated exam');
    expect(exams.first.examAt, updatedAt);
    expect(exams.first.details, 'Bring calculator');

    expect(await repository.delete(exams.first.id), 1);
    expect((await repository.watchAll().first).length, 1);
  });

  test('keeps optional subject links and clears them on subject deletion',
      () async {
    final subjectRepository = SubjectRepository(database);
    final subjectId = await subjectRepository.create(name: 'Chemistry');
    await repository.create(
      subjectId: subjectId,
      title: 'Chemistry quiz',
      examAt: DateTime(2026, 12, 12),
    );

    expect((await repository.watchAll().first).single.subjectId, subjectId);
    await subjectRepository.delete(subjectId);
    expect((await repository.watchAll().first).single.subjectId, isNull);
  });

  test('rejects empty and overlong exam titles', () async {
    await expectLater(
      repository.create(title: ' ', examAt: DateTime(2026, 12, 15)),
      throwsArgumentError,
    );
    await expectLater(
      repository.create(
        title: List.filled(181, 'x').join(),
        examAt: DateTime(2026, 12, 15),
      ),
      throwsArgumentError,
    );
  });
}
