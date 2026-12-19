import '../../domain/entities/contact.dart';
import '../../domain/repositories/contact_repository.dart';
import '../datasources/contact_local_data_source.dart';
import '../datasources/contact_remote_data_source.dart';
import '../models/contact_model.dart';

class ContactRepositoryImpl implements ContactRepository {
  final ContactRemoteDataSource remoteDataSource;
  final ContactLocalDataSource localDataSource;

  ContactRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<Contact>> getContacts({int skip = 0, int limit = 20}) async {
    try {
      final remoteContacts = await remoteDataSource.getContacts(
        skip: skip,
        limit: limit,
      );

      for (final contact in remoteContacts) {
        await localDataSource.saveRemoteContact(contact);
      }

      return localDataSource.getContacts();
    } catch (error) {
      return localDataSource.getContacts();
    }
  }

  @override
  Future<Contact?> getContactById(int id) async {
    final contacts = await localDataSource.getContacts();

    for (final contact in contacts) {
      if (contact.id == id) {
        return contact;
      }
    }

    return null;
  }

  @override
  Future<void> saveContact(Contact contact) async {
    final model = ContactModel(
      id: contact.id,
      firstName: contact.firstName,
      lastName: contact.lastName,
      email: contact.email,
      phone: contact.phone,
      image: contact.image,
    );

    await localDataSource.saveContact(model);
  }

  @override
  Future<void> updateContact(Contact contact) async {
    final model = ContactModel(
      id: contact.id,
      firstName: contact.firstName,
      lastName: contact.lastName,
      email: contact.email,
      phone: contact.phone,
      image: contact.image,
    );

    await localDataSource.updateContact(model);
  }

  @override
  Future<void> deleteContact(int id) async {
    await localDataSource.deleteContact(id);
  }

  @override
  Future<List<Contact>> searchContacts(String query) {
    return localDataSource.searchContacts(query);
  }
}
