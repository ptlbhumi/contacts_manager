import 'package:drift/drift.dart';

import 'app_database.dart';
import 'contacts_table.dart';

part 'contacts_dao.g.dart';

@DriftAccessor(tables: [Contacts])
class ContactsDao extends DatabaseAccessor<AppDatabase>
    with _$ContactsDaoMixin {
  ContactsDao(super.db);

  Future<List<Contact>> getAllContacts() {
    return select(contacts).get();
  }

  Future<Contact?> getContactByRemoteId(int remoteId) {
    return (select(
      contacts,
    )..where((table) => table.remoteId.equals(remoteId))).getSingleOrNull();
  }

  Future<void> insertContact(ContactsCompanion contact) {
    return into(contacts).insert(contact);
  }

  Future<bool> updateContact(int id, ContactsCompanion contact) {
    return (update(contacts)..where((table) => table.id.equals(id)))
        .write(contact)
        .then((rowsUpdated) => rowsUpdated > 0);
  }

  Future<int> deleteContact(int id) {
    return (delete(contacts)..where((table) => table.id.equals(id))).go();
  }

  Future<List<Contact>> searchContacts(String query) {
    final search = '%${query.toLowerCase()}%';

    return (select(contacts)..where(
          (table) =>
              table.isDeleted.equals(false) &
              (table.firstName.lower().like(search) |
                  table.lastName.lower().like(search) |
                  table.email.lower().like(search)),
        ))
        .get();
  }

  Future<List<Contact>> getPendingContacts() {
    return (select(
      contacts,
    )..where((table) => table.syncStatus.isIn(['pending', 'failed']))).get();
  }

  Future<void> markAsSynced(int id, int remoteId) async {
    await updateContact(
      id,
      ContactsCompanion(
        remoteId: Value(remoteId),
        syncStatus: const Value('synced'),
      ),
    );
  }

  Future<void> markAsFailed(int id) async {
    await updateContact(
      id,
      const ContactsCompanion(syncStatus: Value('failed')),
    );
  }
}
