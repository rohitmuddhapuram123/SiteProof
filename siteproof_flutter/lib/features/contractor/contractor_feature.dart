// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'contractor_job_form.dart';
import 'contractor_job_screen.dart';
import 'contractor_repository.dart';
import 'contractor_state.dart';
import 'contractor_ui.dart';

/// Mount as the contractor route's body, below the app's authentication gate.
class ContractorFeature extends StatefulWidget {
  const ContractorFeature({super.key, this.onClose, this.actions = const []});

  final VoidCallback? onClose;
  final List<Widget> actions;

  @override
  State<ContractorFeature> createState() => _ContractorFeatureState();
}

class _ContractorFeatureState extends State<ContractorFeature> {
  @override
  Widget build(BuildContext context) => ScaffoldMessenger(
    child: NavigatorPopHandler<Object?>(
      onPopWithResult: (result) => _navigator.currentState?.maybePop(result),
      child: Navigator(
        key: _navigator,
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (_) =>
              _Dashboard(onClose: widget.onClose, actions: widget.actions),
        ),
      ),
    ),
  );

  final _navigator = GlobalKey<NavigatorState>();
}

class _Dashboard extends ConsumerStatefulWidget {
  const _Dashboard({this.onClose, required this.actions});

  final VoidCallback? onClose;
  final List<Widget> actions;

  @override
  ConsumerState<_Dashboard> createState() => _DashboardState();
}

class _DashboardState extends ConsumerState<_Dashboard> {
  bool _loadingMore = false;
  String? _pageError;

  Future<void> _loadMore() async {
    if (_loadingMore) return;
    setState(() {
      _loadingMore = true;
      _pageError = null;
    });
    try {
      await ref.read(contractorJobsProvider.notifier).loadMore();
    } catch (error) {
      if (mounted) setState(() => _pageError = _jobError(error));
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _refresh() {
    setState(() => _pageError = null);
    ref.invalidate(contractorJobsProvider);
  }

  String _jobError(Object? error) =>
      error is ContractorFailure ? error.message : 'Please try again.';

  Future<void> _createJob(BuildContext context) async {
    final jobId = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const ContractorJobForm()),
    );
    if (!context.mounted || jobId == null) return;
    _openJob(context, jobId);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Job created. The worker join code is ready.'),
      ),
    );
  }

  void _openJob(BuildContext context, String jobId) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => ContractorJobScreen(jobId: jobId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(contractorJobsProvider);
    final page = state.value;
    final jobs = page?.items ?? const <ContractorJobSummary>[];
    final isDemo = ref.watch(contractorRepositoryProvider).isDemo;
    return ContractorPage(
      title: 'SiteProof',
      isHome: true,
      onClose: widget.onClose,
      actions: [
        if (!isDemo)
          IconButton(
            tooltip: 'Refresh jobs',
            icon: const Icon(Icons.refresh),
            onPressed: state.isLoading || _loadingMore ? null : _refresh,
          ),
        ...widget.actions,
      ],
      children: [
        Panel(
          color: navy,
          child: LayoutBuilder(
            builder: (context, constraints) {
              const title = Text(
                'Contractor dashboard',
                style: TextStyle(
                  color: white,
                  fontWeight: FontWeight.w800,
                  fontSize: 29,
                  height: 1.08,
                  letterSpacing: -.9,
                ),
              );
              final action = FilledButton.icon(
                onPressed: state.isLoading || state.hasError || _loadingMore
                    ? null
                    : () => _createJob(context),
                icon: const Icon(Icons.add),
                label: const Text('Create job'),
              );
              if (constraints.maxWidth >= 540) {
                return Row(
                  children: [
                    const Expanded(child: title),
                    const SizedBox(width: 16),
                    action,
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [title, const SizedBox(height: 16), action],
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        if (isDemo)
          const DemoNotice()
        else
          const Panel(
            child: MutedText(
              'Live jobs · Evidence uploads and reviews are coming in the next backend phase.',
            ),
          ),
        const SizedBox(height: 20),
        if (state.isLoading)
          const Center(
            child: CircularProgressIndicator(semanticsLabel: 'Loading jobs'),
          )
        else if (state.hasError)
          PageMessage(
            icon: Icons.error_outline,
            title: 'Could not load jobs',
            message: _jobError(state.error),
            action: OutlinedButton(
              onPressed: _refresh,
              child: const Text('Retry'),
            ),
          )
        else ...[
          _Summary(jobs: jobs),
          const SizedBox(height: 22),
          const Heading('Your jobs'),
          if (page?.nextBeforeId != null)
            const MutedText('Totals reflect the jobs loaded below.'),
          const SizedBox(height: 10),
          if (jobs.isEmpty)
            const PageMessage(
              icon: Icons.work_outline,
              title: 'No jobs yet',
              message: 'Create a job to set its site boundary and checklist.',
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 680 ? 2 : 1;
                final cardWidth =
                    (constraints.maxWidth - (columns - 1) * 12) / columns;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final job in jobs)
                      SizedBox(
                        width: cardWidth,
                        child: _JobCard(
                          job: job,
                          onTap: () => _openJob(context, job.id),
                        ),
                      ),
                  ],
                );
              },
            ),
          if (_pageError case final error?) ...[
            const SizedBox(height: 12),
            FormFeedback(error),
          ],
          if (page?.nextBeforeId != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _loadingMore ? null : _loadMore,
              child: Text(
                _loadingMore
                    ? 'Loading jobs…'
                    : _pageError != null
                    ? 'Retry loading more jobs'
                    : 'Load more jobs',
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.jobs});

  final List<ContractorJobSummary> jobs;

  @override
  Widget build(BuildContext context) {
    final metrics = [
      (
        icon: Icons.work_outline,
        label: 'Jobs',
        count: jobs.length,
        color: navy,
      ),
      (
        icon: Icons.schedule,
        label: 'To review',
        count: jobs.fold(0, (sum, job) => sum + job.pendingCount),
        color: yellow,
      ),
      (
        icon: Icons.check_circle_outline,
        label: 'Tasks complete',
        count: jobs.fold(0, (sum, job) => sum + job.completedCount),
        color: green,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            constraints.maxWidth < 320 ||
                MediaQuery.textScalerOf(context).scale(14) > 20
            ? 1
            : 3;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final metric in metrics)
              SizedBox(
                width: (constraints.maxWidth - (columns - 1) * 8) / columns,
                child: Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: metric.color.withValues(alpha: .22),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(metric.icon, size: 17, color: navy),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        '${metric.count}',
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      MutedText(metric.label),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({required this.job, required this.onTap});

  final ContractorJobSummary job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Panel(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.domain_outlined, color: navy),
            const SizedBox(width: 9),
            Expanded(child: Heading(job.title)),
            const Icon(Icons.chevron_right, color: muted),
          ],
        ),
        const SizedBox(height: 5),
        MutedText(job.description),
        const SizedBox(height: 14),
        ChecklistProgress(job: job),
        const SizedBox(height: 12),
        if (job.pendingCount > 0)
          StatusBadge(
            label: '${job.pendingCount} to review',
            icon: Icons.schedule,
            background: const Color(0xFFFFF3C4),
            foreground: const Color(0xFF713F12),
          )
        else
          const MutedText('No pending reviews'),
      ],
    ),
  );
}
