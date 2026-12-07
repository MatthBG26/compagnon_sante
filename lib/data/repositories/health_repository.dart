import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/measurement_type.dart';
import '../db/app_database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final healthRepositoryProvider = Provider<HealthRepository>(
  (ref) => HealthRepository(ref.watch(databaseProvider)),
);

class HealthRepository {
  HealthRepository(this._db);
  final AppDatabase _db;

  Future<int> add(
    MeasurementType type,
    double value, {
    double? value2,
    DateTime? date,
    String? note,
  }) {
    return _db.into(_db.measurements).insert(
          MeasurementsCompanion.insert(
            type: type.name,
            value: value,
            value2: Value(value2),
            date: date ?? DateTime.now(),
            note: Value(note),
          ),
        );
  }

  Stream<List<Measurement>> watchByType(MeasurementType type) {
    return (_db.select(_db.measurements)
          ..where((m) => m.type.equals(type.name))
          ..orderBy([(m) => OrderingTerm.desc(m.date)]))
        .watch();
  }

  Future<int> delete(int id) =>
      (_db.delete(_db.measurements)..where((m) => m.id.equals(id))).go();
}
