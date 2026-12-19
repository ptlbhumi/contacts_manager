import 'package:drift/drift.dart';

import '../../core/database/contacts_dao.dart';
import '../models/contact_model.dart';
import '../../core/database/app_database.dart';

class ContactLocalDataSource {
  final ContactsDao dao;

  ContactLocalDataSource(this.dao);

  Future<List<ContactModel>> getContacts() async {
    final contacts = await dao.getAllContacts();

    return contacts
        .where((contact) => !contact.isDeleted)
        .map(
          (contact) => ContactModel(
            id: contact.remoteId ?? contact.id,
            firstName: contact.firstName,
            lastName: contact.lastName,
            email: contact.email,
            phone: contact.phone,
            image: contact.image,
          ),
        )
        .toList();
  }

  Future<void> saveContact(ContactModel contact) {
    return dao.insertContact(
      ContactsCompanion.insert(
        firstName: contact.firstName,
        lastName: contact.lastName,
        email: contact.email,
        phone: contact.phone,
        image: Value(contact.image),
        syncStatus: const Value('pending'),
      ),
    );
  }

  Future<void> saveRemoteContact(ContactModel contact) async {
    final existingContact = await dao.getContactByRemoteId(contact.id);

    if (existingContact != null && existingContact.syncStatus != 'synced') {
      return;
    }

    final companion = ContactsCompanion(
      remoteId: Value(contact.id),
      firstName: Value(contact.firstName),
      lastName: Value(contact.lastName),
      email: Value(contact.email),
      phone: Value(contact.phone),
      image: Value(contact.image),
      syncStatus: const Value('synced'),
      isDeleted: const Value(false),
      updatedAt: Value(DateTime.now()),
    );

    if (existingContact != null) {
      await dao.updateContact(existingContact.id, companion);
    } else {
      await dao.insertContact(companion);
    }
  }

  Future<void> updateContact(ContactModel contact) async {
    final contacts = await dao.getAllContacts();

    final existingContact = contacts.firstWhere(
      (item) =>
          item.remoteId == contact.id ||
          (item.remoteId == null && item.id == contact.id),
    );

    await dao.updateContact(
      existingContact.id,
      ContactsCompanion(
        firstName: Value(contact.firstName),
        lastName: Value(contact.lastName),
        email: Value(contact.email),
        phone: Value(contact.phone),
        image: Value(contact.image),
        syncStatus: const Value('pending'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteContact(int id) async {
    final contacts = await dao.getAllContacts();

    final contact = contacts.firstWhere(
      (item) => item.id == id || item.remoteId == id,
    );

    await dao.updateContact(
      contact.id,
      ContactsCompanion(
        isDeleted: const Value(true),
        syncStatus: const Value('pending'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<List<ContactModel>> searchContacts(String query) async {
    final results = await dao.searchContacts(query);

    return results.map((contact) {
      return ContactModel(
        id: contact.remoteId ?? contact.id,
        firstName: contact.firstName,
        lastName: contact.lastName,
        email: contact.email,
        phone: contact.phone,
        image: contact.image,
      );
    }).toList();
  }
}
