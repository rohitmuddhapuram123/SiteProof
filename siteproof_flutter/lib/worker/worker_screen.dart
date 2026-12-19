// Match the Material widgets in the Serverpod authentication UI.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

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

class _WorkerSession {
  final jobs = <String, WorkerJob>{};
  final submitted = <String, Set<String>>{};
}

final _demoWorkerSessionProvider = Provider((ref) => _WorkerSession());

class WorkerScreen extends ConsumerStatefulWidget {
  const WorkerScreen({super.key, this.demo = false});

  final bool demo;

  @override
  ConsumerState<WorkerScreen> createState() => _WorkerScreenState();
}

class _WorkerScreenState extends ConsumerState<WorkerScreen> {
  final _code = TextEditingController();
  late final _session = widget.demo
      ? ref.read(_demoWorkerSessionProvider)
      : _WorkerSession();
  Map<String, WorkerJob> get _jobs => _session.jobs;
  Map<String, Set<String>> get _submitted => _session.submitted;
  bool _joining = false;
  bool _fetching = false;
  String? _jobsError;
  WorkerJob? _failedJob;

  @override
  void initState() {
    super.initState();
    if (!widget.demo) _loadLiveJobs();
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
      final job = await ref
          .read(workerRepositoryProvider(widget.demo))
          .join(code);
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
    if (!widget.demo) _jobs[job.id] = job;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => _ChecklistScreen(
          job: job,
          demo: widget.demo,
          submitted: _submitted.putIfAbsent(job.id, () => <String>{}),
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
        Text(
          widget.demo
              ? 'Demo mode · Photos and locations stay in this app session.'
              : 'Join a site job using the code from your contractor.',
        ),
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
            helperText: widget.demo
                ? 'Demo code: ${DemoWorkerRepository.code}'
                : null,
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
        if (!widget.demo && !_fetching)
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
              subtitle: Text(
                widget.demo
                    ? '${_submitted[job.id]?.length ?? 0} of ${job.items.length} items submitted'
                    : '${job.approvedCount} of ${job.itemCount} items approved',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: _fetching || _joining
                  ? null
                  : () =>
                        widget.demo ? _openJob(job) : _loadLiveJobs(open: job),
            ),
          ),
      ],
    );
  }
}

class _ChecklistScreen extends ConsumerStatefulWidget {
  const _ChecklistScreen({
    required this.job,
    required this.submitted,
    required this.demo,
    required this.onRefresh,
  });

  final WorkerJob job;
  final Set<String> submitted;
  final ValueChanged<WorkerJob> onRefresh;
  final bool demo;

  @override
  ConsumerState<_ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends ConsumerState<_ChecklistScreen> {
  late var _job = widget.job;
  bool _refreshing = false;
  String? _refreshError;

  Future<void> _refresh() async {
    if (_refreshing) return;
    setState(() {
      _refreshing = true;
      _refreshError = null;
    });
    try {
      final job = await ref.read(liveWorkerRepositoryProvider).getJob(_job.id);
      if (!mounted) return;
      setState(() => _job = job);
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

  Future<void> _openItem(ChecklistItem item) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            _EvidenceScreen(job: _job, item: item, demo: widget.demo),
      ),
    );
    if (mounted && saved == true) {
      setState(() => widget.submitted.add(item.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final job = _job;
    final theme = Theme.of(context);
    final completed = widget.demo ? widget.submitted.length : job.approvedCount;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Site checklist'),
        actions: [
          if (!widget.demo)
            IconButton(
              tooltip: 'Refresh checklist',
              onPressed: _refreshing ? null : _refresh,
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
      body: _WorkerContent(
        children: [
          Text(job.title, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(job.site),
          if (widget.demo) const Text('Demo checklist'),
          if (!widget.demo)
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
          LinearProgressIndicator(
            value: job.items.isEmpty ? 0 : completed / job.items.length,
            semanticsLabel: 'Checklist progress',
          ),
          const SizedBox(height: 8),
          Text(
            '$completed of ${job.items.length} items ${widget.demo ? 'submitted' : 'approved'}',
          ),
          const SizedBox(height: 20),
          if (job.items.isEmpty)
            const Text('There are no checklist items yet.'),
          for (final item in job.items)
            Card(
              child: ListTile(
                leading: Icon(
                  (widget.demo
                          ? widget.submitted.contains(item.id)
                          : item.isComplete)
                      ? Icons.check_circle_outline
                      : Icons.radio_button_unchecked,
                ),
                title: Text(item.title),
                subtitle: Text(
                  widget.demo && widget.submitted.contains(item.id)
                      ? 'Saved in demo'
                      : item.isComplete
                      ? 'Approved'
                      : 'Photo and location required',
                ),
                trailing: const Icon(Icons.chevron_right),
                enabled: !widget.submitted.contains(item.id),
                onTap: () => _openItem(item),
              ),
            ),
        ],
      ),
    );
  }
}

class _EvidenceScreen extends ConsumerStatefulWidget {
  const _EvidenceScreen({
    required this.job,
    required this.item,
    required this.demo,
  });

  final WorkerJob job;
  final ChecklistItem item;
  final bool demo;

  @override
  ConsumerState<_EvidenceScreen> createState() => _EvidenceScreenState();
}

class _EvidenceScreenState extends ConsumerState<_EvidenceScreen> {
  EvidencePhoto? _photo;
  WorkerUploadAttempt _upload = WorkerUploadAttempt();
  String? _confirmed;
  EvidenceLocation? _location;
  bool _busy = false;
  String? _error;

  Future<void> _capture() async {
    if (_busy) return;
    await _perform(() async {
      final photo = await ref.read(evidenceCaptureProvider)(context);
      if (!mounted || photo == null) return;
      setState(() {
        _photo = photo;
        _location = null;
        _upload = WorkerUploadAttempt();
        _confirmed = null;
      });
    }, 'Could not open the camera.');
  }

  Future<void> _locate() async {
    if (_busy) return;
    setState(() => _location = null);
    await _perform(() async {
      final location = await ref.read(evidenceLocationProvider)();
      if (!mounted) return;
      final maxAccuracy = math.min(30, widget.job.radiusMeters ?? 30);
      if (!widget.demo && location.accuracy > maxAccuracy) {
        throw WorkerFailure(
          'GPS accuracy is ±${location.accuracy.ceil()} m. Move to an open area and retry for ±$maxAccuracy m or better.',
        );
      }
      setState(() => _location = location);
    }, 'Could not obtain a location.');
  }

  Future<void> _submit(EvidencePhoto photo, EvidenceLocation location) async {
    if (_busy) return;
    await _perform(() async {
      if (widget.demo) {
        await ref
            .read(workerRepositoryProvider(true))
            .submit(widget.job, widget.item, photo, location);
        if (mounted) Navigator.of(context).pop(true);
        return;
      }
      final proof = await ref
          .read(liveEvidenceRepositoryProvider)
          .submit(_upload, widget.item, photo, location);
      if (!mounted) return;
      setState(() {
        _confirmed =
            'Evidence #${proof.id} · ${proof.status.name}. You can capture another photo for this task.';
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
      if (mounted) setState(() => _error = error.message);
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
            if (widget.demo)
              const Text('Demo evidence stays here. Location is unverified.'),
            const SizedBox(height: 16),
            if (_confirmed case final message?) Text(message),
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
              if (!widget.demo) ...[
                Text('${photo.jpeg.lengthInBytes} bytes'),
                Text('Captured ${photo.capturedAt.toIso8601String()}'),
              ],
              const SizedBox(height: 12),
            ],
            OutlinedButton.icon(
              onPressed: _busy ? null : _capture,
              icon: const Icon(Icons.camera_alt_outlined),
              label: Text(photo == null ? 'Open camera' : 'Retake photo'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _busy || photo == null ? null : _locate,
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
            if (!widget.demo && location != null) ...[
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
              onPressed: _busy || photo == null || location == null
                  ? null
                  : () => _submit(photo, location),
              icon: Icon(
                widget.demo ? Icons.check : Icons.cloud_upload_outlined,
              ),
              label: Text(
                widget.demo ? 'Save demo evidence' : 'Upload evidence',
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
