import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:contacts_manager/data/models/contact_model.dart';
import 'package:contacts_manager/core/database/contacts_dao.dart';
import 'package:contacts_manager/core/database/app_database.dart';
import 'package:contacts_manager/data/datasources/contact_remote_data_source.dart';
import 'package:contacts_manager/data/datasources/contact_sync_service.dart';

class MockContactsDao extends Mock implements ContactsDao {}

class MockRemoteDataSource extends Mock implements ContactRemoteDataSource {}

void main() {
  late MockContactsDao dao;
  late MockRemoteDataSource remote;
  late ContactSyncService service;

  setUpAll(() {
    registerFallbackValue(
      ContactModel(
        id: 0,
        firstName: '',
        lastName: '',
        email: '',
        phone: '',
        image: '',
      ),
    );
  });

  setUp(() {
    dao = MockContactsDao();
    remote = MockRemoteDataSource();

    service = ContactSyncService(dao: dao, remoteDataSource: remote);
  });

  test('successfully syncs a new pending contact', () async {
    final contact = Contact(
      id: 1,
      remoteId: null,
      firstName: 'John',
      lastName: 'Smith',
      email: 'john@example.com',
      phone: '1234567890',
      image: '',
      syncStatus: 'pending',
      isDeleted: false,
      updatedAt: DateTime.now(),
    );

    when(() => dao.getPendingContacts()).thenAnswer((_) async => [contact]);

    when(() => remote.createContact(any())).thenAnswer((_) async => 101);

    when(() => dao.markAsSynced(1, 101)).thenAnswer((_) async {});

    await service.syncPendingContacts();

    verify(() => remote.createContact(any())).called(1);
    verify(() => dao.markAsSynced(1, 101)).called(1);
  });

  test('marks contact as failed when remote sync fails', () async {
    final contact = Contact(
      id: 2,
      remoteId: null,
      firstName: 'Jane',
      lastName: 'Smith',
      email: 'jane@example.com',
      phone: '9876543210',
      image: '',
      syncStatus: 'pending',
      isDeleted: false,
      updatedAt: DateTime.now(),
    );

    when(() => dao.getPendingContacts()).thenAnswer((_) async => [contact]);

    when(
      () => remote.createContact(any()),
    ).thenThrow(Exception('Network error'));

    when(() => dao.markAsFailed(2)).thenAnswer((_) async {});

    await service.syncPendingContacts();

    verify(() => dao.markAsFailed(2)).called(1);
  });
}
