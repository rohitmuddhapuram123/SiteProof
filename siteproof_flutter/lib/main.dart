// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'client.dart';
import 'features/contractor/contractor_ui.dart';
import 'screens/sign_in_screen.dart';
import 'screens/welcome_screen.dart';
import 'worker/worker_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SiteProof',
    debugShowCheckedModeBanner: false,
    theme: contractorTheme(),
    home: const WelcomeScreen(accountAction: _AccountAction()),
  );
}

class _AccountAction extends StatelessWidget {
  const _AccountAction();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: client.auth.authInfoListenable,
    builder: (context, _, _) => TextButton(
      style: TextButton.styleFrom(foregroundColor: white),
      onPressed: () => Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => const _AccountScreen()),
      ),
      child: Text(client.auth.isAuthenticated ? 'Account' : 'Sign in'),
    ),
  );
}

class _AccountScreen extends StatelessWidget {
  const _AccountScreen();

  Future<void> _signOut(BuildContext context) async {
    try {
      await client.auth.signOutDevice();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not sign out. Try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('SiteProof account'),
      actions: [
        ValueListenableBuilder(
          valueListenable: client.auth.authInfoListenable,
          builder: (context, _, _) => client.auth.isAuthenticated
              ? IconButton(
                  onPressed: () => _signOut(context),
                  tooltip: 'Sign out',
                  icon: const Icon(Icons.logout),
                )
              : const SizedBox.shrink(),
        ),
      ],
    ),
    body: const SignInScreen(child: WorkerScreen()),
  );
}
