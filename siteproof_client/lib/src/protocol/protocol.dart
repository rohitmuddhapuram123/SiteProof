/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'evidence/dto/get_job_proofs_request.dart' as _ieoqi3wt;
import 'evidence/dto/prepare_upload_request.dart' as _i1lojf0a;
import 'evidence/dto/proof_id_request.dart' as _iwxsl0ma;
import 'evidence/dto/proof_page.dart' as _iro80mtm;
import 'evidence/dto/proof_photo_url.dart' as _ii2k9uvw;
import 'evidence/dto/proof_stage.dart' as _inht21cq;
import 'evidence/dto/proof_status.dart' as _imewl9l3;
import 'evidence/dto/proof_view.dart' as _i1opoov6;
import 'evidence/dto/review_decision.dart' as _i4t6pfqu;
import 'evidence/dto/review_proof_request.dart' as _il9xogmj;
import 'evidence/dto/submit_proof_request.dart' as _iilro6up;
import 'evidence/dto/upload_ticket.dart' as _iib6dcwh;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'jobs/dto/checklist_item_view.dart' as _ifum8v56;
import 'jobs/dto/checklist_view.dart' as _is5hklg0;
import 'jobs/dto/create_job_request.dart' as _i2ze996s;
import 'jobs/dto/get_my_jobs_request.dart' as _ib97tw5u;
import 'jobs/dto/job_details.dart' as _ieqabdug;
import 'jobs/dto/job_id_request.dart' as _i3vdrt1u;
import 'jobs/dto/job_page.dart' as _ias2f0ur;
import 'jobs/dto/job_progress.dart' as _i9h8uqf5;
import 'jobs/dto/job_role.dart' as _i3daktnb;
import 'jobs/dto/job_summary.dart' as _iv1x15uy;
import 'jobs/dto/join_job_request.dart' as _iypl3lir;
import 'shared/page_request.dart' as _iclwdook;
import 'shared/siteproof_error_code.dart' as _ibpqu2xo;
import 'shared/siteproof_exception.dart' as _ii2iq2vs;
export 'evidence/dto/get_job_proofs_request.dart';
export 'evidence/dto/prepare_upload_request.dart';
export 'evidence/dto/proof_id_request.dart';
export 'evidence/dto/proof_page.dart';
export 'evidence/dto/proof_photo_url.dart';
export 'evidence/dto/proof_stage.dart';
export 'evidence/dto/proof_status.dart';
export 'evidence/dto/proof_view.dart';
export 'evidence/dto/review_decision.dart';
export 'evidence/dto/review_proof_request.dart';
export 'evidence/dto/submit_proof_request.dart';
export 'evidence/dto/upload_ticket.dart';
export 'greetings/greeting.dart';
export 'jobs/dto/checklist_item_view.dart';
export 'jobs/dto/checklist_view.dart';
export 'jobs/dto/create_job_request.dart';
export 'jobs/dto/get_my_jobs_request.dart';
export 'jobs/dto/job_details.dart';
export 'jobs/dto/job_id_request.dart';
export 'jobs/dto/job_page.dart';
export 'jobs/dto/job_progress.dart';
export 'jobs/dto/job_role.dart';
export 'jobs/dto/job_summary.dart';
export 'jobs/dto/join_job_request.dart';
export 'shared/page_request.dart';
export 'shared/siteproof_error_code.dart';
export 'shared/siteproof_exception.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_ieoqi3wt.GetJobProofsRequest>,
          _isc.getType<_i1lojf0a.PrepareUploadRequest>,
          _isc.getType<_iwxsl0ma.ProofIdRequest>,
          _isc.getType<_iro80mtm.ProofPage>,
          _isc.getType<_ii2k9uvw.ProofPhotoUrl>,
          _isc.getType<_inht21cq.ProofStage>,
          _isc.getType<_imewl9l3.ProofStatus>,
          _isc.getType<_i1opoov6.ProofView>,
          _isc.getType<_i4t6pfqu.ReviewDecision>,
          _isc.getType<_il9xogmj.ReviewProofRequest>,
          _isc.getType<_iilro6up.SubmitProofRequest>,
          _isc.getType<_iib6dcwh.UploadTicket>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_ifum8v56.ChecklistItemView>,
          _isc.getType<_is5hklg0.ChecklistView>,
          _isc.getType<_i2ze996s.CreateJobRequest>,
          _isc.getType<_ib97tw5u.GetMyJobsRequest>,
          _isc.getType<_ieqabdug.JobDetails>,
          _isc.getType<_i3vdrt1u.JobIdRequest>,
          _isc.getType<_ias2f0ur.JobPage>,
          _isc.getType<_i9h8uqf5.JobProgress>,
          _isc.getType<_i3daktnb.JobRole>,
          _isc.getType<_iv1x15uy.JobSummary>,
          _isc.getType<_iypl3lir.JoinJobRequest>,
          _isc.getType<_iclwdook.PageRequest>,
          _isc.getType<_ibpqu2xo.SiteProofErrorCode>,
          _isc.getType<_ii2iq2vs.SiteProofException>,
          _isc.getType<_ieoqi3wt.GetJobProofsRequest?>,
          _isc.getType<_i1lojf0a.PrepareUploadRequest?>,
          _isc.getType<_iwxsl0ma.ProofIdRequest?>,
          _isc.getType<_iro80mtm.ProofPage?>,
          _isc.getType<_ii2k9uvw.ProofPhotoUrl?>,
          _isc.getType<_inht21cq.ProofStage?>,
          _isc.getType<_imewl9l3.ProofStatus?>,
          _isc.getType<_i1opoov6.ProofView?>,
          _isc.getType<_i4t6pfqu.ReviewDecision?>,
          _isc.getType<_il9xogmj.ReviewProofRequest?>,
          _isc.getType<_iilro6up.SubmitProofRequest?>,
          _isc.getType<_iib6dcwh.UploadTicket?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_ifum8v56.ChecklistItemView?>,
          _isc.getType<_is5hklg0.ChecklistView?>,
          _isc.getType<_i2ze996s.CreateJobRequest?>,
          _isc.getType<_ib97tw5u.GetMyJobsRequest?>,
          _isc.getType<_ieqabdug.JobDetails?>,
          _isc.getType<_i3vdrt1u.JobIdRequest?>,
          _isc.getType<_ias2f0ur.JobPage?>,
          _isc.getType<_i9h8uqf5.JobProgress?>,
          _isc.getType<_i3daktnb.JobRole?>,
          _isc.getType<_iv1x15uy.JobSummary?>,
          _isc.getType<_iypl3lir.JoinJobRequest?>,
          _isc.getType<_iclwdook.PageRequest?>,
          _isc.getType<_ibpqu2xo.SiteProofErrorCode?>,
          _isc.getType<_ii2iq2vs.SiteProofException?>,
          _isc.getType<List<_i1opoov6.ProofView>>,
          _isc.getType<List<_ifum8v56.ChecklistItemView>>,
          _isc.getType<List<String>>,
          _isc.getType<List<_iv1x15uy.JobSummary>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'GetJobProofsRequest',
          'PrepareUploadRequest',
          'ProofIdRequest',
          'ProofPage',
          'ProofPhotoUrl',
          'ProofStage',
          'ProofStatus',
          'ProofView',
          'ReviewDecision',
          'ReviewProofRequest',
          'SubmitProofRequest',
          'UploadTicket',
          'Greeting',
          'ChecklistItemView',
          'ChecklistView',
          'CreateJobRequest',
          'GetMyJobsRequest',
          'JobDetails',
          'JobIdRequest',
          'JobPage',
          'JobProgress',
          'JobRole',
          'JobSummary',
          'JoinJobRequest',
          'PageRequest',
          'SiteProofErrorCode',
          'SiteProofException',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _ieoqi3wt.GetJobProofsRequest) {
      return _ieoqi3wt.GetJobProofsRequest.fromJson(data) as T;
    }
    if (t == _i1lojf0a.PrepareUploadRequest) {
      return _i1lojf0a.PrepareUploadRequest.fromJson(data) as T;
    }
    if (t == _iwxsl0ma.ProofIdRequest) {
      return _iwxsl0ma.ProofIdRequest.fromJson(data) as T;
    }
    if (t == _iro80mtm.ProofPage) {
      return _iro80mtm.ProofPage.fromJson(data) as T;
    }
    if (t == _ii2k9uvw.ProofPhotoUrl) {
      return _ii2k9uvw.ProofPhotoUrl.fromJson(data) as T;
    }
    if (t == _inht21cq.ProofStage) {
      return _inht21cq.ProofStage.fromJson(data) as T;
    }
    if (t == _imewl9l3.ProofStatus) {
      return _imewl9l3.ProofStatus.fromJson(data) as T;
    }
    if (t == _i1opoov6.ProofView) {
      return _i1opoov6.ProofView.fromJson(data) as T;
    }
    if (t == _i4t6pfqu.ReviewDecision) {
      return _i4t6pfqu.ReviewDecision.fromJson(data) as T;
    }
    if (t == _il9xogmj.ReviewProofRequest) {
      return _il9xogmj.ReviewProofRequest.fromJson(data) as T;
    }
    if (t == _iilro6up.SubmitProofRequest) {
      return _iilro6up.SubmitProofRequest.fromJson(data) as T;
    }
    if (t == _iib6dcwh.UploadTicket) {
      return _iib6dcwh.UploadTicket.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _ifum8v56.ChecklistItemView) {
      return _ifum8v56.ChecklistItemView.fromJson(data) as T;
    }
    if (t == _is5hklg0.ChecklistView) {
      return _is5hklg0.ChecklistView.fromJson(data) as T;
    }
    if (t == _i2ze996s.CreateJobRequest) {
      return _i2ze996s.CreateJobRequest.fromJson(data) as T;
    }
    if (t == _ib97tw5u.GetMyJobsRequest) {
      return _ib97tw5u.GetMyJobsRequest.fromJson(data) as T;
    }
    if (t == _ieqabdug.JobDetails) {
      return _ieqabdug.JobDetails.fromJson(data) as T;
    }
    if (t == _i3vdrt1u.JobIdRequest) {
      return _i3vdrt1u.JobIdRequest.fromJson(data) as T;
    }
    if (t == _ias2f0ur.JobPage) {
      return _ias2f0ur.JobPage.fromJson(data) as T;
    }
    if (t == _i9h8uqf5.JobProgress) {
      return _i9h8uqf5.JobProgress.fromJson(data) as T;
    }
    if (t == _i3daktnb.JobRole) {
      return _i3daktnb.JobRole.fromJson(data) as T;
    }
    if (t == _iv1x15uy.JobSummary) {
      return _iv1x15uy.JobSummary.fromJson(data) as T;
    }
    if (t == _iypl3lir.JoinJobRequest) {
      return _iypl3lir.JoinJobRequest.fromJson(data) as T;
    }
    if (t == _iclwdook.PageRequest) {
      return _iclwdook.PageRequest.fromJson(data) as T;
    }
    if (t == _ibpqu2xo.SiteProofErrorCode) {
      return _ibpqu2xo.SiteProofErrorCode.fromJson(data) as T;
    }
    if (t == _ii2iq2vs.SiteProofException) {
      return _ii2iq2vs.SiteProofException.fromJson(data) as T;
    }
    if (t == _isc.getType<_ieoqi3wt.GetJobProofsRequest?>()) {
      return (data != null
              ? _ieoqi3wt.GetJobProofsRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i1lojf0a.PrepareUploadRequest?>()) {
      return (data != null
              ? _i1lojf0a.PrepareUploadRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iwxsl0ma.ProofIdRequest?>()) {
      return (data != null ? _iwxsl0ma.ProofIdRequest.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iro80mtm.ProofPage?>()) {
      return (data != null ? _iro80mtm.ProofPage.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ii2k9uvw.ProofPhotoUrl?>()) {
      return (data != null ? _ii2k9uvw.ProofPhotoUrl.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_inht21cq.ProofStage?>()) {
      return (data != null ? _inht21cq.ProofStage.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_imewl9l3.ProofStatus?>()) {
      return (data != null ? _imewl9l3.ProofStatus.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i1opoov6.ProofView?>()) {
      return (data != null ? _i1opoov6.ProofView.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i4t6pfqu.ReviewDecision?>()) {
      return (data != null ? _i4t6pfqu.ReviewDecision.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_il9xogmj.ReviewProofRequest?>()) {
      return (data != null ? _il9xogmj.ReviewProofRequest.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iilro6up.SubmitProofRequest?>()) {
      return (data != null ? _iilro6up.SubmitProofRequest.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iib6dcwh.UploadTicket?>()) {
      return (data != null ? _iib6dcwh.UploadTicket.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ifum8v56.ChecklistItemView?>()) {
      return (data != null ? _ifum8v56.ChecklistItemView.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_is5hklg0.ChecklistView?>()) {
      return (data != null ? _is5hklg0.ChecklistView.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i2ze996s.CreateJobRequest?>()) {
      return (data != null ? _i2ze996s.CreateJobRequest.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ib97tw5u.GetMyJobsRequest?>()) {
      return (data != null ? _ib97tw5u.GetMyJobsRequest.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ieqabdug.JobDetails?>()) {
      return (data != null ? _ieqabdug.JobDetails.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i3vdrt1u.JobIdRequest?>()) {
      return (data != null ? _i3vdrt1u.JobIdRequest.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ias2f0ur.JobPage?>()) {
      return (data != null ? _ias2f0ur.JobPage.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i9h8uqf5.JobProgress?>()) {
      return (data != null ? _i9h8uqf5.JobProgress.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i3daktnb.JobRole?>()) {
      return (data != null ? _i3daktnb.JobRole.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iv1x15uy.JobSummary?>()) {
      return (data != null ? _iv1x15uy.JobSummary.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iypl3lir.JoinJobRequest?>()) {
      return (data != null ? _iypl3lir.JoinJobRequest.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iclwdook.PageRequest?>()) {
      return (data != null ? _iclwdook.PageRequest.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ibpqu2xo.SiteProofErrorCode?>()) {
      return (data != null ? _ibpqu2xo.SiteProofErrorCode.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ii2iq2vs.SiteProofException?>()) {
      return (data != null ? _ii2iq2vs.SiteProofException.fromJson(data) : null)
          as T;
    }
    if (t == List<_i1opoov6.ProofView>) {
      return (data as List)
              .map((e) => deserialize<_i1opoov6.ProofView>(e))
              .toList()
          as T;
    }
    if (t == List<_ifum8v56.ChecklistItemView>) {
      return (data as List)
              .map((e) => deserialize<_ifum8v56.ChecklistItemView>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_iv1x15uy.JobSummary>) {
      return (data as List)
              .map((e) => deserialize<_iv1x15uy.JobSummary>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _ieoqi3wt.GetJobProofsRequest => 'GetJobProofsRequest',
      _i1lojf0a.PrepareUploadRequest => 'PrepareUploadRequest',
      _iwxsl0ma.ProofIdRequest => 'ProofIdRequest',
      _iro80mtm.ProofPage => 'ProofPage',
      _ii2k9uvw.ProofPhotoUrl => 'ProofPhotoUrl',
      _inht21cq.ProofStage => 'ProofStage',
      _imewl9l3.ProofStatus => 'ProofStatus',
      _i1opoov6.ProofView => 'ProofView',
      _i4t6pfqu.ReviewDecision => 'ReviewDecision',
      _il9xogmj.ReviewProofRequest => 'ReviewProofRequest',
      _iilro6up.SubmitProofRequest => 'SubmitProofRequest',
      _iib6dcwh.UploadTicket => 'UploadTicket',
      _izw8z7ou.Greeting => 'Greeting',
      _ifum8v56.ChecklistItemView => 'ChecklistItemView',
      _is5hklg0.ChecklistView => 'ChecklistView',
      _i2ze996s.CreateJobRequest => 'CreateJobRequest',
      _ib97tw5u.GetMyJobsRequest => 'GetMyJobsRequest',
      _ieqabdug.JobDetails => 'JobDetails',
      _i3vdrt1u.JobIdRequest => 'JobIdRequest',
      _ias2f0ur.JobPage => 'JobPage',
      _i9h8uqf5.JobProgress => 'JobProgress',
      _i3daktnb.JobRole => 'JobRole',
      _iv1x15uy.JobSummary => 'JobSummary',
      _iypl3lir.JoinJobRequest => 'JoinJobRequest',
      _iclwdook.PageRequest => 'PageRequest',
      _ibpqu2xo.SiteProofErrorCode => 'SiteProofErrorCode',
      _ii2iq2vs.SiteProofException => 'SiteProofException',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('siteproof.', '');
    }

    switch (data) {
      case _ieoqi3wt.GetJobProofsRequest():
        return 'GetJobProofsRequest';
      case _i1lojf0a.PrepareUploadRequest():
        return 'PrepareUploadRequest';
      case _iwxsl0ma.ProofIdRequest():
        return 'ProofIdRequest';
      case _iro80mtm.ProofPage():
        return 'ProofPage';
      case _ii2k9uvw.ProofPhotoUrl():
        return 'ProofPhotoUrl';
      case _inht21cq.ProofStage():
        return 'ProofStage';
      case _imewl9l3.ProofStatus():
        return 'ProofStatus';
      case _i1opoov6.ProofView():
        return 'ProofView';
      case _i4t6pfqu.ReviewDecision():
        return 'ReviewDecision';
      case _il9xogmj.ReviewProofRequest():
        return 'ReviewProofRequest';
      case _iilro6up.SubmitProofRequest():
        return 'SubmitProofRequest';
      case _iib6dcwh.UploadTicket():
        return 'UploadTicket';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _ifum8v56.ChecklistItemView():
        return 'ChecklistItemView';
      case _is5hklg0.ChecklistView():
        return 'ChecklistView';
      case _i2ze996s.CreateJobRequest():
        return 'CreateJobRequest';
      case _ib97tw5u.GetMyJobsRequest():
        return 'GetMyJobsRequest';
      case _ieqabdug.JobDetails():
        return 'JobDetails';
      case _i3vdrt1u.JobIdRequest():
        return 'JobIdRequest';
      case _ias2f0ur.JobPage():
        return 'JobPage';
      case _i9h8uqf5.JobProgress():
        return 'JobProgress';
      case _i3daktnb.JobRole():
        return 'JobRole';
      case _iv1x15uy.JobSummary():
        return 'JobSummary';
      case _iypl3lir.JoinJobRequest():
        return 'JoinJobRequest';
      case _iclwdook.PageRequest():
        return 'PageRequest';
      case _ibpqu2xo.SiteProofErrorCode():
        return 'SiteProofErrorCode';
      case _ii2iq2vs.SiteProofException():
        return 'SiteProofException';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'GetJobProofsRequest') {
      return deserialize<_ieoqi3wt.GetJobProofsRequest>(data['data']);
    }
    if (dataClassName == 'PrepareUploadRequest') {
      return deserialize<_i1lojf0a.PrepareUploadRequest>(data['data']);
    }
    if (dataClassName == 'ProofIdRequest') {
      return deserialize<_iwxsl0ma.ProofIdRequest>(data['data']);
    }
    if (dataClassName == 'ProofPage') {
      return deserialize<_iro80mtm.ProofPage>(data['data']);
    }
    if (dataClassName == 'ProofPhotoUrl') {
      return deserialize<_ii2k9uvw.ProofPhotoUrl>(data['data']);
    }
    if (dataClassName == 'ProofStage') {
      return deserialize<_inht21cq.ProofStage>(data['data']);
    }
    if (dataClassName == 'ProofStatus') {
      return deserialize<_imewl9l3.ProofStatus>(data['data']);
    }
    if (dataClassName == 'ProofView') {
      return deserialize<_i1opoov6.ProofView>(data['data']);
    }
    if (dataClassName == 'ReviewDecision') {
      return deserialize<_i4t6pfqu.ReviewDecision>(data['data']);
    }
    if (dataClassName == 'ReviewProofRequest') {
      return deserialize<_il9xogmj.ReviewProofRequest>(data['data']);
    }
    if (dataClassName == 'SubmitProofRequest') {
      return deserialize<_iilro6up.SubmitProofRequest>(data['data']);
    }
    if (dataClassName == 'UploadTicket') {
      return deserialize<_iib6dcwh.UploadTicket>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'ChecklistItemView') {
      return deserialize<_ifum8v56.ChecklistItemView>(data['data']);
    }
    if (dataClassName == 'ChecklistView') {
      return deserialize<_is5hklg0.ChecklistView>(data['data']);
    }
    if (dataClassName == 'CreateJobRequest') {
      return deserialize<_i2ze996s.CreateJobRequest>(data['data']);
    }
    if (dataClassName == 'GetMyJobsRequest') {
      return deserialize<_ib97tw5u.GetMyJobsRequest>(data['data']);
    }
    if (dataClassName == 'JobDetails') {
      return deserialize<_ieqabdug.JobDetails>(data['data']);
    }
    if (dataClassName == 'JobIdRequest') {
      return deserialize<_i3vdrt1u.JobIdRequest>(data['data']);
    }
    if (dataClassName == 'JobPage') {
      return deserialize<_ias2f0ur.JobPage>(data['data']);
    }
    if (dataClassName == 'JobProgress') {
      return deserialize<_i9h8uqf5.JobProgress>(data['data']);
    }
    if (dataClassName == 'JobRole') {
      return deserialize<_i3daktnb.JobRole>(data['data']);
    }
    if (dataClassName == 'JobSummary') {
      return deserialize<_iv1x15uy.JobSummary>(data['data']);
    }
    if (dataClassName == 'JoinJobRequest') {
      return deserialize<_iypl3lir.JoinJobRequest>(data['data']);
    }
    if (dataClassName == 'PageRequest') {
      return deserialize<_iclwdook.PageRequest>(data['data']);
    }
    if (dataClassName == 'SiteProofErrorCode') {
      return deserialize<_ibpqu2xo.SiteProofErrorCode>(data['data']);
    }
    if (dataClassName == 'SiteProofException') {
      return deserialize<_ii2iq2vs.SiteProofException>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('siteproof', this);
    _iacc.Protocol().registerHostProtocol('siteproof', this);
  }

  @override
  String getModuleName() => 'siteproof';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
