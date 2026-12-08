import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/app_database.dart';
import 'health_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(databaseProvider)),
);

final profileProvider = StreamProvider<UserProfile?>(
  (ref) => ref.watch(profileRepositoryProvider).watch(),
);

class ProfileRepository {
  ProfileRepository(this._db);
  final AppDatabase _db;

  Stream<UserProfile?> watch() =>
      (_db.select(_db.userProfiles)..where((p) => p.id.equals(1)))
          .watchSingleOrNull();

  Future<void> save({
    int? age,
    String? sex,
    double? heightCm,
    String? goal,
  }) {
    return _db.into(_db.userProfiles).insertOnConflictUpdate(
          UserProfilesCompanion(
            id: const Value(1),
            age: Value(age),
            sex: Value(sex),
            heightCm: Value(heightCm),
            goal: Value(goal),
          ),
        );
  }
}
