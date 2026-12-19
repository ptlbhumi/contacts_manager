import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:contacts_manager/data/repositories/contact_repository_impl.dart';
import 'package:contacts_manager/data/datasources/contact_local_data_source.dart';
import 'package:contacts_manager/data/datasources/contact_remote_data_source.dart';
import 'package:contacts_manager/data/models/contact_model.dart';

class MockLocalDataSource extends Mock implements ContactLocalDataSource {}

class MockRemoteDataSource extends Mock implements ContactRemoteDataSource {}

void main() {
  late MockLocalDataSource local;
  late MockRemoteDataSource remote;
  late ContactRepositoryImpl repository;

  final contact = ContactModel(
    id: 1,
    firstName: 'John',
    lastName: 'Smith',
    email: 'john@example.com',
    phone: '1234567890',
    image: '',
  );

  setUp(() {
    local = MockLocalDataSource();
    remote = MockRemoteDataSource();

    repository = ContactRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: local,
    );
  });

  test('loads contacts from remote and saves them locally', () async {
    when(
      () => remote.getContacts(skip: 0, limit: 20),
    ).thenAnswer((_) async => [contact]);

    when(() => local.saveRemoteContact(contact)).thenAnswer((_) async {});

    when(() => local.getContacts()).thenAnswer((_) async => [contact]);

    final result = await repository.getContacts();

    expect(result.length, 1);
    expect(result.first.fullName, 'John Smith');

    verify(() => local.saveRemoteContact(contact)).called(1);
  });

  test('loads locally saved contacts when remote request fails', () async {
    when(
      () => remote.getContacts(skip: 0, limit: 20),
    ).thenThrow(Exception('No internet'));

    when(() => local.getContacts()).thenAnswer((_) async => [contact]);

    final result = await repository.getContacts();

    expect(result.length, 1);
    expect(result.first.email, 'john@example.com');
  });

  test('searches contacts using local database', () async {
    when(() => local.searchContacts('John')).thenAnswer((_) async => [contact]);

    final result = await repository.searchContacts('John');

    expect(result.length, 1);
    expect(result.first.firstName, 'John');
  });
}
