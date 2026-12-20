// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:siteproof_client/siteproof_client.dart' as api;

import 'worker_models.dart';
import 'worker_services.dart';

class WorkerProofHistory extends ConsumerStatefulWidget {
  const WorkerProofHistory({required this.job, super.key});

  final WorkerJob job;

  @override
  ConsumerState<WorkerProofHistory> createState() => _WorkerProofHistoryState();
}

class _WorkerProofHistoryState extends ConsumerState<WorkerProofHistory> {
  late Future<List<api.ProofView>> _proofs = _load();

  Future<List<api.ProofView>> _load() => ref
      .read(liveEvidenceRepositoryProvider)
      .listProofs(
        widget.job.id,
        includeBefore: ref.read(pairedEvidenceEnabledProvider),
      );

  void _refresh() {
    setState(() {
      // The request can finish before FutureBuilder subscribes on rebuild.
      _proofs = _load()..ignore();
    });
  }

  @override
  Widget build(BuildContext context) {
    final itemTitles = {
      for (final item in widget.job.items) item.id: item.title,
    };
    return Scaffold(
      appBar: AppBar(
        title: const Text('Evidence history'),
        actions: [
          IconButton(
            tooltip: 'Refresh evidence',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<api.ProofView>>(
        future: _proofs,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _EvidenceRetry(
              message: _failureMessage(
                snapshot.error,
                'Could not load evidence.',
              ),
              onRetry: _refresh,
            );
          }
          final proofs = snapshot.requireData;
          if (proofs.isEmpty) {
            return const Center(
              child: Text('You have no evidence for this job yet.'),
            );
          }
          final linkedBeforeIds = {
            for (final proof in proofs) ?proof.beforeProofId,
          };
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: proofs.length,
            itemBuilder: (context, index) {
              final proof = proofs[index];
              final title =
                  itemTitles[proof.checklistItemId.toString()] ??
                  'Checklist item';
              final isBefore = proof.stage == api.ProofStage.before;
              final status = switch ((proof.stage, proof.status)) {
                (api.ProofStage.before, _) =>
                  linkedBeforeIds.contains(proof.id)
                      ? 'Before photo linked'
                      : 'Before photo saved',
                (_, api.ProofStatus.pending) => 'Pending review',
                (_, api.ProofStatus.approved) => 'Approved',
                (_, api.ProofStatus.rejected) => 'Rejected',
              };
              return Card(
                child: ListTile(
                  leading: isBefore
                      ? const Icon(Icons.photo_outlined)
                      : switch (proof.status) {
                          api.ProofStatus.pending => const Icon(
                            Icons.schedule,
                            color: Color(0xFF815000),
                          ),
                          api.ProofStatus.approved => const Icon(
                            Icons.check_circle_outline,
                            color: Color(0xFF16704F),
                          ),
                          api.ProofStatus.rejected => const Icon(
                            Icons.cancel_outlined,
                            color: Color(0xFFAD352B),
                          ),
                        },
                  title: Text(title),
                  subtitle: Text(
                    [
                      'Evidence #${proof.id} · $status',
                      if (proof.beforeProofId case final beforeId?)
                        'After photo · Before evidence #$beforeId',
                      if (proof.reviewNote case final note?
                          when note.isNotEmpty)
                        note,
                    ].join('\n'),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => _WorkerProofPhoto(proofId: proof.id),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _WorkerProofPhoto extends ConsumerStatefulWidget {
  const _WorkerProofPhoto({required this.proofId});
  final int proofId;

  @override
  ConsumerState<_WorkerProofPhoto> createState() => _WorkerProofPhotoState();
}

class _WorkerProofPhotoState extends ConsumerState<_WorkerProofPhoto> {
  NetworkImage? _cachedImage;
  int _generation = 0;
  late Future<NetworkImage> _photo = _load();

  Future<NetworkImage> _load() async {
    final generation = ++_generation;
    final photo = await ref
        .read(liveEvidenceRepositoryProvider)
        .getPhoto(widget.proofId);
    if (!photo.expiresAt.isAfter(DateTime.now())) {
      throw const WorkerFailure('The photo link expired. Request a new link.');
    }
    final image = NetworkImage(
      photo.url.toString(),
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
    );
    if (mounted && generation == _generation) _cachedImage = image;
    return image;
  }

  void _refresh() {
    _cachedImage?.evict();
    _cachedImage = null;
    setState(() {
      _photo = _load()..ignore();
    });
  }

  @override
  void dispose() {
    _cachedImage?.evict();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('Evidence #${widget.proofId}'),
      actions: [
        IconButton(
          tooltip: 'Refresh private photo',
          onPressed: _refresh,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: FutureBuilder<NetworkImage>(
      future: _photo,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _EvidenceRetry(
            message: _failureMessage(
              snapshot.error,
              'Could not open the private photo.',
            ),
            onRetry: _refresh,
          );
        }
        return Center(
          child: Image(
            image: snapshot.requireData,
            fit: BoxFit.contain,
            semanticLabel: 'Private evidence photo',
            errorBuilder: (_, _, _) => _EvidenceRetry(
              message: 'Could not load the photo. Request a fresh link.',
              onRetry: _refresh,
            ),
          ),
        );
      },
    ),
  );
}

String _failureMessage(Object? error, String fallback) =>
    error is WorkerFailure ? error.message : fallback;

class _EvidenceRetry extends StatelessWidget {
  const _EvidenceRetry({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    ),
  );
}
