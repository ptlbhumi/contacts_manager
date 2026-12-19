
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'presentation/contacts/screens/contacts_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: ContactsManagerApp(),
    ),
  );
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

class ContactsManagerApp extends StatelessWidget {
  const ContactsManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Contacts Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
        ),
        useMaterial3: true,
      ),
      routerConfig: appRouter,
    );
  }
}


