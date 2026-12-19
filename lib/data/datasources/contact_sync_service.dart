import '../../core/database/contacts_dao.dart';
import '../models/contact_model.dart';
import 'contact_remote_data_source.dart';

class ContactSyncService {
  final ContactsDao dao;
  final ContactRemoteDataSource remoteDataSource;

  ContactSyncService({required this.dao, required this.remoteDataSource});

  Future<void> syncPendingContacts() async {
    final pendingContacts = await dao.getPendingContacts();

    for (final contact in pendingContacts) {
      try {
        // If the contact was deleted before it was uploaded,
        // remove it locally without sending it to the server.
        if (contact.isDeleted && contact.remoteId == null) {
          await dao.deleteContact(contact.id);
          continue;
        }

        // Delete an existing server contact.
        if (contact.isDeleted && contact.remoteId != null) {
          await remoteDataSource.deleteContact(contact.remoteId!);
          await dao.deleteContact(contact.id);
          continue;
        }

        final model = ContactModel(
          id: contact.remoteId ?? contact.id,
          firstName: contact.firstName,
          lastName: contact.lastName,
          email: contact.email,
          phone: contact.phone,
          image: contact.image,
        );

        // Create a new server contact.
        if (contact.remoteId == null) {
          final remoteId = await remoteDataSource.createContact(model);

          await dao.markAsSynced(contact.id, remoteId);
        } else {
          // Update an existing server contact.
          await remoteDataSource.updateContact(model);

          await dao.markAsSynced(contact.id, contact.remoteId!);
        }
      } catch (error) {
        await dao.markAsFailed(contact.id);
      }
    }
  }
}
