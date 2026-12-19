// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'client.dart';
import 'features/contractor/contractor_feature.dart';
import 'features/contractor/contractor_state.dart';
import 'features/contractor/contractor_ui.dart';
import 'features/contractor/serverpod_contractor_repository.dart';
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
    home: Builder(
      builder: (context) => WelcomeScreen(
        accountAction: const _AccountAction(),
        onOpenLiveWorker: () => Navigator.of(context).push<void>(
          MaterialPageRoute(builder: (_) => const _AccountScreen()),
        ),
        onOpenLiveContractor: () => Navigator.of(context).push<void>(
          MaterialPageRoute(builder: (_) => const _LiveContractorRoute()),
        ),
      ),
    ),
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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('SiteProof account'),
      actions: [
        ValueListenableBuilder(
          valueListenable: client.auth.authInfoListenable,
          builder: (context, _, _) => client.auth.isAuthenticated
              ? const _SignOutButton()
              : const SizedBox.shrink(),
        ),
      ],
    ),
    body: ValueListenableBuilder(
      valueListenable: client.auth.authInfoListenable,
      builder: (context, auth, _) => SignInScreen(
        child: WorkerScreen(key: ValueKey(auth?.authUserId)),
      ),
    ),
  );
}

class _LiveContractorRoute extends StatelessWidget {
  const _LiveContractorRoute();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: client.auth.authInfoListenable,
    builder: (context, auth, _) {
      if (auth == null || !client.auth.isAuthenticated) {
        return Scaffold(
          appBar: AppBar(title: const Text('Live contractor sign-in')),
          body: const SignInScreen(child: SizedBox.shrink()),
        );
      }

      // Destroy live routes, cached jobs and pending creates when the account changes.
      return ProviderScope(
        key: ValueKey(auth.authUserId),
        overrides: [
          contractorRepositoryProvider.overrideWith(
            (_) => ServerpodContractorRepository(client.job),
          ),
        ],
        child: ContractorFeature(
          onClose: () => Navigator.of(context).pop(),
          actions: const [_SignOutButton()],
        ),
      );
    },
  );
}

class _SignOutButton extends StatelessWidget {
  const _SignOutButton();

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
  Widget build(BuildContext context) => IconButton(
    onPressed: () => _signOut(context),
    tooltip: 'Sign out',
    icon: const Icon(Icons.logout),
  );
}
