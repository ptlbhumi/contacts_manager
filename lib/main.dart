import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'data/repositories/contact_repository_providers.dart';
import 'presentation/contacts/screens/contacts_screen.dart';

void main() {
  runApp(const ProviderScope(child: ContactsManagerApp()));
}

final GoRouter appRouter = GoRouter(
  initialLocation: '/contacts',
  routes: [
    GoRoute(
      path: '/contacts',
      builder: (context, state) => const ContactsScreen(),
    ),
  ],
);

class ContactsManagerApp extends ConsumerStatefulWidget {
  const ContactsManagerApp({super.key});

  @override
  ConsumerState<ContactsManagerApp> createState() => _ContactsManagerAppState();
}

class _ContactsManagerAppState extends ConsumerState<ContactsManagerApp> {
  final Connectivity _connectivity = Connectivity();

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();

    _checkInitialConnection();

    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      final isConnected = results.any(
        (result) => result != ConnectivityResult.none,
      );

      if (isConnected) {
        _syncContacts();
      }
    });
  }

  Future<void> _checkInitialConnection() async {
    final results = await _connectivity.checkConnectivity();

    final isConnected = results.any(
      (result) => result != ConnectivityResult.none,
    );

    if (isConnected) {
      _syncContacts();
    }
  }

  Future<void> _syncContacts() async {
    if (_isSyncing) return;

    _isSyncing = true;

    try {
      await ref.read(contactSyncServiceProvider).syncPendingContacts();
    } catch (error) {
      debugPrint('Contact sync failed: $error');
    } finally {
      _isSyncing = false;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Contacts Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      routerConfig: appRouter,
    );
  }
}
