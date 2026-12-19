import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/contact.dart';
import '../../../data/repositories/contact_repository_providers.dart';
import 'add_edit_contact_screen.dart';

class ContactDetailsScreen extends ConsumerWidget {
  final Contact contact;

  const ContactDetailsScreen({super.key, required this.contact});

  Future<void> _editContact(BuildContext context, WidgetRef ref) async {
    final updatedContact = await Navigator.push<Contact>(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditContactScreen(contact: contact),
      ),
    );

    if (updatedContact == null || !context.mounted) return;

    try {
      await ref.read(contactRepositoryProvider).updateContact(updatedContact);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contact updated successfully!')),
      );

      Navigator.pop(context, updatedContact);
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to update contact.')),
      );
    }
  }

  Future<void> _deleteContact(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Contact?'),
        content: Text('Are you sure you want to delete ${contact.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await ref.read(contactRepositoryProvider).deleteContact(contact.id);

      if (!context.mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to delete contact.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Details'),
        actions: [
          IconButton(
            onPressed: () => _editContact(context, ref),
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Contact',
          ),
          IconButton(
            onPressed: () => _deleteContact(context, ref),
            icon: const Icon(Icons.delete),
            tooltip: 'Delete Contact',
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              CircleAvatar(
                radius: 55,
                backgroundImage: contact.image.isNotEmpty
                    ? NetworkImage(contact.image)
                    : null,
                child: contact.image.isEmpty
                    ? Text(
                        contact.firstName.isNotEmpty
                            ? contact.firstName[0]
                            : '?',
                        style: const TextStyle(fontSize: 35),
                      )
                    : null,
              ),
              const SizedBox(height: 20),
              Text(
                contact.fullName,
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              ListTile(
                leading: const Icon(Icons.email),
                title: const Text('Email'),
                subtitle: Text(
                  contact.email.isEmpty ? 'Not available' : contact.email,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.phone),
                title: const Text('Phone'),
                subtitle: Text(
                  contact.phone.isEmpty ? 'Not available' : contact.phone,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
