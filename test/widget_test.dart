import 'package:contacts_manager/data/repositories/contact_repository_providers.dart';
import 'package:contacts_manager/domain/repositories/contact_repository.dart';
import 'package:contacts_manager/presentation/contacts/screens/contacts_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockContactRepository extends Mock implements ContactRepository {}

void main() {
  late MockContactRepository repository;

  setUp(() {
    repository = MockContactRepository();

    when(
      () => repository.getContacts(
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => []);
  });

  testWidgets('Contacts screen displays search and empty state', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [contactRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: ContactsScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Contacts'), findsOneWidget);
    expect(find.text('Search by name or email'), findsOneWidget);
    expect(find.text('No contacts found.'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
