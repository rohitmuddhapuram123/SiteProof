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
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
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
import 'evidence/models/proof.dart' as _ih377thy;
import 'evidence/models/proof_upload.dart' as _iwd16jax;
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
import 'jobs/models/checklist_item.dart' as _ivc2srxo;
import 'jobs/models/job.dart' as _iuqeamys;
import 'jobs/models/job_membership.dart' as _it7p7i5e;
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
export 'evidence/models/proof.dart';
export 'evidence/models/proof_upload.dart';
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
export 'jobs/models/checklist_item.dart';
export 'jobs/models/job.dart';
export 'jobs/models/job_membership.dart';
export 'shared/page_request.dart';
export 'shared/siteproof_error_code.dart';
export 'shared/siteproof_exception.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_ieoqi3wt.GetJobProofsRequest>,
          _is.getType<_i1lojf0a.PrepareUploadRequest>,
          _is.getType<_iwxsl0ma.ProofIdRequest>,
          _is.getType<_iro80mtm.ProofPage>,
          _is.getType<_ii2k9uvw.ProofPhotoUrl>,
          _is.getType<_inht21cq.ProofStage>,
          _is.getType<_imewl9l3.ProofStatus>,
          _is.getType<_i1opoov6.ProofView>,
          _is.getType<_i4t6pfqu.ReviewDecision>,
          _is.getType<_il9xogmj.ReviewProofRequest>,
          _is.getType<_iilro6up.SubmitProofRequest>,
          _is.getType<_iib6dcwh.UploadTicket>,
          _is.getType<_ih377thy.Proof>,
          _is.getType<_iwd16jax.ProofUpload>,
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_ifum8v56.ChecklistItemView>,
          _is.getType<_is5hklg0.ChecklistView>,
          _is.getType<_i2ze996s.CreateJobRequest>,
          _is.getType<_ib97tw5u.GetMyJobsRequest>,
          _is.getType<_ieqabdug.JobDetails>,
          _is.getType<_i3vdrt1u.JobIdRequest>,
          _is.getType<_ias2f0ur.JobPage>,
          _is.getType<_i9h8uqf5.JobProgress>,
          _is.getType<_i3daktnb.JobRole>,
          _is.getType<_iv1x15uy.JobSummary>,
          _is.getType<_iypl3lir.JoinJobRequest>,
          _is.getType<_ivc2srxo.ChecklistItem>,
          _is.getType<_iuqeamys.Job>,
          _is.getType<_it7p7i5e.JobMembership>,
          _is.getType<_iclwdook.PageRequest>,
          _is.getType<_ibpqu2xo.SiteProofErrorCode>,
          _is.getType<_ii2iq2vs.SiteProofException>,
          _is.getType<_ieoqi3wt.GetJobProofsRequest?>,
          _is.getType<_i1lojf0a.PrepareUploadRequest?>,
          _is.getType<_iwxsl0ma.ProofIdRequest?>,
          _is.getType<_iro80mtm.ProofPage?>,
          _is.getType<_ii2k9uvw.ProofPhotoUrl?>,
          _is.getType<_inht21cq.ProofStage?>,
          _is.getType<_imewl9l3.ProofStatus?>,
          _is.getType<_i1opoov6.ProofView?>,
          _is.getType<_i4t6pfqu.ReviewDecision?>,
          _is.getType<_il9xogmj.ReviewProofRequest?>,
          _is.getType<_iilro6up.SubmitProofRequest?>,
          _is.getType<_iib6dcwh.UploadTicket?>,
          _is.getType<_ih377thy.Proof?>,
          _is.getType<_iwd16jax.ProofUpload?>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<_ifum8v56.ChecklistItemView?>,
          _is.getType<_is5hklg0.ChecklistView?>,
          _is.getType<_i2ze996s.CreateJobRequest?>,
          _is.getType<_ib97tw5u.GetMyJobsRequest?>,
          _is.getType<_ieqabdug.JobDetails?>,
          _is.getType<_i3vdrt1u.JobIdRequest?>,
          _is.getType<_ias2f0ur.JobPage?>,
          _is.getType<_i9h8uqf5.JobProgress?>,
          _is.getType<_i3daktnb.JobRole?>,
          _is.getType<_iv1x15uy.JobSummary?>,
          _is.getType<_iypl3lir.JoinJobRequest?>,
          _is.getType<_ivc2srxo.ChecklistItem?>,
          _is.getType<_iuqeamys.Job?>,
          _is.getType<_it7p7i5e.JobMembership?>,
          _is.getType<_iclwdook.PageRequest?>,
          _is.getType<_ibpqu2xo.SiteProofErrorCode?>,
          _is.getType<_ii2iq2vs.SiteProofException?>,
          _is.getType<List<_i1opoov6.ProofView>>,
          _is.getType<List<_ifum8v56.ChecklistItemView>>,
          _is.getType<List<String>>,
          _is.getType<List<_iv1x15uy.JobSummary>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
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
          'Proof',
          'ProofUpload',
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
          'ChecklistItem',
          'Job',
          'JobMembership',
          'PageRequest',
          'SiteProofErrorCode',
          'SiteProofException',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'siteproof_checklist_item',
      dartName: 'ChecklistItem',
      schema: 'public',
      module: 'siteproof',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'jobId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'position',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'siteproof_checklist_item_fk_0',
          columns: ['jobId'],
          referenceTable: 'siteproof_job',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'siteproof_checklist_job_position_uidx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'jobId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'position',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'siteproof_job',
      dartName: 'Job',
      schema: 'public',
      module: 'siteproof',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'contractorUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'createRequestId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'title',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'siteDescription',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'latitude',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'longitude',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'radiusMeters',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'joinCode',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'siteproof_job_fk_0',
          columns: ['contractorUserId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'siteproof_job_join_code_uidx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'joinCode',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'siteproof_job_create_request_uidx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'contractorUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createRequestId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'siteproof_job_contractor_id_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'contractorUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'siteproof_job_membership',
      dartName: 'JobMembership',
      schema: 'public',
      module: 'siteproof',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'jobId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'workerUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'joinedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'siteproof_job_membership_fk_0',
          columns: ['jobId'],
          referenceTable: 'siteproof_job',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'siteproof_job_membership_fk_1',
          columns: ['workerUserId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'siteproof_membership_job_worker_uidx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'jobId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workerUserId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'siteproof_membership_worker_job_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workerUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'jobId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'siteproof_proof',
      dartName: 'Proof',
      schema: 'public',
      module: 'siteproof',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'uploadId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'checklistItemId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'workerUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'latitude',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'longitude',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'accuracyMeters',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'capturedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'locationReadAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'receivedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'distanceMeters',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:ProofStatus',
        ),
        _isp.ColumnDefinition(
          name: 'reviewedByUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'reviewedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'reviewNote',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'stage',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:ProofStage?',
        ),
        _isp.ColumnDefinition(
          name: 'beforeProofId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'siteproof_proof_fk_0',
          columns: ['uploadId'],
          referenceTable: 'siteproof_proof_upload',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'siteproof_proof_fk_1',
          columns: ['checklistItemId'],
          referenceTable: 'siteproof_checklist_item',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'siteproof_proof_fk_2',
          columns: ['workerUserId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'siteproof_proof_fk_3',
          columns: ['reviewedByUserId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'siteproof_proof_fk_4',
          columns: ['beforeProofId'],
          referenceTable: 'siteproof_proof',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'siteproof_proof_upload_uidx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'uploadId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'siteproof_proof_before_uidx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'beforeProofId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'siteproof_proof_item_status_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'checklistItemId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'siteproof_proof_worker_item_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workerUserId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'checklistItemId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'siteproof_proof_upload',
      dartName: 'ProofUpload',
      schema: 'public',
      module: 'siteproof',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
          columnDefault: 'random',
        ),
        _isp.ColumnDefinition(
          name: 'checklistItemId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'workerUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'storagePath',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'contentType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'expectedBytes',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'expiresAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'stage',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:ProofStage?',
        ),
        _isp.ColumnDefinition(
          name: 'beforeProofId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'siteproof_proof_upload_fk_0',
          columns: ['checklistItemId'],
          referenceTable: 'siteproof_checklist_item',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'siteproof_proof_upload_fk_1',
          columns: ['workerUserId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'siteproof_proof_upload_fk_2',
          columns: ['beforeProofId'],
          referenceTable: 'siteproof_proof',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.noAction,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'siteproof_upload_storage_path_uidx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'storagePath',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'siteproof_upload_expiry_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'expiresAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _ih377thy.Proof) {
      return _ih377thy.Proof.fromJson(data) as T;
    }
    if (t == _iwd16jax.ProofUpload) {
      return _iwd16jax.ProofUpload.fromJson(data) as T;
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
    if (t == _ivc2srxo.ChecklistItem) {
      return _ivc2srxo.ChecklistItem.fromJson(data) as T;
    }
    if (t == _iuqeamys.Job) {
      return _iuqeamys.Job.fromJson(data) as T;
    }
    if (t == _it7p7i5e.JobMembership) {
      return _it7p7i5e.JobMembership.fromJson(data) as T;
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
    if (t == _is.getType<_ieoqi3wt.GetJobProofsRequest?>()) {
      return (data != null
              ? _ieoqi3wt.GetJobProofsRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i1lojf0a.PrepareUploadRequest?>()) {
      return (data != null
              ? _i1lojf0a.PrepareUploadRequest.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_iwxsl0ma.ProofIdRequest?>()) {
      return (data != null ? _iwxsl0ma.ProofIdRequest.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iro80mtm.ProofPage?>()) {
      return (data != null ? _iro80mtm.ProofPage.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ii2k9uvw.ProofPhotoUrl?>()) {
      return (data != null ? _ii2k9uvw.ProofPhotoUrl.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_inht21cq.ProofStage?>()) {
      return (data != null ? _inht21cq.ProofStage.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_imewl9l3.ProofStatus?>()) {
      return (data != null ? _imewl9l3.ProofStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i1opoov6.ProofView?>()) {
      return (data != null ? _i1opoov6.ProofView.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i4t6pfqu.ReviewDecision?>()) {
      return (data != null ? _i4t6pfqu.ReviewDecision.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_il9xogmj.ReviewProofRequest?>()) {
      return (data != null ? _il9xogmj.ReviewProofRequest.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iilro6up.SubmitProofRequest?>()) {
      return (data != null ? _iilro6up.SubmitProofRequest.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iib6dcwh.UploadTicket?>()) {
      return (data != null ? _iib6dcwh.UploadTicket.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ih377thy.Proof?>()) {
      return (data != null ? _ih377thy.Proof.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iwd16jax.ProofUpload?>()) {
      return (data != null ? _iwd16jax.ProofUpload.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ifum8v56.ChecklistItemView?>()) {
      return (data != null ? _ifum8v56.ChecklistItemView.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_is5hklg0.ChecklistView?>()) {
      return (data != null ? _is5hklg0.ChecklistView.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i2ze996s.CreateJobRequest?>()) {
      return (data != null ? _i2ze996s.CreateJobRequest.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ib97tw5u.GetMyJobsRequest?>()) {
      return (data != null ? _ib97tw5u.GetMyJobsRequest.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ieqabdug.JobDetails?>()) {
      return (data != null ? _ieqabdug.JobDetails.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i3vdrt1u.JobIdRequest?>()) {
      return (data != null ? _i3vdrt1u.JobIdRequest.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ias2f0ur.JobPage?>()) {
      return (data != null ? _ias2f0ur.JobPage.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i9h8uqf5.JobProgress?>()) {
      return (data != null ? _i9h8uqf5.JobProgress.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i3daktnb.JobRole?>()) {
      return (data != null ? _i3daktnb.JobRole.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iv1x15uy.JobSummary?>()) {
      return (data != null ? _iv1x15uy.JobSummary.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iypl3lir.JoinJobRequest?>()) {
      return (data != null ? _iypl3lir.JoinJobRequest.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ivc2srxo.ChecklistItem?>()) {
      return (data != null ? _ivc2srxo.ChecklistItem.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iuqeamys.Job?>()) {
      return (data != null ? _iuqeamys.Job.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_it7p7i5e.JobMembership?>()) {
      return (data != null ? _it7p7i5e.JobMembership.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iclwdook.PageRequest?>()) {
      return (data != null ? _iclwdook.PageRequest.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ibpqu2xo.SiteProofErrorCode?>()) {
      return (data != null ? _ibpqu2xo.SiteProofErrorCode.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ii2iq2vs.SiteProofException?>()) {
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
      } on _is.DeserializationTypeNotFoundException catch (_) {}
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
      _ih377thy.Proof => 'Proof',
      _iwd16jax.ProofUpload => 'ProofUpload',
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
      _ivc2srxo.ChecklistItem => 'ChecklistItem',
      _iuqeamys.Job => 'Job',
      _it7p7i5e.JobMembership => 'JobMembership',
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
      case _ih377thy.Proof():
        return 'Proof';
      case _iwd16jax.ProofUpload():
        return 'ProofUpload';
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
      case _ivc2srxo.ChecklistItem():
        return 'ChecklistItem';
      case _iuqeamys.Job():
        return 'Job';
      case _it7p7i5e.JobMembership():
        return 'JobMembership';
      case _iclwdook.PageRequest():
        return 'PageRequest';
      case _ibpqu2xo.SiteProofErrorCode():
        return 'SiteProofErrorCode';
      case _ii2iq2vs.SiteProofException():
        return 'SiteProofException';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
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
    if (dataClassName == 'Proof') {
      return deserialize<_ih377thy.Proof>(data['data']);
    }
    if (dataClassName == 'ProofUpload') {
      return deserialize<_iwd16jax.ProofUpload>(data['data']);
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
    if (dataClassName == 'ChecklistItem') {
      return deserialize<_ivc2srxo.ChecklistItem>(data['data']);
    }
    if (dataClassName == 'Job') {
      return deserialize<_iuqeamys.Job>(data['data']);
    }
    if (dataClassName == 'JobMembership') {
      return deserialize<_it7p7i5e.JobMembership>(data['data']);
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
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('siteproof', this);
    _iacs.Protocol().registerHostProtocol('siteproof', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _ih377thy.Proof:
        return _ih377thy.Proof.t;
      case _iwd16jax.ProofUpload:
        return _iwd16jax.ProofUpload.t;
      case _ivc2srxo.ChecklistItem:
        return _ivc2srxo.ChecklistItem.t;
      case _iuqeamys.Job:
        return _iuqeamys.Job.t;
      case _it7p7i5e.JobMembership:
        return _it7p7i5e.JobMembership.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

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
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
