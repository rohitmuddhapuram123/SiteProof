// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../features/contractor/contractor_ui.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    this.actions = const [],
    this.onSignIn,
    this.onOpenLiveContractor,
    this.onOpenLiveWorker,
  });

  final List<Widget> actions;
  final VoidCallback? onSignIn;
  final VoidCallback? onOpenLiveContractor;
  final VoidCallback? onOpenLiveWorker;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('SiteProof'), actions: actions),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _WelcomeBanner(),
                  const SizedBox(height: 22),
                  if (onSignIn case final signIn?)
                    FilledButton(
                      onPressed: signIn,
                      child: const Text('Sign in with email'),
                    ),
                  if (onOpenLiveContractor != null ||
                      onOpenLiveWorker != null) ...[
                    const Heading('Choose your role'),
                    const SizedBox(height: 12),
                    if (onOpenLiveContractor case final open?)
                      _RoleCard(
                        icon: Icons.assignment_outlined,
                        title: 'Contractor',
                        description:
                            'Create jobs, manage tasks, review evidence and track completion.',
                        onTap: open,
                      ),
                    if (onOpenLiveWorker case final open?) ...[
                      const SizedBox(height: 10),
                      _RoleCard(
                        icon: Icons.engineering_outlined,
                        title: 'Worker',
                        description:
                            'Join jobs, verify arrival, capture evidence and track review status.',
                        onTap: open,
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(18),
        border: const Border(bottom: BorderSide(color: yellow, width: 5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              color: yellow,
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            child: Padding(
              padding: EdgeInsets.all(11),
              child: Icon(Icons.fact_check_outlined, color: navy, size: 29),
            ),
          ),
          const SizedBox(height: 20),
          Semantics(
            header: true,
            child: Text(
              "Don't just report work. Prove it.",
              style: theme.textTheme.headlineLarge?.copyWith(
                color: white,
                fontWeight: FontWeight.w800,
                height: 1.08,
                letterSpacing: -1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: white,
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: line),
      borderRadius: BorderRadius.circular(14),
    ),
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      minTileHeight: 88,
      leading: DecoratedBox(
        decoration: BoxDecoration(
          color: icon == Icons.engineering_outlined
              ? const Color(0xFFFFE7BB)
              : const Color(0xFFE2EBEF),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: navy),
        ),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text(description),
      trailing: const Icon(Icons.arrow_forward, color: navy),
      onTap: onTap,
    ),
  );
}
