import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'contact_details_screen.dart';
import '../../../domain/entities/contact.dart';
import 'add_edit_contact_screen.dart';
import '../../../data/repositories/contact_repository_providers.dart';

class ContactsScreen extends ConsumerStatefulWidget {
  const ContactsScreen({super.key});

  @override
  ConsumerState<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends ConsumerState<ContactsScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  Timer? _debounce;
  int _searchRequestId = 0;

  List<dynamic> contacts = [];
  int skip = 0;
  final int limit = 20;

  bool isLoading = false;
  bool hasMore = true;
  String? errorMessage;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    loadContacts();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();

    searchQuery = value.trim();
    final requestId = ++_searchRequestId;

    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (searchQuery.isEmpty) {
        loadContacts(refresh: true);
      } else {
        searchContacts(searchQuery, requestId);
      }
    });
  }

  Future<void> searchContacts(String query, int requestId) async {
    try {
      final result = await ref
          .read(contactRepositoryProvider)
          .searchContacts(query);

      if (!mounted || requestId != _searchRequestId) return;

      setState(() {
        contacts = result;
        isLoading = false;
        hasMore = false;
      });
    } catch (error) {
      if (!mounted || requestId != _searchRequestId) return;

      setState(() {
        errorMessage = 'Unable to search contacts. Please try again.';
        isLoading = false;
      });
    }
  }

  void _onScroll() {
    if (searchQuery.isNotEmpty) return;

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
          contacts = result;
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

  Future<void> _refreshContacts() async {
    if (searchQuery.isNotEmpty) {
      await searchContacts(searchQuery, _searchRequestId);
    } else {
      await loadContacts(refresh: true);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contacts'), centerTitle: false),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search by name or email',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshContacts,
              child: errorMessage != null && contacts.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 150),
                        Center(child: Text(errorMessage!)),
                        Center(
                          child: TextButton(
                            onPressed: () {
                              if (searchQuery.isNotEmpty) {
                                searchContacts(searchQuery, _searchRequestId);
                              } else {
                                loadContacts(refresh: true);
                              }
                            },
                            child: const Text('Retry'),
                          ),
                        ),
                      ],
                    )
                  : contacts.isEmpty && isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : contacts.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 150),
                        Center(
                          child: Text(
                            searchQuery.isNotEmpty
                                ? 'No matching contacts found.'
                                : 'No contacts found.',
                          ),
                        ),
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
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    ContactDetailsScreen(contact: contact),
                              ),
                            );
                          },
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
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newContact = await Navigator.push<Contact>(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditContactScreen(),
            ),
          );

          if (newContact != null) {
            await ref.read(contactRepositoryProvider).saveContact(newContact);

            if (!mounted) return;

            await loadContacts(refresh: true);
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
