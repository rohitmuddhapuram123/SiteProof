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
    home: const _Entry(),
  );
}

class _Entry extends StatefulWidget {
  const _Entry();

  @override
  State<_Entry> createState() => _EntryState();
}

class _EntryState extends State<_Entry> {
  bool _showSignIn = false;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: client.auth.authInfoListenable,
    builder: (context, auth, _) {
      if (auth != null && client.auth.isAuthenticated) {
        return _RoleNavigator(key: ValueKey(auth.authUserId));
      }
      if (_showSignIn) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) setState(() => _showSignIn = false);
          },
          child: Scaffold(
            appBar: AppBar(
              leading: BackButton(
                onPressed: () => setState(() => _showSignIn = false),
              ),
              title: const Text('SiteProof sign-in'),
            ),
            body: const SignInScreen(),
          ),
        );
      }
      return WelcomeScreen(
        onSignIn: () => setState(() => _showSignIn = true),
      );
    },
  );
}

class _RoleNavigator extends StatefulWidget {
  const _RoleNavigator({super.key});

  @override
  State<_RoleNavigator> createState() => _RoleNavigatorState();
}

class _RoleNavigatorState extends State<_RoleNavigator> {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) => NavigatorPopHandler<Object?>(
    onPopWithResult: (result) => _navigator.currentState?.maybePop(result),
    child: Navigator(
      key: _navigator,
      onGenerateRoute: (_) => MaterialPageRoute<void>(
        builder: (context) => WelcomeScreen(
          actions: const [_SignOutButton()],
          onOpenLiveContractor: () {
            final navigator = Navigator.of(context);
            navigator.push<void>(
              MaterialPageRoute(
                builder: (_) => ProviderScope(
                  overrides: [
                    contractorRepositoryProvider.overrideWith(
                      (_) => ServerpodContractorRepository(client.job),
                    ),
                  ],
                  child: ContractorFeature(
                    onClose: navigator.pop,
                    actions: const [_SignOutButton()],
                  ),
                ),
              ),
            );
          },
          onOpenLiveWorker: () => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(
                  title: const Text('Worker'),
                  actions: const [_SignOutButton()],
                ),
                body: const WorkerScreen(),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _SignOutButton extends StatefulWidget {
  const _SignOutButton();

  @override
  State<_SignOutButton> createState() => _SignOutButtonState();
}

class _SignOutButtonState extends State<_SignOutButton> {
  bool _signingOut = false;

  Future<void> _signOut() async {
    setState(() => _signingOut = true);
    try {
      await client.auth.signOutDevice();
    } catch (_) {
      if (mounted) showFeedback(context, 'Could not sign out. Try again.');
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: _signingOut ? null : _signOut,
    tooltip: 'Sign out',
    icon: const Icon(Icons.logout),
  );
}
