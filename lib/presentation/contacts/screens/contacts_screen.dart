import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repositories/contact_repository_providers.dart';

class ContactsScreen extends ConsumerStatefulWidget {
  const ContactsScreen({super.key});

  @override
  ConsumerState<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends ConsumerState<ContactsScreen> {
  final ScrollController _scrollController = ScrollController();

  List<dynamic> contacts = [];
  int skip = 0;
  final int limit = 20;

  bool isLoading = false;
  bool hasMore = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    loadContacts();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !isLoading &&
        hasMore) {
      loadContacts();
    }
  }

  Future<void> loadContacts({bool refresh = false}) async {
    if (isLoading) return;

    if (refresh) {
      skip = 0;
      hasMore = true;
      contacts = [];
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await ref
          .read(contactRepositoryProvider)
          .getContacts(skip: skip, limit: limit);

      if (!mounted) return;

      setState(() {
        if (refresh || skip == 0) {
          contacts = result;
        } else {
          final oldLength = contacts.length;
          contacts = result;

          if (contacts.length == oldLength) {
            hasMore = false;
          }
        }

        if (result.length < limit) {
          hasMore = false;
        }

        skip += limit;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Unable to load contacts. Please try again.';
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contacts'), centerTitle: false),
      body: RefreshIndicator(
        onRefresh: () => loadContacts(refresh: true),
        child: errorMessage != null && contacts.isEmpty
            ? ListView(
                children: [
                  const SizedBox(height: 150),
                  Center(child: Text(errorMessage!)),
                  Center(
                    child: TextButton(
                      onPressed: () => loadContacts(refresh: true),
                      child: const Text('Retry'),
                    ),
                  ),
                ],
              )
            : contacts.isEmpty && isLoading
            ? const Center(child: CircularProgressIndicator())
            : contacts.isEmpty
            ? ListView(
                children: const [
                  SizedBox(height: 150),
                  Center(child: Text('No contacts found.')),
                ],
              )
            : ListView.builder(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: contacts.length + (isLoading ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == contacts.length) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final contact = contacts[index];

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: contact.image.isNotEmpty
                          ? NetworkImage(contact.image)
                          : null,
                      child: contact.image.isEmpty
                          ? Text(
                              contact.firstName.isNotEmpty
                                  ? contact.firstName[0]
                                  : '?',
                            )
                          : null,
                    ),
                    title: Text(contact.fullName),
                    subtitle: Text('${contact.email}\n${contact.phone}'),
                    isThreeLine: true,
                  );
                },
              ),
      ),
    );
  }
}
