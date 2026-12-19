
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repositories/contact_repository_providers.dart';

class ContactsScreen extends ConsumerWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts'),
        centerTitle: false,
      ),
      body: FutureBuilder(
        future: ref.read(contactRepositoryProvider).getContacts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load contacts.'),
            );
          }

          final contacts = snapshot.data ?? [];

          if (contacts.isEmpty) {
            return const Center(
              child: Text('No contacts found.'),
            );
          }

          return ListView.builder(
            itemCount: contacts.length,
            itemBuilder: (context, index) {
              final contact = contacts[index];

              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: contact.image.isNotEmpty
                      ? NetworkImage(contact.image)
                      : null,
                  child: contact.image.isEmpty
                      ? Text(contact.firstName[0])
                      : null,
                ),
                title: Text(contact.fullName),
                subtitle: Text(
                  '${contact.email}\n${contact.phone}',
                ),
                isThreeLine: true,
              );
            },
          );
        },
      ),
    );
  }
}
