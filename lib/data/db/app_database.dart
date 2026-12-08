import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class Measurements extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => text()();
  RealColumn get value => real()();
  RealColumn get value2 => real().nullable()(); // diastolique
  DateTimeColumn get date => dateTime()();
  TextColumn get note => text().nullable()();
}

/// Une seule ligne (id = 1) : le profil de l'utilisateur.
class UserProfiles extends Table {
  IntColumn get id => integer()();
  IntColumn get age => integer().nullable()();
  TextColumn get sex => text().nullable()(); // 'F' ou 'M'
  RealColumn get heightCm => real().nullable()();
  TextColumn get goal => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Measurements, UserProfiles])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(userProfiles);
          }
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'compagnon_sante.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
