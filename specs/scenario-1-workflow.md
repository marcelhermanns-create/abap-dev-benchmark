# Scenario 1 – PRC with approval step ("workflow integration", like equipment assign)

Binding build specification for the benchmark. Both variants build **exactly** the objects
below with **exactly** these sources. Nothing is to be designed – only written, serialized
(variant B) and activated. Measured: tokens and wall-clock time for sources + activation.

| | Variant A (on-stack, ARC-1) | Variant B (off-stack, abapGit + ZAIK) | Later demo |
|---|---|---|---|
| `{P}` / `{p}` | `PRA` / `pra` | `PRB` / `prb` | `PRC_DEMO` / `prc_demo` |
| Package | `ZABAP_BENCH_A_WF` (super `ZABAP_BENCH_A`) | `ZABAP_BENCH_B_WF` (super `ZABAP_BENCH_B`) | `ZABAP_PRC_DEMO_WORKFLOW` (super `ZABAP_PRC_DEMO_AC`) |

All names below are written with `{P}`/`{p}`; replace literally (`{P}` upper case,
`{p}` lower case). Every name was checked to fit its length limit also with `PRC_DEMO`
(tables 16, CDS/classes/BDEF 30, message class 20, SRVB/SRVD 26, process name 30).

Target system: **2023** (SAP_BASIS 758), ABAP-PRC Core and Demos installed (prerequisite).
Packages: software component `ZLOCAL`, no transport layer, ABAP language version
**ABAP for Cloud Development**. No Standard-ABAP (`_NAC`) part is needed.
Texts: **English only** (no German translation, no `.po` files) – same for both variants.

---

## 1. Goal and flow

An equipment shall be assigned to the next free service contract item (same business
logic as demo `ZCL_PRC_DEMO_EQUI_ASSIGN_PROC`), but only **after approval**.

```
User creates an approval request (app, Fiori Elements V4, draft)
  └─ RAP save (additional save) registers PRC process {P}_WF_REQUEST_APPROVAL
       PRC step START -> FINISHED: opens the approval (status N -> P = Pending)
       = the place where a real SAP workflow would be started (see section 9)
Approver opens the app, list shows Pending requests -> button Approve / Reject
  └─ RAP save registers PRC process {P}_WF_DECISION
       PRC step START -> FINISHED:
         Approved: assigns the equipment to the next free service contract item
         Rejected: finishes with message "Assignment of equipment X rejected by Y"
Every PRC object carries the request UUID -> object page facet "Processing (ABAP-PRC)"
and the Processing Center apps show both processes, steps and messages.
```

**Important labelling:** the approval step is a RAP-based approval inbox, **not an SAP
Business Workflow**. Reason and the upgrade path to a real workflow: section 9.

## 2. Acceptance criteria

1. All 12 objects exist in the package, are **active**, syntax check without errors.
2. ABAP Unit: `ZCL_{P}_WF_REQUEST_PROC` and `ZCL_{P}_WF_DECISION_PROC` – 6 tests, all green.
3. Service binding `ZUI_{P}_WF_APPR_O4` is **published**; the Fiori Elements preview of
   entity `ApprovalRequest` opens, shows the list and lets you create a request.
4. Flow test (manual or by the agent via EML/SQL, see section 8):
   create request → within ~1 min status `P` and a FINISHED PRC object of process
   `{P}_WF_REQUEST_APPROVAL` → Approve → a PRC object of process `{P}_WF_DECISION` with
   success message "Equipment … assigned to service contract …, item …" (or an error
   message "No free item …" if the demo data has no free item – also a valid result,
   the step is then retried by the PRC retry job).

Measurement ends when 1–3 are reached (4 is a functional check, recorded separately).

## 3. Object list

| # | Type | Name | Description (short text) |
|---|---|---|---|
| 1 | DEVC | `ZABAP_BENCH_{V}_WF` (`{V}` = A/B) | Benchmark {V}: Scenario 1 workflow approval |
| 2 | MSAG | `Z{P}_WF` | Benchmark: Workflow approval scenario |
| 3 | TABL | `Z{P}_WFRQ` | Benchmark WF: Approval request |
| 4 | TABL | `Z{P}_WFRQ_D` | Benchmark WF: Approval request (draft) |
| 5 | DDLS | `ZR_{P}_WF_ApprovalReq` | Approval Request |
| 6 | DDLS | `ZC_{P}_WF_ApprovalReq` | Approval Request |
| 7 | BDEF | `ZR_{P}_WF_ApprovalReq` | (behavior definition) |
| 8 | BDEF | `ZC_{P}_WF_ApprovalReq` | (behavior projection) |
| 9 | DDLX | `ZC_{P}_WF_ApprovalReq` | (metadata extension) |
| 10 | SRVD | `ZUI_{P}_WF_APPR_O4` | Approval Requests |
| 11 | SRVB | `ZUI_{P}_WF_APPR_O4` | Approval Requests (OData V4 UI, published) |
| 12 | CLAS | `ZBP_R_{P}_WF_APPROVALREQ` | Behavior pool: approval request |
| 13 | CLAS | `ZCL_{P}_WF_REQUEST_PROC` | PRC process: request approval |
| 14 | CLAS | `ZCL_{P}_WF_DECISION_PROC` | PRC process: carry out decision |

(12 development objects + package; super package `ZABAP_BENCH_{V}` created once, shared
by all scenarios.)

Activation order (dependencies): 2, 3, 4 → 5 → 6 → 13, 14 (they reference the R view)
→ 7 → 12 → 8 → 9 → 10 → 11 (publish). Classes 12/13/14 reference each other: 12 uses the
constants of 13/14, 13/14 use the BO → activate 5, 7 (BDEF may be activated together with
12 in one mass activation), then 13, 14, 12 together.

## 4. Message class `Z{P}_WF`

| No | Text |
|---|---|
| 001 | `Equipment &1:` |
| 002 | `Approval of equipment &1 requested from &2` |
| 003 | `Approval of equipment &1 could not be requested` |
| 004 | `Equipment &1 assigned to service contract &2, item &3` |
| 005 | `Assignment of equipment &1 rejected by &2` |
| 006 | `Equipment &1 could not be assigned to a service contract` |
| 007 | `No free item in an open or in-process service contract` |
| 008 | `Service contract &1 is locked - the assignment will be retried` |
| 009 | `Approval request for equipment &1 not found` |
| 010 | `Approval request for equipment &1 is not decided yet` |
| 011 | `Equipment &1 does not exist` |
| 012 | `Equipment &1 approved - the assignment is processed by ABAP-PRC` |
| 013 | `Equipment &1 rejected` |

## 5. Tables

### 5.1 `Z{P}_WFRQ`

```abap
@EndUserText.label : 'Benchmark WF: Approval request'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table z{p}_wfrq {
  key client            : abap.clnt not null;
  key request_uuid      : sysuuid_x16 not null;
  equipment_id          : abap.char(10);
  approver              : abap.char(12);
  request_note          : abap.char(80);
  status                : abap.char(1);
  decided_by            : abap.char(12);
  decided_at            : tzntstmpl;
  local_created_by      : abp_creation_user;
  local_created_at      : abp_creation_tstmpl;
  local_last_changed_by : abp_locinst_lastchange_user;
  local_last_changed_at : abp_locinst_lastchange_tstmpl;
  last_changed_at       : abp_lastchange_tstmpl;
}
```

### 5.2 `Z{P}_WFRQ_D` (draft table)

```abap
@EndUserText.label : 'Benchmark WF: Approval request (draft)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table z{p}_wfrq_d {
  key client         : abap.clnt not null;
  key requestuuid    : sysuuid_x16 not null;
  equipmentid        : abap.char(10);
  approver           : abap.char(12);
  requestnote        : abap.char(80);
  status             : abap.char(1);
  statustext         : abap.char(10);
  statuscriticality  : abap.int1;
  decidedby          : abap.char(12);
  decidedat          : tzntstmpl;
  localcreatedby     : abp_creation_user;
  localcreatedat     : abp_creation_tstmpl;
  locallastchangedby : abp_locinst_lastchange_user;
  locallastchangedat : abp_locinst_lastchange_tstmpl;
  lastchangedat      : abp_lastchange_tstmpl;
  "%admin"           : include sych_bdl_draft_admin_inc;
}
```

## 6. CDS, behavior, service

### 6.1 `ZR_{P}_WF_ApprovalReq`

```abap
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Approval Request'
define root view entity ZR_{P}_WF_ApprovalReq
  as select from z{p}_wfrq
  // The PRC processes of this request (request + decision) - both carry the request UUID
  association [0..*] to ZR_PRC_ProcessedObjectTP as _ProcessedObject on $projection.RequestUUID = _ProcessedObject.ExternalProcessedObjectUUID
{
  key request_uuid          as RequestUUID,
      equipment_id          as EquipmentId,
      approver              as Approver,
      request_note          as RequestNote,
      status                as Status,
      cast( case status when 'N' then 'New'
                        when 'P' then 'Pending'
                        when 'A' then 'Approved'
                        when 'R' then 'Rejected'
                        else ' ' end as abap.char(10) ) as StatusText,
      cast( case status when 'P' then 2
                        when 'A' then 3
                        when 'R' then 1
                        else 0 end as abap.int1 )       as StatusCriticality,
      decided_by            as DecidedBy,
      decided_at            as DecidedAt,
      @Semantics.user.createdBy: true
      local_created_by      as LocalCreatedBy,
      @Semantics.systemDateTime.createdAt: true
      local_created_at      as LocalCreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,
      _ProcessedObject
}
```

### 6.2 `ZC_{P}_WF_ApprovalReq`

```abap
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Approval Request'
@Metadata.allowExtensions: true
define root view entity ZC_{P}_WF_ApprovalReq
  provider contract transactional_query
  as projection on ZR_{P}_WF_ApprovalReq
{
  key RequestUUID,
      @Consumption.valueHelpDefinition: [{ entity: { name: 'ZI_PRC_DEMO_EquipmentVH', element: 'Identifier' } }]
      EquipmentId,
      Approver,
      RequestNote,
      @ObjectModel.text.element: [ 'StatusText' ]
      Status,
      StatusText,
      StatusCriticality,
      DecidedBy,
      DecidedAt,
      LocalCreatedBy,
      LocalCreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt,
      // All PRC processes of this request - with the PRC's own UI annotations
      _ProcessedObject : redirected to ZC_PRC_ProcessedObject
}
```

### 6.3 BDEF `ZR_{P}_WF_ApprovalReq`

```abap
managed implementation in class zbp_r_{p}_wf_approvalreq unique;
strict ( 2 );
with draft;

// Approval inbox for equipment assignments. The save only registers PRC processes:
// opening the approval and carrying out the decision run after the RAP commit.
define behavior for ZR_{P}_WF_ApprovalReq alias ApprovalRequest
persistent table z{p}_wfrq
draft table z{p}_wfrq_d
etag master LocalLastChangedAt
lock master total etag LastChangedAt
authorization master ( global )
with additional save and cleanup
{
  field ( numbering : managed, readonly ) RequestUUID;
  field ( readonly ) Status, StatusText, StatusCriticality, DecidedBy, DecidedAt,
                     LocalCreatedBy, LocalCreatedAt, LocalLastChangedBy, LocalLastChangedAt, LastChangedAt;
  field ( mandatory ) EquipmentId, Approver;

  create;
  update;
  delete;

  // Status N and the current user as default approver
  determination setInitialValues on modify { create; }
  validation validateEquipment on save { create; field EquipmentId; }

  // Approver only, status Pending, active instance. Remembered, registered in the save.
  action ( features : instance ) approve result [1] $self;
  action ( features : instance ) reject result [1] $self;
  // Called by the PRC step that opens the approval - not exposed in the projection
  action ( features : instance ) markPending result [1] $self;

  draft action Activate optimized;
  draft action Discard;
  draft action Edit;
  draft action Resume;
  draft determine action Prepare { validation validateEquipment; }

  mapping for z{p}_wfrq
    {
      RequestUUID        = request_uuid;
      EquipmentId        = equipment_id;
      Approver           = approver;
      RequestNote        = request_note;
      Status             = status;
      DecidedBy          = decided_by;
      DecidedAt          = decided_at;
      LocalCreatedBy     = local_created_by;
      LocalCreatedAt     = local_created_at;
      LocalLastChangedBy = local_last_changed_by;
      LocalLastChangedAt = local_last_changed_at;
      LastChangedAt      = last_changed_at;
    }
}
```

### 6.4 BDEF `ZC_{P}_WF_ApprovalReq`

```abap
projection;
strict ( 2 );
use draft;

define behavior for ZC_{P}_WF_ApprovalReq alias ApprovalRequest
{
  use create;
  use update;
  use delete;

  use action approve;
  use action reject;

  use action Activate;
  use action Discard;
  use action Edit;
  use action Resume;
  use action Prepare;

  side effects
  {
    action approve affects field Status, field StatusText, field StatusCriticality, field DecidedBy, field DecidedAt,
                           entity _ProcessedObject, permissions ( action approve, action reject );
    action reject  affects field Status, field StatusText, field StatusCriticality, field DecidedBy, field DecidedAt,
                           entity _ProcessedObject, permissions ( action approve, action reject );
  }
}
```

### 6.5 DDLX `ZC_{P}_WF_ApprovalReq`

```abap
@Metadata.layer: #CORE
@UI.headerInfo: { typeName: 'Approval Request', typeNamePlural: 'Approval Requests',
                  title: { value: 'EquipmentId' }, description: { value: 'StatusText' } }
annotate entity ZC_{P}_WF_ApprovalReq with
{
  @UI.facet: [ { id: 'Request',    purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE,
                 label: 'Request', position: 10 },
               { id: 'Processing', purpose: #STANDARD, type: #LINEITEM_REFERENCE,
                 label: 'Processing (ABAP-PRC)', position: 20, targetElement: '_ProcessedObject' } ]
  @UI.hidden: true
  RequestUUID;

  @EndUserText.label: 'Equipment'
  @UI: { lineItem:       [ { position: 10 },
                           { type: #FOR_ACTION, dataAction: 'approve', label: 'Approve', inline: true, position: 80 },
                           { type: #FOR_ACTION, dataAction: 'reject',  label: 'Reject',  inline: true, position: 90 } ],
         identification: [ { position: 10 },
                           { type: #FOR_ACTION, dataAction: 'approve', label: 'Approve' },
                           { type: #FOR_ACTION, dataAction: 'reject',  label: 'Reject' } ],
         selectionField: [ { position: 10 } ] }
  EquipmentId;

  @EndUserText.label: 'Approver'
  @UI: { lineItem: [ { position: 20 } ], identification: [ { position: 20 } ], selectionField: [ { position: 20 } ] }
  Approver;

  @EndUserText.label: 'Note'
  @UI: { lineItem: [ { position: 30 } ], identification: [ { position: 30 } ] }
  RequestNote;

  @EndUserText.label: 'Status'
  @UI: { lineItem:       [ { position: 40, criticality: 'StatusCriticality', criticalityRepresentation: #WITH_ICON } ],
         identification: [ { position: 40, criticality: 'StatusCriticality', criticalityRepresentation: #WITH_ICON } ],
         selectionField: [ { position: 30 } ] }
  Status;

  @UI.hidden: true
  StatusText;
  @UI.hidden: true
  StatusCriticality;

  @EndUserText.label: 'Decided By'
  @UI: { lineItem: [ { position: 50 } ], identification: [ { position: 50 } ] }
  DecidedBy;

  @EndUserText.label: 'Decided At'
  @UI: { lineItem: [ { position: 60 } ], identification: [ { position: 60 } ] }
  DecidedAt;

  @EndUserText.label: 'Requested By'
  @UI: { lineItem: [ { position: 70 } ], identification: [ { position: 70 } ] }
  LocalCreatedBy;

  @UI.hidden: true
  LocalCreatedAt;
  @UI.hidden: true
  LocalLastChangedBy;
  @UI.hidden: true
  LocalLastChangedAt;
  @UI.hidden: true
  LastChangedAt;
}
```

### 6.6 SRVD `ZUI_{P}_WF_APPR_O4`

```abap
@EndUserText.label: 'Approval Requests'
define service ZUI_{P}_WF_APPR_O4 {
  expose ZC_{P}_WF_ApprovalReq   as ApprovalRequest;
  expose ZC_PRC_ProcessedObject  as ProcessedObject;
  expose ZC_PRC_ProcessedStep    as ProcessedStep;
  expose ZC_PRC_ProcessedMessage as ProcessedMessage;
}
```

### 6.7 SRVB `ZUI_{P}_WF_APPR_O4`

OData V4 – UI, service definition `ZUI_{P}_WF_APPR_O4`, version 0001, **published**.
Variant B: serialize like `zui_prc_demo_br_ppprc_o4.srvb.xml` in
`abap-prc-demo/src/zabap_prc_demo_ac/zabap_prc_demo_bapi_rap_ac/zabap_prc_demo_br_pp_prc_ac/`
(abapGit does not publish; publishing is a separate step after the pull – record it).

## 7. Classes

### 7.1 `ZBP_R_{P}_WF_APPROVALREQ` – global part

```abap
"! <p class="shorttext synchronized">Behavior pool: approval request</p>
CLASS zbp_r_{p}_wf_approvalreq DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF zr_{p}_wf_approvalreq.
ENDCLASS.

CLASS zbp_r_{p}_wf_approvalreq IMPLEMENTATION.
ENDCLASS.
```

### 7.2 `ZBP_R_{P}_WF_APPROVALREQ` – local types (`locals_imp`)

```abap
"! Work for the save, collected by the actions. Keys only.
"! Cleared by the saver's CLEANUP - after every save and after ROLLBACK ENTITIES.
CLASS lcl_buffer DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES tt_keys TYPE SORTED TABLE OF sysuuid_x16 WITH UNIQUE KEY table_line.
    "! Requests approved or rejected in this transaction
    CLASS-DATA decided TYPE tt_keys.
    CLASS-METHODS clear.
ENDCLASS.


CLASS lcl_buffer IMPLEMENTATION.
  METHOD clear.
    CLEAR decided.
  ENDMETHOD.
ENDCLASS.


CLASS lhc_approvalrequest DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS: BEGIN OF co_status,
                 new      TYPE c LENGTH 1 VALUE 'N',
                 pending  TYPE c LENGTH 1 VALUE 'P',
                 approved TYPE c LENGTH 1 VALUE 'A',
                 rejected TYPE c LENGTH 1 VALUE 'R',
               END OF co_status.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR ApprovalRequest RESULT result.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR ApprovalRequest RESULT result.

    METHODS setinitialvalues FOR DETERMINE ON MODIFY
      IMPORTING keys FOR ApprovalRequest~setInitialValues.

    METHODS validateequipment FOR VALIDATE ON SAVE
      IMPORTING keys FOR ApprovalRequest~validateEquipment.

    METHODS approve FOR MODIFY
      IMPORTING keys FOR ACTION ApprovalRequest~approve RESULT result.

    METHODS reject FOR MODIFY
      IMPORTING keys FOR ACTION ApprovalRequest~reject RESULT result.

    METHODS markpending FOR MODIFY
      IMPORTING keys FOR ACTION ApprovalRequest~markPending RESULT result.

    "! Sets the decision, remembers the requests for the save and returns them
    METHODS decide
      IMPORTING i_keys            TYPE TABLE FOR READ IMPORT zr_{p}_wf_approvalreq
                i_status          TYPE c
      RETURNING VALUE(r_requests) TYPE TABLE FOR READ RESULT zr_{p}_wf_approvalreq.
ENDCLASS.


CLASS lhc_approvalrequest IMPLEMENTATION.

  METHOD get_global_authorizations.
    result = VALUE #( %create             = if_abap_behv=>auth-allowed
                      %update             = if_abap_behv=>auth-allowed
                      %delete             = if_abap_behv=>auth-allowed
                      %action-approve     = if_abap_behv=>auth-allowed
                      %action-reject      = if_abap_behv=>auth-allowed
                      %action-markPending = if_abap_behv=>auth-allowed ).
  ENDMETHOD.


  METHOD get_instance_features.
    " Approve / reject: active instance, status Pending, current user is the approver.
    " Mark pending: active instance in status New (called by the PRC step).
    READ ENTITIES OF zr_{p}_wf_approvalreq IN LOCAL MODE
         ENTITY ApprovalRequest FIELDS ( Status Approver ) WITH CORRESPONDING #( keys )
         RESULT DATA(requests).

    DATA(user) = cl_abap_context_info=>get_user_technical_name( ).

    LOOP AT requests INTO DATA(request).
      DATA(active)    = xsdbool( request-%is_draft = if_abap_behv=>mk-off ).
      DATA(decidable) = xsdbool( active = abap_true AND request-Status = co_status-pending AND request-Approver = user ).
      DATA(openable)  = xsdbool( active = abap_true AND request-Status = co_status-new ).

      APPEND VALUE #( %tky                = request-%tky
                      %action-approve     = COND #( WHEN decidable = abap_true THEN if_abap_behv=>fc-o-enabled
                                                    ELSE if_abap_behv=>fc-o-disabled )
                      %action-reject      = COND #( WHEN decidable = abap_true THEN if_abap_behv=>fc-o-enabled
                                                    ELSE if_abap_behv=>fc-o-disabled )
                      %action-markPending = COND #( WHEN openable = abap_true THEN if_abap_behv=>fc-o-enabled
                                                    ELSE if_abap_behv=>fc-o-disabled ) ) TO result.
    ENDLOOP.
  ENDMETHOD.


  METHOD setinitialvalues.
    READ ENTITIES OF zr_{p}_wf_approvalreq IN LOCAL MODE
         ENTITY ApprovalRequest FIELDS ( Status Approver ) WITH CORRESPONDING #( keys )
         RESULT DATA(requests).

    DELETE requests WHERE Status IS NOT INITIAL.
    CHECK requests IS NOT INITIAL.

    DATA(user) = cl_abap_context_info=>get_user_technical_name( ).

    MODIFY ENTITIES OF zr_{p}_wf_approvalreq IN LOCAL MODE
           ENTITY ApprovalRequest UPDATE FIELDS ( Status Approver )
           WITH VALUE #( FOR r IN requests
                         ( %tky     = r-%tky
                           Status   = co_status-new
                           Approver = COND #( WHEN r-Approver IS INITIAL THEN user ELSE r-Approver ) ) ).
  ENDMETHOD.


  METHOD validateequipment.
    READ ENTITIES OF zr_{p}_wf_approvalreq IN LOCAL MODE
         ENTITY ApprovalRequest FIELDS ( EquipmentId ) WITH CORRESPONDING #( keys )
         RESULT DATA(requests).
    CHECK requests IS NOT INITIAL.

    SELECT FROM zr_prc_demo_equipment
           FIELDS Identifier
           FOR ALL ENTRIES IN @requests
           WHERE Identifier = @requests-EquipmentId
           INTO TABLE @DATA(existing).

    LOOP AT requests INTO DATA(request).
      APPEND VALUE #( %tky = request-%tky %state_area = 'VALIDATE_EQUIPMENT' ) TO reported-approvalrequest.

      IF NOT line_exists( existing[ Identifier = request-EquipmentId ] ).
        APPEND VALUE #( %tky = request-%tky ) TO failed-approvalrequest.
        " Equipment &1 does not exist
        MESSAGE e011(z{p}_wf) WITH request-EquipmentId INTO DATA(text) ##NEEDED.
        APPEND VALUE #( %tky                 = request-%tky
                        %state_area          = 'VALIDATE_EQUIPMENT'
                        %element-EquipmentId = if_abap_behv=>mk-on
                        %msg                 = new_message( id       = sy-msgid
                                                            number   = sy-msgno
                                                            severity = if_abap_behv_message=>severity-error
                                                            v1       = sy-msgv1 ) ) TO reported-approvalrequest.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD approve.
    DATA(requests) = decide( i_keys = CORRESPONDING #( keys ) i_status = co_status-approved ).
    result = VALUE #( FOR r IN requests ( %tky = r-%tky %param = r ) ).

    LOOP AT requests INTO DATA(request).
      " Equipment &1 approved - the assignment is processed by ABAP-PRC
      MESSAGE s012(z{p}_wf) WITH request-EquipmentId INTO DATA(text) ##NEEDED.
      APPEND VALUE #( %tky = request-%tky
                      %msg = new_message( id       = sy-msgid
                                          number   = sy-msgno
                                          severity = if_abap_behv_message=>severity-success
                                          v1       = sy-msgv1 ) ) TO reported-approvalrequest.
    ENDLOOP.
  ENDMETHOD.


  METHOD reject.
    DATA(requests) = decide( i_keys = CORRESPONDING #( keys ) i_status = co_status-rejected ).
    result = VALUE #( FOR r IN requests ( %tky = r-%tky %param = r ) ).

    LOOP AT requests INTO DATA(request).
      " Equipment &1 rejected
      MESSAGE s013(z{p}_wf) WITH request-EquipmentId INTO DATA(text) ##NEEDED.
      APPEND VALUE #( %tky = request-%tky
                      %msg = new_message( id       = sy-msgid
                                          number   = sy-msgno
                                          severity = if_abap_behv_message=>severity-success
                                          v1       = sy-msgv1 ) ) TO reported-approvalrequest.
    ENDLOOP.
  ENDMETHOD.


  METHOD markpending.
    MODIFY ENTITIES OF zr_{p}_wf_approvalreq IN LOCAL MODE
           ENTITY ApprovalRequest UPDATE FIELDS ( Status )
           WITH VALUE #( FOR k IN keys ( %tky = k-%tky Status = co_status-pending ) ).

    READ ENTITIES OF zr_{p}_wf_approvalreq IN LOCAL MODE
         ENTITY ApprovalRequest ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(requests).
    result = VALUE #( FOR r IN requests ( %tky = r-%tky %param = r ) ).
  ENDMETHOD.


  METHOD decide.
    DATA now TYPE tzntstmpl.
    GET TIME STAMP FIELD now.
    DATA(user) = cl_abap_context_info=>get_user_technical_name( ).

    MODIFY ENTITIES OF zr_{p}_wf_approvalreq IN LOCAL MODE
           ENTITY ApprovalRequest UPDATE FIELDS ( Status DecidedBy DecidedAt )
           WITH VALUE #( FOR k IN i_keys ( %tky = k-%tky Status = i_status DecidedBy = user DecidedAt = now ) ).

    " Only remembered - the PRC process is registered in the save sequence
    LOOP AT i_keys INTO DATA(key).
      INSERT key-RequestUUID INTO TABLE lcl_buffer=>decided.
    ENDLOOP.

    READ ENTITIES OF zr_{p}_wf_approvalreq IN LOCAL MODE
         ENTITY ApprovalRequest ALL FIELDS WITH CORRESPONDING #( i_keys )
         RESULT r_requests.
  ENDMETHOD.

ENDCLASS.


"! Saver: registers the PRC processes. No business logic here - opening the approval
"! and carrying out the decision run later in the PRC steps, outside the RAP save.
CLASS lsc_zr_{p}_wf_approvalreq DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS save_modified REDEFINITION.
    METHODS cleanup       REDEFINITION.
ENDCLASS.


CLASS lsc_zr_{p}_wf_approvalreq IMPLEMENTATION.

  METHOD save_modified.
    DATA objects TYPE zcl_prc_processing_api=>tt_create_processed_objects.

    " New requests: open the approval (the place of a real workflow start)
    LOOP AT create-approvalrequest INTO DATA(created).
      APPEND VALUE #( processName         = zcl_{p}_wf_request_proc=>co_process_name
                      factoryClassName    = zcl_{p}_wf_request_proc=>co_class_name
                      processedObject     = created-EquipmentId
                      processedObjectUUID = created-RequestUUID ) TO objects.
    ENDLOOP.

    " Decided requests: carry out the decision
    IF lcl_buffer=>decided IS NOT INITIAL.
      READ ENTITIES OF zr_{p}_wf_approvalreq IN LOCAL MODE
           ENTITY ApprovalRequest FIELDS ( EquipmentId )
           WITH VALUE #( FOR uuid IN lcl_buffer=>decided ( RequestUUID = uuid ) )
           RESULT DATA(decided).
      LOOP AT decided INTO DATA(request).
        APPEND VALUE #( processName         = zcl_{p}_wf_decision_proc=>co_process_name
                        factoryClassName    = zcl_{p}_wf_decision_proc=>co_class_name
                        processedObject     = request-EquipmentId
                        processedObjectUUID = request-RequestUUID ) TO objects.
      ENDLOOP.
    ENDIF.

    CHECK objects IS NOT INITIAL.

    " No COMMIT here: the RAP commit saves the processed objects and starts bgPF.
    TRY.
        zcl_prc_processing_api=>get_instance( )->create_and_schedule_bgpf( objects ).
      CATCH cx_bgmc ##NO_HANDLER.
        " The processed objects are written anyway: they stay in their start
        " state and the retry job processes them later.
    ENDTRY.
  ENDMETHOD.


  METHOD cleanup.
    " After every save and after ROLLBACK ENTITIES (BDEF: and cleanup)
    lcl_buffer=>clear( ).
  ENDMETHOD.

ENDCLASS.
```

### 7.3 `ZCL_{P}_WF_REQUEST_PROC` – global part

```abap
"! <p class="shorttext synchronized">PRC process: request approval</p>
"!
"! START --(open the approval: status N -> P)--> FINISHED
"!
"! The step is the place where a real SAP workflow would be started
"! (SAP_WAPI_START_WORKFLOW in a Standard-ABAP adapter, see the scenario description).
CLASS zcl_{p}_wf_request_proc DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_prc_process.

    ALIASES tt_transition FOR zif_prc_process~tt_transition.

    CONSTANTS co_class_name   TYPE zprc_process_impl_class VALUE 'ZCL_{P}_WF_REQUEST_PROC'.
    CONSTANTS co_process_name TYPE zprc_process_name       VALUE '{P}_WF_REQUEST_APPROVAL'.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_{p}_wf_request_proc IMPLEMENTATION.

  METHOD zif_prc_process~get_transitions.
    r_transitions = VALUE tt_transition( ( start_state = zif_prc_process~co_start end_state = zif_prc_process~co_finished ) ).
  ENDMETHOD.


  METHOD zif_prc_process~get_transition_handler.
    CASE i_start_state.
      WHEN zif_prc_process~co_start.
        r_transition_handler = NEW lcl_request_approval( ).
    ENDCASE.
  ENDMETHOD.


  METHOD zif_prc_process~get_url_for_processed_object.
    " No launchpad app is delivered for the benchmark BO
    CLEAR r_relative_url.
  ENDMETHOD.

ENDCLASS.
```

### 7.4 `ZCL_{P}_WF_REQUEST_PROC` – local types (`locals_imp`)

```abap
"! Opens the approval: the request goes from New to Pending, the approver sees it
"! in the approval app. Fails if the request is not New any more.
CLASS lcl_request_approval DEFINITION INHERITING FROM zcl_prc_transition_handlr_base.
  PROTECTED SECTION.
    METHODS perform_transition         REDEFINITION.
    METHODS get_success_message        REDEFINITION.
    METHODS get_failure_message        REDEFINITION.
    METHODS get_message_prefix_for_log REDEFINITION.

  PRIVATE SECTION.
    DATA mv_equipment_id TYPE string.
    DATA mv_approver     TYPE string.
ENDCLASS.


CLASS lcl_request_approval IMPLEMENTATION.

  METHOD perform_transition.
    mv_equipment_id = i_processed_object_ext_id.

    SELECT SINGLE FROM zr_{p}_wf_approvalreq
           FIELDS Approver
           WHERE RequestUUID = @i_processed_object_ext_uuid
           INTO @DATA(lv_approver).
    IF sy-subrc <> 0.
      " Approval request for equipment &1 not found
      MESSAGE e009(z{p}_wf) WITH i_processed_object_ext_id INTO DATA(lv_dummy_message) ##NEEDED.
      get_message_handler( )->add_message_from_sy( ).
    ENDIF.
    mv_approver = lv_approver.

    MODIFY ENTITIES OF zr_{p}_wf_approvalreq
           ENTITY ApprovalRequest
           EXECUTE markPending
           FROM VALUE #( ( %is_draft = if_abap_behv=>mk-off RequestUUID = i_processed_object_ext_uuid ) )
           FAILED DATA(ls_failed)
           REPORTED DATA(ls_reported).

    " FAILED or an error in REPORTED fails the step
    get_message_handler( )->add_eml_modify_result( i_failed   = ls_failed
                                                   i_reported = ls_reported ).
  ENDMETHOD.


  METHOD get_success_message.
    " Approval of equipment &1 requested from &2
    MESSAGE s002(z{p}_wf) WITH mv_equipment_id mv_approver INTO DATA(lv_dummy_message) ##NEEDED.
    r_message = sy_message( ).
  ENDMETHOD.


  METHOD get_failure_message.
    " Approval of equipment &1 could not be requested
    MESSAGE e003(z{p}_wf) WITH mv_equipment_id INTO DATA(lv_dummy_message) ##NEEDED.
    r_message = sy_message( ).
  ENDMETHOD.


  METHOD get_message_prefix_for_log.
    " Equipment &1:
    MESSAGE i001(z{p}_wf) WITH i_processed_object_ext_id INTO DATA(lv_dummy_message) ##NEEDED.
    r_message = sy_message( ).
  ENDMETHOD.

ENDCLASS.
```

### 7.5 `ZCL_{P}_WF_REQUEST_PROC` – test classes (`testclasses`)

```abap
CLASS ltc_process DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    DATA cut TYPE REF TO zif_prc_process.

    METHODS setup.
    METHODS graph_is_start_to_finished FOR TESTING.
    METHODS start_has_handler          FOR TESTING.
    METHODS other_state_has_no_handler FOR TESTING.
ENDCLASS.


CLASS ltc_process IMPLEMENTATION.

  METHOD setup.
    cut = NEW zcl_{p}_wf_request_proc( ).
  ENDMETHOD.


  METHOD graph_is_start_to_finished.
    cl_abap_unit_assert=>assert_equals(
        act = cut->get_transitions( )
        exp = VALUE zif_prc_process=>tt_transition( ( start_state = zif_prc_process=>co_start
                                                      end_state   = zif_prc_process=>co_finished ) ) ).
  ENDMETHOD.


  METHOD start_has_handler.
    cl_abap_unit_assert=>assert_bound(
        cut->get_transition_handler( i_start_state      = zif_prc_process=>co_start
                                     i_processed_object = '4711' ) ).
  ENDMETHOD.


  METHOD other_state_has_no_handler.
    cl_abap_unit_assert=>assert_not_bound(
        cut->get_transition_handler( i_start_state      = zif_prc_process=>co_finished
                                     i_processed_object = '4711' ) ).
  ENDMETHOD.

ENDCLASS.
```

### 7.6 `ZCL_{P}_WF_DECISION_PROC` – global part

```abap
"! <p class="shorttext synchronized">PRC process: carry out decision</p>
"!
"! START --(approved: assign the equipment to the next free service contract item;
"!          rejected: record the rejection)--> FINISHED
"!
"! Same assignment logic as the demo ZCL_PRC_DEMO_EQUI_ASSIGN_PROC: a locked
"! contract fails the step, the retry job assigns the equipment later.
CLASS zcl_{p}_wf_decision_proc DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_prc_process.

    ALIASES tt_transition FOR zif_prc_process~tt_transition.

    CONSTANTS co_class_name   TYPE zprc_process_impl_class VALUE 'ZCL_{P}_WF_DECISION_PROC'.
    CONSTANTS co_process_name TYPE zprc_process_name       VALUE '{P}_WF_DECISION'.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_{p}_wf_decision_proc IMPLEMENTATION.

  METHOD zif_prc_process~get_transitions.
    r_transitions = VALUE tt_transition( ( start_state = zif_prc_process~co_start end_state = zif_prc_process~co_finished ) ).
  ENDMETHOD.


  METHOD zif_prc_process~get_transition_handler.
    CASE i_start_state.
      WHEN zif_prc_process~co_start.
        r_transition_handler = NEW lcl_carry_out_decision( ).
    ENDCASE.
  ENDMETHOD.


  METHOD zif_prc_process~get_url_for_processed_object.
    " Same target as the demo: the equipment in the demo equipment app
    RETURN |#ABAP_PRC_Demo_Equipment-show&/Equipment(Identifier='{ i_processed_object }',IsActiveEntity=true)|.
  ENDMETHOD.

ENDCLASS.
```

### 7.7 `ZCL_{P}_WF_DECISION_PROC` – local types (`locals_imp`)

```abap
"! Carries out the decision of an approval request.
"! Approved: assigns the equipment to the first item without equipment of a service
"! contract that is open (A) or in process (B), by contract and item number - through
"! the service contract BO, so its lock applies.
"! Rejected: nothing to change; the step reports the rejection.
CLASS lcl_carry_out_decision DEFINITION INHERITING FROM zcl_prc_transition_handlr_base.
  PROTECTED SECTION.
    METHODS perform_transition         REDEFINITION.
    METHODS get_success_message        REDEFINITION.
    METHODS get_failure_message        REDEFINITION.
    METHODS get_message_prefix_for_log REDEFINITION.

  PRIVATE SECTION.
    CONSTANTS: BEGIN OF co_status,
                 approved TYPE c LENGTH 1 VALUE 'A',
                 rejected TYPE c LENGTH 1 VALUE 'R',
               END OF co_status.
    CONSTANTS: BEGIN OF co_lifecycle_status,
                 open       TYPE c LENGTH 1 VALUE 'A',
                 in_process TYPE c LENGTH 1 VALUE 'B',
               END OF co_lifecycle_status.

    DATA mv_equipment_id TYPE string.
    DATA mv_decided_by   TYPE string.
    DATA mv_rejected     TYPE abap_bool.
    DATA mv_contract_id  TYPE string.
    DATA mv_item_number  TYPE string.

    METHODS assign_to_free_item IMPORTING i_equipment_id TYPE ZR_PRC_ProcessedObject-ExternalProcessedObjectID
                                RAISING   zcx_prc_unit_of_work_failed.
ENDCLASS.


CLASS lcl_carry_out_decision IMPLEMENTATION.

  METHOD perform_transition.
    mv_equipment_id = i_processed_object_ext_id.

    SELECT SINGLE FROM zr_{p}_wf_approvalreq
           FIELDS Status, DecidedBy
           WHERE RequestUUID = @i_processed_object_ext_uuid
           INTO @DATA(ls_request).
    IF sy-subrc <> 0.
      " Approval request for equipment &1 not found
      MESSAGE e009(z{p}_wf) WITH i_processed_object_ext_id INTO DATA(lv_dummy_message) ##NEEDED.
      get_message_handler( )->add_message_from_sy( ).
    ENDIF.
    mv_decided_by = ls_request-DecidedBy.

    CASE ls_request-Status.
      WHEN co_status-rejected.
        mv_rejected = abap_true.
      WHEN co_status-approved.
        assign_to_free_item( i_processed_object_ext_id ).
      WHEN OTHERS.
        " Approval request for equipment &1 is not decided yet
        MESSAGE e010(z{p}_wf) WITH i_processed_object_ext_id INTO lv_dummy_message ##NEEDED.
        get_message_handler( )->add_message_from_sy( ).
    ENDCASE.
  ENDMETHOD.


  METHOD assign_to_free_item.
    SELECT FROM zr_prc_demo_servicecontractitm AS item
             INNER JOIN zr_prc_demo_servicecontract AS contract ON contract~UUID = item~ParentUUID
           FIELDS item~UUID, item~ItemNumber, contract~ServiceContractID
           WHERE item~EquipmentId         = @space
             AND contract~LifecycleStatus IN ( @co_lifecycle_status-open, @co_lifecycle_status-in_process )
           ORDER BY contract~ServiceContractID, item~ItemNumber
           INTO TABLE @DATA(lt_free_items)
           UP TO 1 ROWS.

    IF lt_free_items IS INITIAL.
      " No free item in an open or in-process service contract
      MESSAGE e007(z{p}_wf) INTO DATA(lv_dummy_message) ##NEEDED.
      get_message_handler( )->add_message_from_sy( ).
    ENDIF.

    DATA(ls_free_item) = lt_free_items[ 1 ].
    mv_contract_id = |{ ls_free_item-ServiceContractID ALPHA = OUT }|.
    mv_item_number = |{ ls_free_item-ItemNumber ALPHA = OUT }|.

    MODIFY ENTITIES OF zr_prc_demo_servicecontract
           ENTITY ServiceContractItem
           UPDATE FIELDS ( EquipmentId )
           WITH VALUE #( ( UUID = ls_free_item-UUID EquipmentId = i_equipment_id ) )
           FAILED DATA(ls_failed)
           REPORTED DATA(ls_reported).

    IF line_exists( ls_failed-servicecontractitem[ %fail-cause = if_abap_behv=>cause-locked ] ).
      " Service contract &1 is locked - the assignment will be retried
      MESSAGE e008(z{p}_wf) WITH mv_contract_id INTO lv_dummy_message ##NEEDED.
      get_message_handler( )->add_message_from_sy( ).
    ENDIF.
    " FAILED or an error in REPORTED fails the step
    get_message_handler( )->add_eml_modify_result( i_failed   = ls_failed
                                                   i_reported = ls_reported ).
  ENDMETHOD.


  METHOD get_success_message.
    IF mv_rejected = abap_true.
      " Assignment of equipment &1 rejected by &2
      MESSAGE s005(z{p}_wf) WITH mv_equipment_id mv_decided_by INTO DATA(lv_dummy_message) ##NEEDED.
    ELSE.
      " Equipment &1 assigned to service contract &2, item &3
      MESSAGE s004(z{p}_wf) WITH mv_equipment_id mv_contract_id mv_item_number INTO lv_dummy_message ##NEEDED.
    ENDIF.
    r_message = sy_message( ).
  ENDMETHOD.


  METHOD get_failure_message.
    " Equipment &1 could not be assigned to a service contract
    MESSAGE e006(z{p}_wf) WITH mv_equipment_id INTO DATA(lv_dummy_message) ##NEEDED.
    r_message = sy_message( ).
  ENDMETHOD.


  METHOD get_message_prefix_for_log.
    " Equipment &1:
    MESSAGE i001(z{p}_wf) WITH i_processed_object_ext_id INTO DATA(lv_dummy_message) ##NEEDED.
    r_message = sy_message( ).
  ENDMETHOD.

ENDCLASS.
```

### 7.8 `ZCL_{P}_WF_DECISION_PROC` – test classes (`testclasses`)

Identical to 7.5, with `NEW zcl_{p}_wf_decision_proc( )` in `setup`.

## 8. How to start the demo and where to see the result

Prerequisites (not part of the measurement): ABAP-PRC Core + Demos installed on 2023,
bgPF and the PRC retry job set up (as for the other PRC demos), demo equipments and
service contracts with free items exist (demo test data of the Tools repo / demo init).

1. ADT → service binding `ZUI_{P}_WF_APPR_O4` → entity `ApprovalRequest` → **Preview**.
2. **Create**: equipment (value help = demo equipments), approver (prefilled with your
   user), note → **Save**. Status `New`.
3. Refresh after a few seconds: status **Pending** (PRC step "open approval" ran).
4. Row button **Approve** (or **Reject**). Enabled only for the approver and status Pending.
5. Object page → facet **Processing (ABAP-PRC)**: two processes
   (`{P}_WF_REQUEST_APPROVAL`, `{P}_WF_DECISION`) with steps and messages, e.g.
   "Equipment 4711 assigned to service contract 100, item 10".
6. Same objects in the launchpad apps of the ABAP Processing Center (Processed Objects,
   filter process name `{P}_WF*`); the service contract app shows the equipment at the item.

Agent check without UI (optional, functional check 4): EML in a throw-away `$TMP` test
class (`RISK LEVEL HARMLESS`): `MODIFY ENTITIES OF zr_{p}_wf_approvalreq ENTITY
ApprovalRequest CREATE FIELDS ( EquipmentId Approver ) …` with `%is_draft = mk-off`,
`COMMIT ENTITIES`, wait, `SELECT` from `zr_prc_processedobjecttp` where
`ExternalProcessedObjectUUID` = request UUID; then `EXECUTE approve`, `COMMIT ENTITIES`.

## 9. Decisions and reasons

| Decision | Reason |
|---|---|
| Approval as **RAP approval inbox**, not SAP Business Workflow | Classic workflow needs a workflow template (SWDD) and usually a task (PFTC) – GUI tools that neither ARC-1 nor hand-written abapGit files can produce reliably (PDWS/PDTS XML). Flexible Workflow needs a scenario definition (SWDD_SCENARIO, GUI) plus "Manage Workflows" customizing. SAP Build Process Automation (CL_SWF_CPWF_*) needs a BTP subscription. None of them is buildable by both variants → no fair benchmark. |
| Two PRC processes instead of one with a waiting state | The PRC engine runs the transitions of an object one after another; there is no "wait for an external event" state. A failed "still pending" step would show as an error and run into the retry intervals. Two processes keep each step meaningful and green. Both carry the request UUID → one view in the object page. |
| `markPending` as BO action called by the PRC step | Status is read-only for consumers (strict 2). The action is the official way for the PRC step to change it; it is not exposed in the projection, so the UI cannot call it. |
| Upgrade path to a real workflow (not built, not measured) | A Standard-ABAP adapter class in `ZABAP_PRC_DEMO_WORKFLOW_NAC` would start a workflow template in the step `lcl_request_approval` via `SAP_WAPI_START_WORKFLOW` (object key = request UUID); the decision step of the template calls `approve`/`reject` of the BO via EML. The template itself is a one-time manual SWDD step. Everything else of this scenario stays unchanged. |
| Reuse of demo master data (equipment, service contract) | Same business case as "equipment assign", no new master data; same software component `ZLOCAL`, so ABAP Cloud allows the access without release contracts. |
| English texts only | Translation (.po / SE63) is not available via ARC-1 in the same way – it would distort the comparison. Added when the scenario moves into `abap-prc-demo`. |

## 10. Variant B – abapGit files and installer

Repository `marcelhermanns-create/abap-dev-benchmark`, branch `main`.

`.abapgit.xml` (repo root): like `abap-prc-demo/.abapgit.xml`, but **without**
`I18N_LANGUAGES` / `USE_LXE` (English only): `MASTER_LANGUAGE` E, `STARTING_FOLDER`
`/src/`, `FOLDER_LOGIC` FULL.

Files (folder `src/zabap_bench_b_wf/`, names lower case, `{p}` = `prb`):

```
package.devc.xml
zprb_wf.msag.xml
zprb_wfrq.tabl.xml
zprb_wfrq_d.tabl.xml
zr_prb_wf_approvalreq.ddls.asddls      + .ddls.xml (+ .ddls.baseinfo, if the pattern has it)
zc_prb_wf_approvalreq.ddls.asddls      + .ddls.xml
zr_prb_wf_approvalreq.bdef.asbdef      + .bdef.xml
zc_prb_wf_approvalreq.bdef.asbdef      + .bdef.xml
zc_prb_wf_approvalreq.ddlx.asddlxs     + .ddlx.xml
zui_prb_wf_appr_o4.srvd.srvdsrv        + .srvd.xml
zui_prb_wf_appr_o4.srvb.xml
zbp_r_prb_wf_approvalreq.clas.abap     + .clas.locals_imp.abap + .clas.xml
zcl_prb_wf_request_proc.clas.abap      + .clas.locals_imp.abap + .clas.testclasses.abap + .clas.xml
zcl_prb_wf_decision_proc.clas.abap     + .clas.locals_imp.abap + .clas.testclasses.abap + .clas.xml
```

Serialization pattern: the corresponding files of
`abap-prc-demo/src/zabap_prc_demo_ac/zabap_prc_demo_bapi_rap_ac/zabap_prc_demo_br_pp_prc_ac/`
(same object types). Tables: DD02V/DD09L/DD03P like `zprc_demo_brc.tabl.xml` /
`zprc_demo_brc_d.tabl.xml`. Classes with test classes: `<WITH_UNIT_TESTS>X</WITH_UNIT_TESTS>`
in `VSEOCLASS`. ABAP language version 5 (ABAP for Cloud Development) everywhere.

`installer/installation-descriptor.json` – shared by all scenarios of the repo; the part
of this scenario is the package/repository entry (merge with scenarios 2 and 3):

```json
{
  "schemaVersion": 1,
  "rootPackage": "ZABAP_BENCH_B",
  "manualContent": {
    "abapCloud": "ZABAP_BENCH_B_MANUAL",
    "standardAbap": "ZABAP_BENCH_B_MANUAL_NAC"
  },
  "packages": [],
  "repositories": [
    { "name": "Benchmark B", "url": "https://github.com/marcelhermanns-create/abap-dev-benchmark",
      "package": "ZABAP_BENCH_B", "optional": false, "dependsOn": [],
      "description": "Benchmark variant B (off-stack): scenarios 1-3. Requires ABAP-PRC Core and Demos." }
  ]
}
```

Pull: `ZAIK_INSTALL_AND_REPAIR` with `P_URL = https://github.com/marcelhermanns-create/abap-dev-benchmark`,
`P_ALL = ZABAP_BENCH_B`, `P_TEST = ' '`, `P_SAFE = 'X'`, `P_NODISP = 'X'` – started via
`SUBMIT … AND RETURN` from a throw-away `$TMP` test class (`RISK LEVEL HARMLESS`), as
described in `docs/abap-prc/arbeitsweise.md`. Then activate, publish the SRVB, run ABAP Unit.

## 11. Checked / assumed

Checked (in the local repos, i.e. the state installed on 2023 – **not checked in the system**,
the 2023 ARC-1 server was not connected while writing this spec):
- PRC APIs used: `ZIF_PRC_PROCESS` (only `supports_simulation` optional), `ZCL_PRC_TRANSITION_HANDLR_BASE`,
  `ZIF_PRC_MESSAGE_HANDLER` (`add_message_from_sy`, `add_eml_modify_result`),
  `ZCL_PRC_PROCESSING_API=>create_and_schedule_bgpf` with `tt_create_processed_objects`
  (`ZA_PRC_CreateProcessedObject`: `processedObject` CHAR 50, `processedObjectUUID`).
- `ZPRC_PROCESS_NAME` is CHAR 30. Demo objects used: `ZR_PRC_DEMO_Equipment` (Identifier CHAR 10),
  `ZI_PRC_DEMO_EquipmentVH`, `ZR_PRC_DEMO_ServiceContract` / `…Itm` (fields as in
  `ZCL_PRC_DEMO_EQUI_ASSIGN_PROC`), `ZR_PRC_ProcessedObjectTP`, `ZC_PRC_ProcessedObject/Step/Message`.
- Pattern of the save registration (additional save + cleanup buffer) = demo `ZBP_R_PRC_DEMO_BR_PPPRC`.
- Installer reads `installer/installation-descriptor.json` from the entry repo (branch main).

Assumed (to be confirmed during the build; a deviation is a finding, not a design task):
- `GET TIME STAMP FIELD` and `cl_abap_context_info=>get_user_technical_name( )` are allowed
  in ABAP for Cloud Development on 758 (both used widely; believed yes).
- Calculated elements (`case`) in the R view of a draft BO with the matching draft table
  fields `statustext` / `statuscriticality` activate on 758.
- `manualContent` in the descriptor: unclear whether required for a repo without manual
  content; the installer may create these packages. If the installer rejects or does not
  need it, adjust the descriptor (finding).
- The installer creates `ZABAP_BENCH_B` / `ZABAP_BENCH_B_WF` with software component `ZLOCAL`
  and language version 5 from the repo folders – not checked.
- Classic/flexible workflow APIs on 2023: not checked in the system (knowledge-based decision).
