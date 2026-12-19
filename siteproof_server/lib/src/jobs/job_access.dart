import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart'
    show AuthenticationInfoAuthUserId;

import '../generated/protocol.dart';

abstract final class JobAccess {
  static UuidValue authenticatedUserId(
    Session session, {
    String unavailableMessage = 'This record is unavailable.',
  }) {
    final userId = session.authenticated?.authUserId;
    if (userId == null) throw notFoundOrForbidden(unavailableMessage);
    return userId;
  }

  static Future<JobRole> requireRole(
    Session session,
    Job job,
    UuidValue userId, {
    String unavailableMessage = 'This record is unavailable.',
  }) async {
    if (job.contractorUserId == userId) return JobRole.contractor;
    if (await hasMembership(session, job.id!, userId)) return JobRole.worker;
    throw notFoundOrForbidden(unavailableMessage);
  }

  static Future<bool> hasMembership(
    Session session,
    int jobId,
    UuidValue userId,
  ) async {
    final membership = await JobMembership.db.findFirstRow(
      session,
      where: (membership) =>
          membership.jobId.equals(jobId) &
          membership.workerUserId.equals(userId),
    );
    return membership != null;
  }

  static SiteProofException notFoundOrForbidden([
    String message = 'This record is unavailable.',
  ]) => SiteProofException(
    code: SiteProofErrorCode.notFoundOrForbidden,
    message: message,
  );
}
