// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../features/contractor/contractor_feature.dart';
import '../features/contractor/contractor_ui.dart';
import '../worker/worker_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    this.accountAction,
    this.onOpenLiveContractor,
    this.onOpenLiveWorker,
  });

  final Widget? accountAction;
  final VoidCallback? onOpenLiveContractor;
  final VoidCallback? onOpenLiveWorker;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('SiteProof'),
      actions: [?accountAction],
    ),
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
                  if (onOpenLiveContractor case final open?) ...[
                    const Heading('Live jobs'),
                    const SizedBox(height: 10),
                    _RoleCard(
                      icon: Icons.domain_outlined,
                      title: 'Live contractor',
                      description: 'Sign in to create and manage your jobs.',
                      onTap: open,
                    ),
                    if (onOpenLiveWorker case final openWorker?) ...[
                      const SizedBox(height: 10),
                      _RoleCard(
                        icon: Icons.engineering_outlined,
                        title: 'Live worker',
                        description:
                            'Sign in to join jobs from your contractor.',
                        onTap: openWorker,
                      ),
                    ],
                    const SizedBox(height: 22),
                  ],
                  const Heading('Choose your role'),
                  const SizedBox(height: 8),
                  const MutedText(
                    'Demo mode · Both roles share data in this app session. '
                    'Changes reset when the app restarts.',
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final navigator = Navigator.of(context);
                      final contractor = _RoleCard(
                        icon: Icons.assignment_outlined,
                        title: 'Contractor',
                        description: 'Create jobs and review site evidence.',
                        onTap: () => navigator.push<void>(
                          MaterialPageRoute(
                            builder: (_) => ContractorFeature(
                              onClose: () => navigator.pop(),
                            ),
                          ),
                        ),
                      );
                      final worker = _RoleCard(
                        icon: Icons.engineering_outlined,
                        title: 'Worker',
                        description: 'Join a job and capture site evidence.',
                        onTap: () => navigator.push<void>(
                          MaterialPageRoute(
                            builder: (_) => Scaffold(
                              appBar: AppBar(title: const Text('Worker demo')),
                              body: const WorkerScreen(demo: true),
                            ),
                          ),
                        ),
                      );
                      if (constraints.maxWidth < 600) {
                        return Column(
                          children: [
                            contractor,
                            const SizedBox(height: 10),
                            worker,
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: contractor),
                          const SizedBox(width: 14),
                          Expanded(child: worker),
                        ],
                      );
                    },
                  ),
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
      leading: Icon(icon, color: navy),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text(description),
      trailing: const Icon(Icons.arrow_forward, color: navy),
      onTap: onTap,
    ),
  );
}
