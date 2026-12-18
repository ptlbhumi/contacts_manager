
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';
import 'contacts_dao.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();

  ref.onDispose(database.close);

  return database;
});

final contactsDaoProvider = Provider<ContactsDao>((ref) {
  final database = ref.watch(appDatabaseProvider);

  return ContactsDao(database);
});
