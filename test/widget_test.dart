import 'package:flutter_test/flutter_test.dart';
import 'package:contacts_manager/main.dart';

void main() {
  testWidgets('Contacts Manager app starts', (tester) async {
    await tester.pumpWidget(
      const ContactsManagerApp(),
    );

    expect(find.text('Contacts Manager'), findsOneWidget);
    expect(find.text('Welcome to Contacts Manager!'), findsOneWidget);
  });
}