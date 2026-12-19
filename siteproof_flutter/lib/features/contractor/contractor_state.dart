import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'contractor_repository.dart';

final demoRepositoryProvider = Provider<FixtureContractorRepository>(
  (ref) => FixtureContractorRepository(),
);

final contractorRepositoryProvider = Provider<ContractorRepository>(
  (ref) => ref.watch(demoRepositoryProvider),
  dependencies: const [],
);

final contractorJobsProvider =
    AsyncNotifierProvider<ContractorJobs, ContractorJobsPage>(
      ContractorJobs.new,
      dependencies: [contractorRepositoryProvider],
      retry: (_, _) => null,
    );

class ContractorJobs extends AsyncNotifier<ContractorJobsPage> {
  ContractorRepository get _repository =>
      ref.read(contractorRepositoryProvider);

  @override
  Future<ContractorJobsPage> build() =>
      ref.watch(contractorRepositoryProvider).listOwnedPage();

  Future<void> loadMore() async {
    final beforeId = state.requireValue.nextBeforeId;
    if (beforeId == null) return;
    final page = await _repository.listOwnedPage(beforeId: beforeId);
    if (!ref.mounted || state.value?.nextBeforeId != beforeId) return;
    final current = state.requireValue.items;
    final loadedIds = {for (final job in current) job.id};
    state = AsyncData(
      ContractorJobsPage(
        [...current, ...page.items.where((job) => !loadedIds.contains(job.id))],
        nextBeforeId: page.nextBeforeId,
      ),
    );
  }

  Future<ContractorJob> create(JobDraft draft) async {
    final job = await _repository.createJob(draft);
    if (ref.mounted && state.value != null) {
      final page = state.requireValue;
      state = AsyncData(
        ContractorJobsPage(
          [job, ...page.items.where((current) => current.id != job.id)],
          nextBeforeId: page.nextBeforeId,
        ),
      );
    }
    return job;
  }

  void updateJob(ContractorJob job) {
    final page = state.value;
    if (page == null) return;
    state = AsyncData(
      ContractorJobsPage([
        for (final current in page.items) current.id == job.id ? job : current,
      ], nextBeforeId: page.nextBeforeId),
    );
  }

  Future<void> review({
    required String jobId,
    required String evidenceId,
    required EvidenceReview decision,
    String? note,
  }) async {
    final job = await _repository.reviewEvidence(
      jobId: jobId,
      evidenceId: evidenceId,
      decision: decision,
      note: note,
    );
    if (ref.mounted) updateJob(job);
  }
}

final contractorJobProvider = Provider.family<ContractorJob?, String>(
  (ref, id) => ref
      .watch(contractorJobsProvider)
      .value
      ?.items
      .whereType<ContractorJob>()
      .where((job) => job.id == id)
      .firstOrNull,
  dependencies: [contractorJobsProvider],
);

final liveContractorJobProvider = FutureProvider.autoDispose
    .family<ContractorJob, String>(
      (ref, id) => ref.watch(contractorRepositoryProvider).getJob(id),
      dependencies: [contractorRepositoryProvider],
      retry: (_, _) => null,
    );

final liveEvidenceRepositoryProvider =
    Provider<LiveContractorEvidenceRepository>(
      (ref) =>
          ref.watch(contractorRepositoryProvider)
              as LiveContractorEvidenceRepository,
      dependencies: [contractorRepositoryProvider],
    );

typedef EvidenceQuery = ({String jobId, EvidenceReview? status});

final liveContractorProofsProvider = AsyncNotifierProvider.autoDispose
    .family<LiveContractorProofs, ContractorEvidencePage, EvidenceQuery>(
      LiveContractorProofs.new,
      dependencies: [liveEvidenceRepositoryProvider],
      retry: (_, _) => null,
    );

class LiveContractorProofs extends AsyncNotifier<ContractorEvidencePage> {
  LiveContractorProofs(this.query);

  final EvidenceQuery query;

  @override
  Future<ContractorEvidencePage> build() => ref
      .watch(liveEvidenceRepositoryProvider)
      .listEvidence(query.jobId, status: query.status);

  Future<void> loadMore() async {
    final current = state.requireValue;
    final cursor = current.nextBeforeId;
    if (cursor == null) return;
    final page = await ref
        .read(liveEvidenceRepositoryProvider)
        .listEvidence(
          query.jobId,
          status: query.status,
          beforeId: cursor,
        );
    if (!ref.mounted || state.value != current) return;
    final ids = {for (final item in current.items) item.id};
    state = AsyncData((
      items: [
        ...current.items,
        ...page.items.where((item) => !ids.contains(item.id)),
      ],
      nextBeforeId: page.nextBeforeId,
    ));
  }
}
