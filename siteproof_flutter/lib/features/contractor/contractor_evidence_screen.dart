// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'contractor_repository.dart';
import 'contractor_state.dart';
import 'contractor_ui.dart';

class ContractorEvidenceGallery extends ConsumerWidget {
  const ContractorEvidenceGallery({super.key, required this.jobId});

  final String jobId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final job = ref.watch(contractorJobProvider(jobId));
    if (job == null) {
      return const ContractorPage(
        title: 'Evidence gallery',
        children: [MissingJob()],
      );
    }

    final isDemo = ref.watch(contractorRepositoryProvider).isDemo;
    final submissions = [...job.evidence]
      ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    return ContractorPage(
      title: 'Evidence gallery',
      children: [
        Heading(job.site.title),
        const SizedBox(height: 5),
        MutedText(
          '${submissions.length} submissions · ${job.pendingCount} to review',
        ),
        const SizedBox(height: 12),
        if (isDemo) ...[const DemoNotice(), const SizedBox(height: 12)],
        if (submissions.isEmpty)
          const PageMessage(
            icon: Icons.photo_library_outlined,
            title: 'No evidence yet',
            message: 'Worker submissions will appear here.',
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
                  for (final entry in submissions)
                    SizedBox(
                      width: cardWidth,
                      child: Panel(
                        onTap: () => Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => _EvidenceReviewScreen(
                              jobId: job.id,
                              evidenceId: entry.id,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _EvidencePhoto(evidence: entry),
                            const SizedBox(height: 12),
                            _EvidenceMetadata(
                              entry: entry,
                              job: job,
                              isDemo: isDemo,
                            ),
                            const SizedBox(height: 10),
                            const Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'View submission',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Icon(Icons.chevron_right, color: muted),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _EvidenceReviewScreen extends ConsumerStatefulWidget {
  const _EvidenceReviewScreen({required this.jobId, required this.evidenceId});

  final String jobId;
  final String evidenceId;

  @override
  ConsumerState<_EvidenceReviewScreen> createState() =>
      _EvidenceReviewScreenState();
}

class _EvidenceReviewScreenState extends ConsumerState<_EvidenceReviewScreen> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();
  bool _rejecting = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _review(EvidenceReview decision) async {
    if (_saving) return;
    final rejecting = decision == EvidenceReview.rejected;
    if (rejecting && !(_form.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await ref
          .read(contractorJobsProvider.notifier)
          .review(
            jobId: widget.jobId,
            evidenceId: widget.evidenceId,
            decision: decision,
            note: rejecting ? _reason.text.trim() : null,
          );
      if (!mounted) return;
      setState(() {
        _saving = false;
        _rejecting = false;
      });
      showFeedback(
        context,
        rejecting ? 'Evidence rejected.' : 'Evidence approved.',
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error is ContractorFailure
            ? error.message
            : 'Could not save the review. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final job = ref.watch(contractorJobProvider(widget.jobId));
    final entry = job?.evidence
        .where((item) => item.id == widget.evidenceId)
        .firstOrNull;
    if (job == null || entry == null) {
      return const ContractorPage(
        title: 'Evidence review',
        children: [
          PageMessage(
            icon: Icons.error_outline,
            title: 'Evidence unavailable',
            message: 'Go back to the gallery and reopen the submission.',
          ),
        ],
      );
    }

    final isDemo = ref.watch(contractorRepositoryProvider).isDemo;
    final outside = entry.gpsCheck == GpsCheck.outsideRadius;
    return PopScope(
      canPop: !_saving,
      child: ContractorPage(
        title: 'Evidence review',
        children: [
          if (isDemo) ...[const DemoNotice(), const SizedBox(height: 12)],
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _EvidenceMetadata(entry: entry, job: job, isDemo: isDemo),
                const SizedBox(height: 14),
                _EvidencePhoto(evidence: entry, expanded: true),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Panel(child: ChecklistProgress(job: job)),
          if (entry.reviewNote case final note?) ...[
            const SizedBox(height: 12),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Heading('Rejection reason'),
                  const SizedBox(height: 6),
                  Text(note),
                ],
              ),
            ),
          ],
          if (entry.review == EvidenceReview.pending) ...[
            const SizedBox(height: 12),
            if (_error case final message?) ...[
              FormFeedback(message),
              const SizedBox(height: 12),
            ],
            if (_rejecting)
              Panel(
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _reason,
                        enabled: !_saving,
                        minLines: 2,
                        maxLines: 4,
                        autofocus: true,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Rejection reason',
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Enter a reason for rejection.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton(
                            onPressed: _saving
                                ? null
                                : () => setState(() {
                                    _rejecting = false;
                                    _error = null;
                                  }),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            style: _rejectButtonStyle,
                            onPressed: _saving
                                ? null
                                : () => _review(EvidenceReview.rejected),
                            child: SubmitLabel(
                              label: 'Confirm rejection',
                              saving: _saving,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )
            else
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (outside) ...[
                      const MutedText(
                        'Approval is unavailable because this submission is outside the site radius.',
                      ),
                      const SizedBox(height: 12),
                    ],
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _saving
                              ? null
                              : () => setState(() {
                                  _rejecting = true;
                                  _error = null;
                                }),
                          icon: const Icon(Icons.close),
                          label: const Text('Reject evidence'),
                        ),
                        FilledButton(
                          onPressed: _saving || outside
                              ? null
                              : () => _review(EvidenceReview.approved),
                          child: SubmitLabel(
                            label:
                                isDemo && entry.gpsCheck == GpsCheck.unverified
                                ? 'Approve in demo'
                                : 'Approve evidence',
                            saving: _saving,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

final _rejectButtonStyle = FilledButton.styleFrom(
  backgroundColor: const Color(0xFFB91C1C),
  foregroundColor: white,
  side: const BorderSide(color: red),
);

class _EvidenceMetadata extends StatelessWidget {
  const _EvidenceMetadata({
    required this.entry,
    required this.job,
    required this.isDemo,
  });

  final ContractorEvidence entry;
  final ContractorJob job;
  final bool isDemo;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final localTime = entry.submittedAt.toLocal();
    final date = localizations.formatMediumDate(localTime);
    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(localTime),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Heading(job.taskTitle(entry.itemId)),
        const SizedBox(height: 5),
        Text(
          entry.workerName,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        MutedText('Submitted $date · $time'),
        if (entry.distanceMetres case final distance?)
          MutedText('${formatMetres(distance)} from the site centre'),
        if (entry.reportedLocation case final location?)
          MutedText(
            'Reported coordinates · ${location.latitude.toStringAsFixed(5)}, '
            '${location.longitude.toStringAsFixed(5)} '
            '(±${location.accuracy.ceil()} m)',
          ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            StatusBadge.gps(entry.gpsCheck, demo: isDemo),
            StatusBadge.review(entry.review),
          ],
        ),
      ],
    );
  }
}

class _EvidencePhoto extends StatelessWidget {
  const _EvidencePhoto({required this.evidence, this.expanded = false});

  final ContractorEvidence evidence;
  final bool expanded;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: AspectRatio(
      aspectRatio: expanded ? 16 / 9 : 3,
      child: switch ((evidence.localPhoto, evidence.photoUri)) {
        (final bytes?, _) => Image.memory(
          bytes,
          fit: BoxFit.contain,
          semanticLabel: 'Worker evidence photo',
          errorBuilder: (_, _, _) =>
              const _PhotoPlaceholder('Photo unavailable'),
        ),
        (_, final uri?) => Image.network(
          uri.toString(),
          fit: BoxFit.contain,
          semanticLabel: 'Worker evidence photo',
          errorBuilder: (_, _, _) =>
              const _PhotoPlaceholder('Photo unavailable'),
        ),
        _ => const _PhotoPlaceholder('Photo placeholder'),
      },
    ),
  );
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFFE6EBF2),
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.photo_camera_outlined, color: muted),
              const SizedBox(height: 4),
              MutedText(label),
            ],
          ),
        ),
      ),
    ),
  );
}
