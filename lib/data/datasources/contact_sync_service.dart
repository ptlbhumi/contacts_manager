import '../../core/database/contacts_dao.dart';
import '../models/contact_model.dart';
import 'contact_remote_data_source.dart';

class ContactSyncService {
  final ContactsDao dao;
  final ContactRemoteDataSource remoteDataSource;
  final List<Duration> retryDelays;

  ContactSyncService({
    required this.dao,
    required this.remoteDataSource,
    this.retryDelays = const [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
      Duration(seconds: 8),
      Duration(seconds: 16),
    ],
  });

  Future<void> syncPendingContacts() async {
    final pendingContacts = await dao.getPendingContacts();

    for (final contact in pendingContacts) {
      var synced = false;

      for (var attempt = 0; attempt < retryDelays.length; attempt++) {
        try {
          if (contact.isDeleted && contact.remoteId == null) {
            await dao.deleteContact(contact.id);
            synced = true;
            break;
          }

          if (contact.isDeleted && contact.remoteId != null) {
            await remoteDataSource.deleteContact(contact.remoteId!);
            await dao.deleteContact(contact.id);
            synced = true;
            break;
          }

          final model = ContactModel(
            id: contact.remoteId ?? contact.id,
            firstName: contact.firstName,
            lastName: contact.lastName,
            email: contact.email,
            phone: contact.phone,
            image: contact.image,
          );

          if (contact.remoteId == null) {
            final remoteId = await remoteDataSource.createContact(model);

            await dao.markAsSynced(contact.id, remoteId);
          } else {
            await remoteDataSource.updateContact(model);

            await dao.markAsSynced(contact.id, contact.remoteId!);
          }

          synced = true;
          break;
        } catch (error) {
          if (attempt == retryDelays.length - 1) {
            await dao.markAsFailed(contact.id);
          } else {
            await Future.delayed(retryDelays[attempt]);
          }
        }
      }

      if (!synced) {

        continue;
      }
    }
  }
}
