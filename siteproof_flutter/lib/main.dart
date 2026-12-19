import 'package:flutter/foundation.dart';
// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'client.dart';
import 'screens/sign_in_screen.dart';
import 'worker/worker_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const ProviderScope(child: MyApp()));
}

ThemeData _buildTheme(Brightness brightness) {
  final colors = ColorScheme.fromSeed(
    seedColor: const Color(0xFF176053),
    brightness: brightness,
  );
  return ThemeData(
    colorScheme: colors,
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SiteProof',
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      home: const _SiteProofHome(),
    );
  }
}

class _SiteProofHome extends StatelessWidget {
  const _SiteProofHome();

  void _openDemo(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('SiteProof demo')),
          body: const WorkerScreen(demo: true),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SiteProof'),
        actions: [
          if (kDebugMode)
            TextButton(
              key: const Key('open_worker_demo'),
              onPressed: () => _openDemo(context),
              child: const Text('Try worker demo'),
            ),
          ValueListenableBuilder(
            valueListenable: client.auth.authInfoListenable,
            builder: (_, _, _) => client.auth.isAuthenticated
                ? IconButton(
                    icon: const Icon(Icons.logout),
                    tooltip: 'Sign out',
                    onPressed: () async {
                      try {
                        await client.auth.signOutDevice();
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Could not sign out. Try again.'),
                            ),
                          );
                        }
                      }
                    },
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: const SignInScreen(child: WorkerScreen()),
    );
  }
}
