import 'package:flutter_test/flutter_test.dart';
import 'package:siteproof/features/contractor/contractor_repository.dart';
import 'package:siteproof/features/contractor/serverpod_contractor_repository.dart';
import 'package:siteproof_client/siteproof_client.dart' as api;

void main() {
  late _JobEndpoint endpoint;
  late ServerpodContractorRepository repository;

  setUp(() {
    endpoint = _JobEndpoint();
    repository = ServerpodContractorRepository(endpoint);
  });

  test(
    'lists contractor pages and maps server progress and review counts',
    () async {
      final first = await repository.listOwnedPage();
      final second = await repository.listOwnedPage(
        beforeId: first.nextBeforeId,
      );

      expect(endpoint.lists.map((request) => request.role), [
        api.JobRole.contractor,
        api.JobRole.contractor,
      ]);
      expect(endpoint.lists.map((request) => request.page?.beforeId), [
        null,
        12,
      ]);
      expect(first.items.single, isA<ContractorJobSummary>());
      expect(first.items.single.id, '12');
      expect(first.items.single.description, 'Service entrance');
      expect(first.items.single.completedCount, 1);
      expect(first.items.single.totalCount, 3);
      expect(first.items.single.completionFraction, .33);
      expect(first.items.single.pendingCount, 4);
      expect(second.items.single.id, '7');
      expect(second.nextBeforeId, isNull);
    },
  );

  test(
    'reads details and the current checklist with server completion',
    () async {
      final job = await repository.getJob('12');

      expect(endpoint.detailIds, [12]);
      expect(endpoint.checklistIds, [12]);
      expect(job.joinCode, 'ABC234XY');
      expect(job.site.latitude, 17.5);
      expect(job.site.longitude, 78.4);
      expect(job.site.radiusMetres, 75);
      expect(job.checklist.map((item) => item.id), ['32', '81', '94']);
      expect(job.completedItemIds, {'32', '81'});
      expect(job.completedCount, 2);
      expect(job.totalCount, 3);
      expect(job.completionFraction, .66);
      expect(job.pendingCount, 4);
      expect(job.evidence, isEmpty);
    },
  );

  test(
    'reuses an ambiguous create UUID and uses a new UUID for a new draft',
    () async {
      endpoint.failNextCreate = true;
      await expectLater(
        repository.createJob(_draft()),
        throwsA(isA<ContractorFailure>()),
      );
      final other = await repository.createJob(_draft(title: 'Side gate'));
      final recovered = await repository.createJob(_draft());
      await repository.createJob(_draft());

      final [first, changed, retry, newCreate] = endpoint.creates;
      expect(first.requestId, retry.requestId);
      expect(changed.requestId, isNot(first.requestId));
      expect(newCreate.requestId, isNot(first.requestId));
      expect(first.title, 'North gate');
      expect(first.siteDescription, 'Service entrance');
      expect(first.latitude, 17.5);
      expect(first.longitude, 78.4);
      expect(first.radiusMeters, 75);
      expect(first.checklistTitles, ['Inspect latch', 'Photograph sign']);
      expect(other.joinCode, 'ABC234XY');
      expect(recovered.evidence, isEmpty);
    },
  );

  test(
    'rejects a fractional radius and presents typed API errors safely',
    () async {
      await expectLater(
        repository.createJob(_draft(radius: 75.5)),
        throwsA(
          isA<ContractorFailure>().having(
            (error) => error.message,
            'message',
            contains('whole number'),
          ),
        ),
      );
      expect(endpoint.creates, isEmpty);

      endpoint.failure = api.SiteProofException(
        code: api.SiteProofErrorCode.invalidInput,
        message: 'Use a job title from 1 to 100 characters.',
      );
      await expectLater(
        repository.createJob(_draft()),
        throwsA(
          isA<ContractorFailure>().having(
            (error) => error.message,
            'message',
            startsWith('Use a job title'),
          ),
        ),
      );

      endpoint.failure = api.SiteProofException(
        code: api.SiteProofErrorCode.notFoundOrForbidden,
        message: 'Server detail',
      );
      await expectLater(
        repository.getJob('12'),
        throwsA(
          isA<ContractorFailure>().having(
            (error) => error.message,
            'message',
            'This job is unavailable to your account.',
          ),
        ),
      );
      expect(endpoint.checklistIds, isEmpty);

      endpoint.failure = api.ServerpodClientUnauthorized();
      await expectLater(
        repository.listOwnedPage(),
        throwsA(
          isA<ContractorFailure>().having(
            (error) => error.message,
            'message',
            contains('Sign in again'),
          ),
        ),
      );
    },
  );
}

JobDraft _draft({String title = ' North gate ', double radius = 75}) =>
    JobDraft(
      title: title,
      description: ' Service entrance ',
      latitude: 17.5,
      longitude: 78.4,
      radiusMetres: radius,
      checklistTitles: [' Inspect latch ', ' Photograph sign '],
    );

class _JobEndpoint extends api.EndpointJob {
  _JobEndpoint() : super(api.Client('http://localhost:8080/'));

  final lists = <api.GetMyJobsRequest>[];
  final creates = <api.CreateJobRequest>[];
  final detailIds = <int>[];
  final checklistIds = <int>[];
  bool failNextCreate = false;
  Object? failure;

  @override
  Future<api.JobPage> getMyJobs(api.GetMyJobsRequest request) async {
    lists.add(request);
    if (failure case final error?) throw error;
    final first = request.page?.beforeId == null;
    return api.JobPage(
      items: [_summary(first ? 12 : 7)],
      nextBeforeId: first ? 12 : null,
    );
  }

  @override
  Future<api.JobDetails> createJob(api.CreateJobRequest request) async {
    creates.add(request);
    if (failure case final error?) throw error;
    if (failNextCreate) {
      failNextCreate = false;
      throw api.ServerpodClientNetworkException('Response lost');
    }
    return _details(12);
  }

  @override
  Future<api.JobDetails> getJobDetails(api.JobIdRequest request) async {
    detailIds.add(request.jobId);
    if (failure case final error?) throw error;
    return _details(request.jobId);
  }

  @override
  Future<api.ChecklistView> getChecklist(api.JobIdRequest request) async {
    checklistIds.add(request.jobId);
    return api.ChecklistView(
      jobId: request.jobId,
      items: [
        _item(94, 2, false),
        _item(32, 0, true),
        _item(81, 1, true),
      ],
      progress: api.JobProgress(approvedItems: 2, totalItems: 3, percent: 66),
    );
  }

  api.JobDetails _details(int id) => api.JobDetails(
    job: _summary(id),
    latitude: 17.5,
    longitude: 78.4,
    radiusMeters: 75,
    joinCode: 'ABC234XY',
    items: [_item(32, 0, false)],
  );

  api.ChecklistItemView _item(int id, int position, bool isComplete) =>
      api.ChecklistItemView(
        id: id,
        title: 'Checklist item ${position + 1}',
        position: position,
        isComplete: isComplete,
      );

  api.JobSummary _summary(int id) => api.JobSummary(
    id: id,
    title: 'North gate',
    siteDescription: 'Service entrance',
    role: api.JobRole.contractor,
    createdAt: DateTime.utc(2026),
    progress: api.JobProgress(approvedItems: 1, totalItems: 3, percent: 33),
    pendingReviewCount: 4,
  );
}
