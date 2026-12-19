import '../entities/contact.dart';

abstract class ContactRepository {
  Future<List<Contact>> getContacts({int skip = 0, int limit = 20});

  Future<Contact?> getContactById(int id);

  Future<void> saveContact(Contact contact);

  Future<void> updateContact(Contact contact);

  Future<void> deleteContact(int id);

  Future<List<Contact>> searchContacts(String query);
}
