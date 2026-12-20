// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'contractor_repository.dart';
import 'contractor_state.dart';
import 'contractor_ui.dart';
import 'live_contractor_photo.dart';

class ContractorEvidenceGallery extends ConsumerStatefulWidget {
  const ContractorEvidenceGallery({super.key, required this.jobId});

  final String jobId;

  @override
  ConsumerState<ContractorEvidenceGallery> createState() =>
      _ContractorEvidenceGalleryState();
}

class _ContractorEvidenceGalleryState
    extends ConsumerState<ContractorEvidenceGallery> {
  EvidenceReview? _status;
  bool _loadingMore = false;
  String? _pageError;

  EvidenceQuery get _query => (jobId: widget.jobId, status: _status);

  Future<void> _loadMore() async {
    setState(() {
      _loadingMore = true;
      _pageError = null;
    });
    try {
      await ref.read(liveContractorProofsProvider(_query).notifier).loadMore();
    } catch (error) {
      if (mounted) setState(() => _pageError = _evidenceMessage(error));
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _refresh() {
    setState(() => _pageError = null);
    ref.invalidate(liveContractorProofsProvider(_query));
    ref.invalidate(liveContractorJobProvider(widget.jobId));
  }

  @override
  Widget build(BuildContext context) {
    final isDemo = ref.watch(contractorRepositoryProvider).isDemo;
    final liveJob = isDemo
        ? null
        : ref.watch(liveContractorJobProvider(widget.jobId));
    final job = isDemo
        ? ref.watch(contractorJobProvider(widget.jobId))
        : liveJob?.value;
    if (job == null) {
      return ContractorPage(
        title: 'Evidence gallery',
        children: [
          if (liveJob?.isLoading ?? false)
            const Center(
              child: CircularProgressIndicator(semanticsLabel: 'Loading job'),
            )
          else if (liveJob?.hasError ?? false)
            PageMessage(
              icon: Icons.error_outline,
              title: 'Could not load job',
              message: _evidenceMessage(liveJob?.error),
              action: OutlinedButton(
                onPressed: _refresh,
                child: const Text('Retry'),
              ),
            )
          else
            const MissingJob(),
        ],
      );
    }

    final live = isDemo
        ? null
        : ref.watch(liveContractorProofsProvider(_query));
    final submissions = isDemo
        ? ([...job.evidence]
            ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt)))
        : live?.value?.items ?? const <ContractorEvidence>[];
    return ContractorPage(
      title: 'Evidence gallery',
      actions: [
        if (!isDemo)
          IconButton(
            tooltip: 'Refresh evidence',
            onPressed: _loadingMore || (live?.isLoading ?? false)
                ? null
                : _refresh,
            icon: const Icon(Icons.refresh),
          ),
      ],
      children: [
        Heading(job.site.title),
        const SizedBox(height: 5),
        if (isDemo)
          MutedText(
            '${submissions.length} submissions · ${job.pendingCount} to review',
          )
        else if (liveJob?.isLoading ?? false)
          const MutedText('Updating the job review count…')
        else if (liveJob?.hasError ?? false)
          const MutedText(
            'Review count unavailable. Refresh the gallery to retry.',
          )
        else
          MutedText('${job.pendingCount} to review across this job'),
        const SizedBox(height: 12),
        if (isDemo) ...[const DemoNotice(), const SizedBox(height: 12)],
        if (!isDemo) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (status, label) in <(EvidenceReview?, String)>[
                (null, 'All'),
                (EvidenceReview.pending, 'Pending'),
                (EvidenceReview.approved, 'Approved'),
                (EvidenceReview.rejected, 'Rejected'),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _status == status,
                  onSelected: _loadingMore
                      ? null
                      : (selected) {
                          if (!selected) return;
                          setState(() {
                            _status = status;
                            _pageError = null;
                          });
                        },
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        if (live?.isLoading ?? false)
          const Center(
            child: CircularProgressIndicator(
              semanticsLabel: 'Loading evidence',
            ),
          )
        else if (live?.hasError ?? false)
          PageMessage(
            icon: Icons.error_outline,
            title: 'Could not load evidence',
            message: _evidenceMessage(live?.error),
            action: OutlinedButton(
              onPressed: _refresh,
              child: const Text('Retry'),
            ),
          )
        else if (submissions.isEmpty)
          PageMessage(
            icon: Icons.photo_library_outlined,
            title: _status == null
                ? 'No evidence yet'
                : 'No matching submissions',
            message: _status == null
                ? 'Worker submissions will appear here.'
                : 'Choose another status to see other submissions.',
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
                              liveJob: isDemo ? null : job,
                              liveEntry: isDemo ? null : entry,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (isDemo) ...[
                              _EvidencePhoto(evidence: entry),
                              const SizedBox(height: 12),
                            ],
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
        if (_pageError case final message?) ...[
          const SizedBox(height: 12),
          FormFeedback(message),
        ],
        if (live?.value?.nextBeforeId != null &&
            !(live?.isLoading ?? false)) ...[
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _loadingMore ? null : _loadMore,
            child: Text(
              _loadingMore
                  ? 'Loading evidence…'
                  : _pageError == null
                  ? 'Load more evidence'
                  : 'Retry loading more',
            ),
          ),
        ],
      ],
    );
  }
}

String _evidenceMessage(Object? error) =>
    error is ContractorFailure ? error.message : 'Please try again.';

class _EvidenceReviewScreen extends ConsumerStatefulWidget {
  const _EvidenceReviewScreen({
    required this.jobId,
    required this.evidenceId,
    this.liveJob,
    this.liveEntry,
  });

  final String jobId;
  final String evidenceId;
  final ContractorJob? liveJob;
  final ContractorEvidence? liveEntry;

  @override
  ConsumerState<_EvidenceReviewScreen> createState() =>
      _EvidenceReviewScreenState();
}

class _EvidenceReviewScreenState extends ConsumerState<_EvidenceReviewScreen> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();
  bool _rejecting = false;
  bool _saving = false;
  bool _accessLost = false;
  String? _error;
  ContractorEvidence? _updatedEntry;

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
      final note = rejecting ? _reason.text.trim() : null;
      final changed = widget.liveEntry == null
          ? await _saveDemoReview(decision, note)
          : await _saveLiveReview(decision, note);
      if (!mounted) return;
      setState(() {
        _saving = false;
        _rejecting = false;
      });
      showFeedback(
        context,
        !changed
            ? 'This submission already had a saved review.'
            : rejecting
            ? 'Evidence rejected.'
            : 'Evidence approved.',
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _accessLost =
            error is ContractorFailure &&
            error.kind == ContractorFailureKind.accessDenied;
        _error = error is ContractorFailure
            ? error.message
            : 'Could not save the review. Try again.';
      });
    }
  }

  Future<bool> _saveDemoReview(EvidenceReview decision, String? note) async {
    await ref
        .read(contractorJobsProvider.notifier)
        .review(
          jobId: widget.jobId,
          evidenceId: widget.evidenceId,
          decision: decision,
          note: note,
        );
    return true;
  }

  Future<bool> _saveLiveReview(EvidenceReview decision, String? note) async {
    final repository = ref.read(liveEvidenceRepositoryProvider);
    ContractorEvidence entry;
    var changed = true;
    try {
      entry = await repository.decideEvidence(
        evidenceId: widget.evidenceId,
        decision: decision,
        note: note,
      );
    } on ContractorFailure catch (error) {
      if (error.kind != ContractorFailureKind.alreadyReviewed) rethrow;
      changed = false;
      if (!mounted) return changed;
      entry = await repository.getEvidence(widget.jobId, widget.evidenceId);
    }
    if (mounted) {
      setState(() => _updatedEntry = entry);
      ref.invalidate(liveContractorProofsProvider);
      await _refreshLiveProgress();
    }
    return changed;
  }

  Future<void> _refreshLiveProgress() async {
    final provider = liveContractorJobProvider(widget.jobId);
    ref.invalidate(provider);
    try {
      final job = await ref.read(provider.future);
      if (mounted) ref.read(contractorJobsProvider.notifier).updateJob(job);
    } catch (_) {
      // The details provider displays a distinct refresh error after a saved review.
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDemo = widget.liveEntry == null;
    final liveJob = isDemo
        ? null
        : ref.watch(liveContractorJobProvider(widget.jobId));
    final job = isDemo
        ? ref.watch(contractorJobProvider(widget.jobId))
        : liveJob?.value ?? widget.liveJob;
    final entry = isDemo
        ? job?.evidence
              .where((item) => item.id == widget.evidenceId)
              .firstOrNull
        : _updatedEntry ?? widget.liveEntry;
    if (job == null || entry == null || _accessLost) {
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
                if (isDemo)
                  _EvidencePhoto(evidence: entry, expanded: true)
                else if (entry.beforeProofId case final beforeId?)
                  _PairedEvidencePhotos(beforeId: beforeId, afterId: entry.id)
                else
                  LiveContractorPhoto(evidenceId: entry.id),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (liveJob?.isLoading ?? false)
            const Panel(child: MutedText('Updating checklist progress…'))
          else if (liveJob?.hasError ?? false)
            PageMessage(
              icon: Icons.error_outline,
              title: 'Progress unavailable',
              message: _evidenceMessage(liveJob?.error),
              action: OutlinedButton(
                onPressed: _refreshLiveProgress,
                child: const Text('Retry'),
              ),
            )
          else
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ChecklistProgress(job: job),
                  if (!isDemo) MutedText('${job.pendingCount} pending reviews'),
                ],
              ),
            ),
          if (entry.reviewNote case final note?) ...[
            const SizedBox(height: 12),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Heading(
                    entry.review == EvidenceReview.rejected
                        ? 'Rejection reason'
                        : 'Review note',
                  ),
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
                        validator: (value) {
                          final reason = value?.trim() ?? '';
                          if (reason.isEmpty) {
                            return 'Enter a reason for rejection.';
                          }
                          if (!isDemo && reason.runes.length > 500) {
                            return 'Use at most 500 characters.';
                          }
                          return null;
                        },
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

class _PairedEvidencePhotos extends StatelessWidget {
  const _PairedEvidencePhotos({required this.beforeId, required this.afterId});

  final String beforeId;
  final String afterId;

  @override
  Widget build(BuildContext context) {
    final before = _photo('Before photo', beforeId);
    final after = _photo('After photo', afterId);
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth < 560
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [before, const SizedBox(height: 12), after],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: before),
                const SizedBox(width: 12),
                Expanded(child: after),
              ],
            ),
    );
  }

  Widget _photo(String label, String proofId) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Heading(label),
      const SizedBox(height: 8),
      LiveContractorPhoto(key: ValueKey(proofId), evidenceId: proofId),
    ],
  );
}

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
    String timestamp(DateTime value) {
      final localTime = value.toLocal();
      final date = localizations.formatMediumDate(localTime);
      final time = localizations.formatTimeOfDay(
        TimeOfDay.fromDateTime(localTime),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );
      return '$date · $time';
    }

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
        MutedText(
          '${isDemo ? 'Submitted' : 'Received by server'} ${timestamp(entry.submittedAt)}',
        ),
        if (entry.reviewedAt case final reviewedAt?)
          MutedText('Reviewed ${timestamp(reviewedAt)}'),
        if (entry.distanceMetres case final distance?)
          MutedText('${formatMetres(distance)} from the site centre'),
        if (entry.reportedLocation case final location?)
          if (isDemo)
            MutedText(
              'Reported coordinates · ${location.latitude.toStringAsFixed(5)}, '
              '${location.longitude.toStringAsFixed(5)} '
              '(±${location.accuracy.ceil()} m)',
            )
          else
            MutedText(
              'Reported GPS accuracy ±${formatMetres(location.accuracy)}',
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
