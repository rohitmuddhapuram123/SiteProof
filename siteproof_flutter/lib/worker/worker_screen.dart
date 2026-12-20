// Match the Material widgets in the Serverpod authentication UI.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:siteproof_client/siteproof_client.dart' as api;

import 'capture_screen.dart';
import 'worker_models.dart';
import 'worker_proof_history.dart';
import 'worker_services.dart';

final evidenceCaptureProvider =
    Provider<Future<EvidencePhoto?> Function(BuildContext)>(
      (ref) =>
          (context) => Navigator.of(context).push<EvidencePhoto>(
            MaterialPageRoute(builder: (_) => const CaptureScreen()),
          ),
    );

class WorkerScreen extends ConsumerStatefulWidget {
  const WorkerScreen({super.key});

  @override
  ConsumerState<WorkerScreen> createState() => _WorkerScreenState();
}

class _WorkerScreenState extends ConsumerState<WorkerScreen> {
  final _code = TextEditingController();
  final _jobs = <String, WorkerJob>{};
  bool _joining = false;
  bool _fetching = false;
  String? _jobsError;
  WorkerJob? _failedJob;

  @override
  void initState() {
    super.initState();
    _loadLiveJobs();
  }

  Future<void> _loadLiveJobs({WorkerJob? open}) async {
    if (_fetching || _joining) return;
    setState(() {
      _fetching = true;
      _jobsError = null;
      _failedJob = null;
    });
    try {
      final repository = ref.read(liveWorkerRepositoryProvider);
      if (open != null) {
        final job = await repository.getJob(open.id);
        if (mounted) await _openJob(job);
      } else {
        final jobs = await repository.listJoined();
        if (!mounted) return;
        setState(() {
          _jobs.clear();
          _jobs.addEntries(jobs.map((job) => MapEntry(job.id, job)));
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _failedJob = open;
          _jobsError = error is WorkerFailure
              ? error.message
              : 'Could not load jobs or checklist. Try again.';
        });
      }
    } finally {
      if (mounted) setState(() => _fetching = false);
    }
  }

  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    if (_joining || _fetching) return;
    final code = _code.text.trim();
    if (code.isEmpty) {
      setState(() => _error = 'Enter a job code.');
      return;
    }
    setState(() {
      _joining = true;
      _error = null;
    });
    try {
      final job = await ref.read(liveWorkerRepositoryProvider).join(code);
      if (!mounted) return;
      _code.clear();
      setState(() => _jobs[job.id] = job);
      await _openJob(job);
    } on WorkerFailure catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not join the job. Try again.');
      }
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  Future<void> _openJob(WorkerJob job) async {
    _jobs[job.id] = job;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => _ChecklistScreen(
          job: job,
          onRefresh: (updated) {
            if (mounted) _jobs[updated.id] = updated;
          },
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _WorkerContent(
      children: [
        Text('Worker workspace', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text('Join a site job using the code from your contractor.'),
        const SizedBox(height: 24),
        Text('Join a job', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        TextField(
          key: const Key('worker_job_code'),
          controller: _code,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.go,
          autocorrect: false,
          onSubmitted: (_) => _join(),
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          decoration: InputDecoration(
            labelText: 'Job code',
            helperText: 'Enter the eight-character code from your contractor.',
            helperMaxLines: 2,
            errorText: _error,
            prefixIcon: const Icon(Icons.pin_outlined),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const Key('worker_join'),
          onPressed: _joining || _fetching ? null : _join,
          icon: const Icon(Icons.arrow_forward),
          label: Text(_joining ? 'Joining…' : 'Join job'),
        ),
        const SizedBox(height: 28),
        Text('Joined jobs', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        if (!_fetching)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: _joining
                  ? null
                  : () => _loadLiveJobs(open: _failedJob),
              child: Text(_jobsError == null ? 'Refresh jobs' : 'Retry'),
            ),
          ),
        if (_fetching) const LinearProgressIndicator(),
        if (_jobsError case final message?)
          Text(message, style: TextStyle(color: theme.colorScheme.error)),
        if (_jobs.isEmpty && !_fetching && _jobsError == null)
          const Text('Your jobs will appear here.'),
        for (final job in _jobs.values)
          Card(
            child: ListTile(
              title: Text(job.title),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (job.site.isNotEmpty) Text(job.site),
                  Text(
                    '${job.approvedCount} of ${job.itemCount} items approved',
                  ),
                ],
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: _fetching || _joining
                  ? null
                  : () => _loadLiveJobs(open: job),
            ),
          ),
      ],
    );
  }
}

class _ChecklistScreen extends ConsumerStatefulWidget {
  const _ChecklistScreen({
    required this.job,
    required this.onRefresh,
  });

  final WorkerJob job;
  final ValueChanged<WorkerJob> onRefresh;

  @override
  ConsumerState<_ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends ConsumerState<_ChecklistScreen> {
  late var _job = widget.job;
  bool _refreshing = false;
  bool _checkingArrival = false;
  bool _arrived = false;
  String? _refreshError;
  String? _arrivalError;

  Future<void> _refresh() async {
    if (_refreshing || _checkingArrival) return;
    setState(() {
      _refreshing = true;
      _refreshError = null;
    });
    try {
      final job = await ref.read(liveWorkerRepositoryProvider).getJob(_job.id);
      if (!mounted) return;
      setState(() {
        if (job.siteLocation != _job.siteLocation) {
          _arrived = false;
          _arrivalError = null;
        }
        _job = job;
      });
      widget.onRefresh(job);
    } catch (error) {
      if (mounted) {
        setState(
          () => _refreshError = error is WorkerFailure
              ? error.message
              : 'Could not refresh the checklist. Try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  Future<void> _openDirections(WorkerSite site) async {
    try {
      if (await ref.read(workerMapsLauncherProvider)(
        workerDirectionsUrl(site),
      )) {
        return;
      }
    } catch (_) {
      // The device or browser may block an external app.
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Google Maps. Try again.')),
      );
    }
  }

  Future<void> _checkArrival(WorkerSite site) async {
    if (_checkingArrival || _refreshing) return;
    setState(() {
      _checkingArrival = true;
      _arrived = false;
      _arrivalError = null;
    });
    try {
      final location = await ref.read(arrivalLocationProvider)(
        site.radiusMeters,
      );
      if (!mounted) return;
      verifyWorkerArrival(site, location);
      setState(() => _arrived = true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _arrivalError = error is WorkerFailure
              ? error.message
              : 'Could not check your location. Try again.';
        });
      }
    } finally {
      if (mounted) setState(() => _checkingArrival = false);
    }
  }

  void _openItem(ChecklistItem item, WorkerSite site) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => _EvidenceScreen(jobId: _job.id, site: site, item: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final job = _job;
    final theme = Theme.of(context);
    final completed = job.approvedCount;
    final site = job.siteLocation;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Site checklist'),
        actions: [
          IconButton(
            tooltip: 'Refresh checklist',
            onPressed: _refreshing || _checkingArrival ? null : _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _WorkerContent(
        children: [
          Text(job.title, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(job.site),
          if (site != null) ...[
            Text('Site radius · ${site.radiusMeters} m'),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () => _openDirections(site),
                icon: const Icon(Icons.directions_outlined),
                label: const Text('Get location on Google Maps'),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: _checkingArrival || _refreshing
                    ? null
                    : () => _checkArrival(site),
                icon: const Icon(Icons.my_location),
                label: Text(
                  _checkingArrival
                      ? 'Checking location…'
                      : "I've reached the destination",
                ),
              ),
            ),
            if (_arrived)
              const Text(
                'Arrival confirmed. Select a task to capture evidence.',
              ),
            if (_arrivalError case final message?)
              Text(message, style: TextStyle(color: theme.colorScheme.error)),
          ] else
            const Text(
              'Site location is unavailable. Refresh the checklist to try again.',
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => WorkerProofHistory(job: job),
                ),
              ),
              icon: const Icon(Icons.history),
              label: const Text('Evidence history'),
            ),
          ),
          if (_refreshing) const LinearProgressIndicator(),
          if (_refreshError case final message?)
            Text(message, style: TextStyle(color: theme.colorScheme.error)),
          const SizedBox(height: 20),
          Text('Checklist', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: job.items.isEmpty ? 0 : completed / job.items.length,
            semanticsLabel: 'Checklist progress',
          ),
          const SizedBox(height: 8),
          Text(
            '$completed of ${job.items.length} items approved',
          ),
          const SizedBox(height: 20),
          if (job.items.isEmpty)
            const Text('There are no checklist items yet.'),
          for (final item in job.items)
            Card(
              child: ListTile(
                leading: Icon(
                  item.isComplete
                      ? Icons.check_circle_outline
                      : Icons.radio_button_unchecked,
                ),
                title: Text(item.title),
                subtitle: Text(
                  item.isComplete ? 'Approved' : 'Photo and location required',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: _arrived && !_refreshing && site != null
                    ? () => _openItem(item, site)
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}

class _EvidenceScreen extends ConsumerStatefulWidget {
  const _EvidenceScreen({
    required this.jobId,
    required this.site,
    required this.item,
  });

  final String jobId;
  final WorkerSite site;
  final ChecklistItem item;

  @override
  ConsumerState<_EvidenceScreen> createState() => _EvidenceScreenState();
}

class _EvidenceScreenState extends ConsumerState<_EvidenceScreen> {
  late final bool _pairing = ref.read(pairedEvidenceEnabledProvider);
  api.ProofView? _before;
  bool _needsPairRefresh = false;
  EvidencePhoto? _photo;
  WorkerUploadAttempt _upload = WorkerUploadAttempt();
  String? _confirmed;
  EvidenceLocation? _location;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (_pairing) _loadPair();
  }

  Future<void> _loadPair() async {
    if (_busy) return;
    setState(() {
      _needsPairRefresh = true;
      _photo = null;
      _location = null;
      _confirmed = null;
    });
    await _perform(() async {
      final before = await ref
          .read(liveEvidenceRepositoryProvider)
          .findOpenBeforeProof(widget.jobId, widget.item.id);
      if (!mounted) return;
      setState(() {
        _before = before;
        _needsPairRefresh = false;
        _confirmed = before == null
            ? null
            : 'Before photo saved · Evidence #${before.id}';
      });
    }, 'Could not recover saved evidence. Try again.');
  }

  Future<void> _capture() async {
    if (_busy || _needsPairRefresh) return;
    await _perform(() async {
      final photo = await ref.read(evidenceCaptureProvider)(context);
      if (!mounted || photo == null) return;
      setState(() {
        _photo = photo;
        _location = null;
        _upload = WorkerUploadAttempt(
          stage: !_pairing
              ? null
              : _before == null
              ? api.ProofStage.before
              : api.ProofStage.after,
          beforeProofId: _before?.id,
        );
        _confirmed = null;
      });
    }, 'Could not open the camera.');
  }

  Future<void> _locate() async {
    if (_busy) return;
    setState(() => _location = null);
    await _perform(() async {
      final location = _pairing
          ? await ref.read(arrivalLocationProvider)(widget.site.radiusMeters)
          : await ref.read(evidenceLocationProvider)();
      if (!mounted) return;
      if (_pairing) verifyWorkerArrival(widget.site, location);
      final maxAccuracy = workerGpsAccuracyLimit(widget.site.radiusMeters);
      if (location.accuracy > maxAccuracy) {
        throw WorkerFailure(
          'GPS accuracy is ±${location.accuracy.ceil()} m. Move to an open area and retry for ±$maxAccuracy m or better.',
        );
      }
      setState(() => _location = location);
    }, 'Could not obtain a location.');
  }

  Future<void> _submit(EvidencePhoto photo, EvidenceLocation location) async {
    if (_busy || _needsPairRefresh) return;
    await _perform(() async {
      final proof = await ref
          .read(liveEvidenceRepositoryProvider)
          .submit(_upload, widget.item, photo, location);
      if (!mounted) return;
      setState(() {
        if (proof.stage == api.ProofStage.before) {
          _before = proof;
          _confirmed = 'Before photo saved · Evidence #${proof.id}';
        } else {
          _before = null;
          _confirmed =
              'Evidence #${proof.id} · ${proof.status.name}. You can capture another photo for this task.';
        }
        _photo = null;
        _location = null;
        _upload = WorkerUploadAttempt();
      });
    }, 'Could not confirm the submission. Retry with the same photo.');
  }

  Future<void> _perform(Future<void> Function() action, String fallback) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on WorkerFailure catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          if (error.refreshEvidence) _needsPairRefresh = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _error = fallback);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final photo = _photo;
    final location = _location;
    final theme = Theme.of(context);
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: const Text('Evidence')),
        body: _WorkerContent(
          children: [
            Text(widget.item.title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 16),
            if (_confirmed case final message?) Text(message),
            if (_pairing && !_needsPairRefresh)
              Text(
                _before == null
                    ? 'Capture the existing condition before work or corrective work starts.'
                    : 'Capture the after photo when the work is complete.',
              ),
            if (_needsPairRefresh && !_busy)
              OutlinedButton(
                onPressed: _loadPair,
                child: const Text('Refresh saved evidence'),
              ),
            if (photo != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.memory(
                  photo.jpeg,
                  height: 240,
                  fit: BoxFit.contain,
                  semanticLabel: 'Captured evidence photo',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${(photo.jpeg.length / 1024).toStringAsFixed(1)} KB · JPEG',
              ),
              Text('${photo.jpeg.lengthInBytes} bytes'),
              Text('Captured ${photo.capturedAt.toIso8601String()}'),
              const SizedBox(height: 12),
            ],
            OutlinedButton.icon(
              onPressed: _busy || _needsPairRefresh ? null : _capture,
              icon: const Icon(Icons.camera_alt_outlined),
              label: Text(
                photo != null
                    ? 'Retake photo'
                    : !_pairing
                    ? 'Open camera'
                    : _before == null
                    ? 'Capture before photo'
                    : 'Capture after photo',
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _busy || _needsPairRefresh || photo == null
                  ? null
                  : _locate,
              icon: const Icon(Icons.my_location),
              label: Text(
                location == null ? 'Get current location' : 'Refresh location',
              ),
            ),
            if (location != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Location attached · accuracy ±${location.accuracy.ceil()} m',
                ),
              ),
            if (location != null) ...[
              Text(
                '${location.latitude.toStringAsFixed(6)}, ${location.longitude.toStringAsFixed(6)}',
              ),
              Text('GPS fix ${location.recordedAt.toIso8601String()}'),
            ],
            if (_busy) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],
            if (_error case final message?)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  message,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed:
                  _busy ||
                      _needsPairRefresh ||
                      photo == null ||
                      location == null
                  ? null
                  : () => _submit(photo, location),
              icon: const Icon(Icons.cloud_upload_outlined),
              label: Text(
                !_pairing
                    ? 'Upload evidence'
                    : _before == null
                    ? 'Save before photo'
                    : 'Submit after photo',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkerContent extends StatelessWidget {
  const _WorkerContent({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}
