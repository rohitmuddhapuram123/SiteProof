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
    AsyncNotifierProvider<ContractorJobs, List<ContractorJob>>(
      ContractorJobs.new,
      dependencies: [contractorRepositoryProvider],
      retry: (_, _) => null,
    );

class ContractorJobs extends AsyncNotifier<List<ContractorJob>> {
  ContractorRepository get _repository =>
      ref.read(contractorRepositoryProvider);

  @override
  Future<List<ContractorJob>> build() =>
      ref.watch(contractorRepositoryProvider).listOwned();

  Future<ContractorJob> create(JobDraft draft) async {
    final job = await _repository.createJob(draft);
    if (ref.mounted) {
      state = AsyncData(List.unmodifiable([job, ...state.requireValue]));
    }
    return job;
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
    if (ref.mounted) {
      state = AsyncData(
        List.unmodifiable([
          for (final current in state.requireValue)
            current.id == jobId ? job : current,
        ]),
      );
    }
  }
}

final contractorJobProvider = Provider.family<ContractorJob?, String>(
  (ref, id) => ref
      .watch(contractorJobsProvider)
      .value
      ?.where((job) => job.id == id)
      .firstOrNull,
  dependencies: [contractorJobsProvider],
);
