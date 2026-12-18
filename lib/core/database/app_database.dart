
import 'dart:io';
import 'contacts_dao.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'contacts_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Contacts],
  daos: [ContactsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationDocumentsDirectory();

    final file = File(
      p.join(directory.path, 'contacts_manager.sqlite'),
    );

    return NativeDatabase.createInBackground(file);
  });
}