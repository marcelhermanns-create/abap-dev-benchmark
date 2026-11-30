# Scenario 2 – Excel upload with staging app, then ABAP-PRC process

Binding build specification for the benchmark. Both variants build **exactly** the
objects below with **exactly** the given sources. The agent writes and activates; it
does not design. What is measured is "sources + activation time", not architecture.

- **Variant A (on-stack):** objects created directly in the system via ARC-1.
- **Variant B (off-stack):** abapGit files in this repository (`src/`), pulled into the
  system by `ZAIK_INSTALL_AND_REPAIR`, then activation / ABAP Unit via ARC-1.
- **Target system:** S/4HANA **2023** (SAP_BASIS 758), with ABAP-PRC core and demos and
  ZAIK installed.

Status markers used in this document: **checked** (read in the local repos or the system),
**assumed** (not checked, from documentation / experience), **not checked in system**.

---

## 0. Rules for the building agent

1. Replace the placeholders from section 2 everywhere (sources, names, texts). Nothing else
   is left to choice.
2. Sources are given complete. Copy them; formatting (indentation, comments) may follow
   the pretty printer.
3. If a given source does not compile or a test fails: make the **smallest** change that
   fixes it, and log every deviation in `results/scenario-2-deviations-<A|B>.md`
   (object, before, after, reason). Never change names, fields, behavior or UI.
4. Variant B: serialize every object in abapGit format following existing objects of the
   same type in `abap/abap-prc-demo/src` (examples in section 11). Master language
   English, translation German as `.po` file like the examples.
5. Done = all acceptance criteria of section 1 met, or the blocking criterion documented.

---

## 1. Goal and acceptance criteria

A user uploads an XLSX file in a Fiori Elements V4 draft app. The file is stored with
the upload, its rows are deserialized into staging lines (editable in the draft). After
activating, the user starts the processing: one ABAP-PRC processed object per staging
line runs through a payload-driven process (validate → create → check install →
install), visible in the PRC monitor and on the staging line.

| # | Criterion | How it is measured |
|---|---|---|
| AC1 | All 24 objects of section 3 (22 + deployment descriptor) exist in package `{PKG}` and are **active** | ARC-1: inactive objects list of the user is empty for these objects |
| AC2 | **Syntax check** clean (no errors) for all classes, CDS, BDEF | ARC-1 syntax check / activation log |
| AC3 | **ABAP Unit** green: `ZCL_{P}_XLS_PROC` (12 tests) and `ZCL_{P}_XLS_FILE` (4 tests) | ARC-1 ABAP Unit run, 16 tests, 0 failures |
| AC4 | Service binding `ZUI_{P}_XLSUPL_O4` **published**; FE preview of entity `Upload` shows list, object page with file upload field and line table | Publish state; preview opened once (manual check by Marcel allowed, then marked "manual") |
| AC5 | Running `ZCL_{P}_XLS_INIT` (classrun) creates the sample upload with **3 lines**, status `P` | Table `Z{P}_XU`: 1 row with description `Sample upload`, `STATUS = 'P'`, `LINE_COUNT = 3`; table `Z{P}_XL`: 3 rows |
| AC6 | **PRC run** created: 3 processed objects of process `{PN}`, after ≤ 2 min: `EQ-1000` FINISHED via INSTALL_EQUI, `EQ-1001` FINISHED without install, `EQ-1002` failed in step START→CREATE_EQUI with message `Z{P}_XLS/003` | `ZR_PRC_ProcessedObjectTP` where `ProcessName = '{PN}'` (state, message); visible in PRC monitor app |
| AC7 | German translations of section 9 present | Logon language DE: labels / message texts in German (Variant A: by any means ARC-1 offers – if none, record "not possible") |

Not part of the benchmark (no UI5 app): the launchpad app itself. The deployment
descriptor (section 7.7) is built, but `Deploy one app` of ZAIK needs the UI5 app (BSP
`{B}`), which does not exist → open point 1.

---

## 2. Placeholders

| Placeholder | Variant A | Variant B | Later in demo repo |
|---|---|---|---|
| `{P}` (upper) | `PRA` | `PRB` | `PRC_DEMO` |
| `{p}` (lower) | `pra` | `prb` | `prc_demo` |
| `{PKG}` | `ZABAP_BENCH_A_XU` (super `ZABAP_BENCH_A`) | `ZABAP_BENCH_B_XU` (super `ZABAP_BENCH_B`) | `ZABAP_PRC_DEMO_XLSX_UPLOAD` (super `ZABAP_PRC_DEMO_AC`) |
| `{PN}` process name | `PRA_XLS_EQUI` | `PRB_XLS_EQUI` | `PRC_DEMO_XLS_EQUI` |
| `{B}` BSP name of the (future) UI5 app | `ZPRAXLSUPL` | `ZPRBXLSUPL` | `ZPRCDEMOXLSUPL` |
| `{U}` UI5 app ID | `abap.bench.praxlsupl` | `abap.bench.prbxlsupl` | `abap.demo.processingcenter.demoxlsupl` |
| `{SO}` semantic object | `ABAP_PRC_PRA_XlsUpload` | `ABAP_PRC_PRB_XlsUpload` | `ABAP_PRC_Demo_XlsUpload` |

Packages (given by the coordinator): software component as in the PRC AC packages, ABAP
language version **ABAP for Cloud Development**, no transport layer → no request needed.
Package description `{PKG}`: `Benchmark scenario 2: Excel upload with staging (ABAP-PRC)`.

Name lengths are chosen for the longest prefix `PRC_DEMO` (tables ≤ 16, CDS / classes /
domains ≤ 30, message class ≤ 20, BSP ≤ 15) – checked by counting.

---

## 3. Object list (22 objects)

| # | Object | Type | Description (EN) |
|---|---|---|---|
| 1 | `Z{P}_XU` | TABL | `Excel upload` |
| 2 | `Z{P}_XU_D` | TABL | `Excel upload draft` |
| 3 | `Z{P}_XL` | TABL | `Excel staging line` |
| 4 | `Z{P}_XL_D` | TABL | `Excel staging line draft` |
| 5 | `Z{P}_XLS_STATUS` | DOMA | `Excel upload: status` |
| 6 | `Z{P}_XLS_STATUS` | DTEL | `Excel upload: status` |
| 7 | `ZI_{P}_XlsStatusVH` | DDLS | `Excel upload: status value help` |
| 8 | `ZR_{P}_XlsUpload` | DDLS | `Excel upload` |
| 9 | `ZR_{P}_XlsLine` | DDLS | `Excel staging line` |
| 10 | `ZC_{P}_XlsUpload` | DDLS | `Excel upload` |
| 11 | `ZC_{P}_XlsLine` | DDLS | `Excel staging line` |
| 12 | `ZR_{P}_XlsUpload` | BDEF | `Excel upload` |
| 13 | `ZC_{P}_XlsUpload` | BDEF | `Excel upload` |
| 14 | `ZC_{P}_XlsUpload` | DDLX | `Excel upload - UI` |
| 15 | `ZC_{P}_XlsLine` | DDLX | `Excel staging line - UI` |
| 16 | `ZUI_{P}_XLSUPL_O4` | SRVD | `Excel upload with staging` |
| 17 | `ZUI_{P}_XLSUPL_O4` | SRVB | `Excel upload with staging` (OData V4 – UI, published) |
| 18 | `ZBP_R_{P}_XLSUPLOAD` | CLAS | `Excel upload: behavior pool` |
| 19 | `ZCL_{P}_XLS_FILE` | CLAS | `Excel upload: read and write XLSX` |
| 20 | `ZCL_{P}_XLS_PROC` | CLAS | `Excel upload: PRC process` |
| 21 | `ZCL_{P}_XLS_INIT` | CLAS | `Excel upload: sample data` |
| 22 | `Z{P}_XLS` | MSAG | `Excel upload` |

Deployment descriptor (counted separately, section 7.7): `ZCL_{P}_DEPL_APP_XLS` (CLAS)
and `Z{P}_DEPL_APP_XLS` (ENHO, BAdI implementation) → **24 objects in total**.

Activation order (suggested): 22, 5, 6, 1–4, 7, 9, 8, 11, 10, 19, 20, 12, 18, 13, 14, 15,
16, 17, 21, deployment descriptor.

---

## 4. Tables

ABAP DDL source (Variant A pastes it; Variant B serializes it as `.tabl.xml`, pattern:
`zprc_demo_brc.tabl.xml` / `zprc_demo_brc_d.tabl.xml`). Delivery class A, data maintenance
restricted, ABAP language version 5 (ABAP Cloud).

### 4.1 `Z{P}_XU` – upload

```abap
@EndUserText.label : 'Excel upload'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table z{p}_xu {
  key client            : abap.clnt not null;
  key upload_uuid       : sysuuid_x16 not null;
  description           : abap.char(80);
  file_name             : abap.char(128);
  mime_type             : abap.char(128);
  attachment            : abap.rawstring(0);
  status                : z{p}_xls_status;
  status_criticality    : abap.int1;
  line_count            : abap.int4;
  created_by            : abp_creation_user;
  created_at            : abp_creation_tstmpl;
  local_last_changed_by : abp_locinst_lastchange_user;
  local_last_changed_at : abp_locinst_lastchange_tstmpl;
  last_changed_at       : abp_lastchange_tstmpl;
}
```

### 4.2 `Z{P}_XU_D` – upload draft

```abap
@EndUserText.label : 'Excel upload draft'
@AbapCatalog.enhancement.category : #EXTENSIBLE_ANY
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table z{p}_xu_d {
  key mandt          : mandt not null;
  key uploaduuid     : sysuuid_x16 not null;
  description        : abap.char(80);
  filename           : abap.char(128);
  mimetype           : abap.char(128);
  attachment         : abap.rawstring(0);
  status             : z{p}_xls_status;
  statuscriticality  : abap.int1;
  linecount          : abap.int4;
  createdby          : abp_creation_user;
  createdat          : abp_creation_tstmpl;
  locallastchangedby : abp_locinst_lastchange_user;
  locallastchangedat : abp_locinst_lastchange_tstmpl;
  lastchangedat      : abp_lastchange_tstmpl;
  "%admin"           : include sych_bdl_draft_admin_inc;
}
```

### 4.3 `Z{P}_XL` – staging line

```abap
@EndUserText.label : 'Excel staging line'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table z{p}_xl {
  key client            : abap.clnt not null;
  key line_uuid         : sysuuid_x16 not null;
  upload_uuid           : sysuuid_x16;
  line_number           : abap.int4;
  equipment_id          : abap.char(10);
  equipment_category    : abap.char(10);
  serial_number         : abap.char(18);
  install_location      : abap.char(30);
  local_last_changed_at : abp_locinst_lastchange_tstmpl;
}
```

### 4.4 `Z{P}_XL_D` – staging line draft

```abap
@EndUserText.label : 'Excel staging line draft'
@AbapCatalog.enhancement.category : #EXTENSIBLE_ANY
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table z{p}_xl_d {
  key mandt          : mandt not null;
  key lineuuid       : sysuuid_x16 not null;
  uploaduuid         : sysuuid_x16;
  linenumber         : abap.int4;
  equipmentid        : abap.char(10);
  equipmentcategory  : abap.char(10);
  serialnumber       : abap.char(18);
  installlocation    : abap.char(30);
  locallastchangedat : abp_locinst_lastchange_tstmpl;
  "%admin"           : include sych_bdl_draft_admin_inc;
}
```

---

## 5. Domain, data element, message class

### 5.1 Domain `Z{P}_XLS_STATUS`

CHAR 1, output length 1, fixed values (value table none):

| Pos | Value | Text EN | Text DE |
|---|---|---|---|
| 1 | `N` | `New` | `Neu` |
| 2 | `R` | `Ready for processing` | `Bereit zur Verarbeitung` |
| 3 | `P` | `Processing started` | `Verarbeitung gestartet` |
| 4 | `E` | `Error` | `Fehler` |

### 5.2 Data element `Z{P}_XLS_STATUS`

Domain `Z{P}_XLS_STATUS`. Labels EN: short `Status`, medium `Status`, long `Upload status`,
heading `Status`. DE: `Status` / `Status` / `Upload-Status` / `Status`.

### 5.3 Message class `Z{P}_XLS`

| No | EN | DE |
|---|---|---|
| 001 | `Equipment &1:` | `Equipment &1:` |
| 002 | `Row data of equipment &1 validated` | `Zeilendaten von Equipment &1 geprüft` |
| 003 | `Equipment category is missing` | `Equipmentkategorie fehlt` |
| 004 | `Row data of equipment &1 could not be validated` | `Zeilendaten von Equipment &1 konnten nicht geprüft werden` |
| 005 | `Equipment &1 created (simulated)` | `Equipment &1 angelegt (simuliert)` |
| 006 | `Equipment &1 needs no installation` | `Equipment &1 muss nicht eingebaut werden` |
| 007 | `Equipment &1 is to be installed at &2` | `Equipment &1 wird in &2 eingebaut` |
| 008 | `Equipment &1 installed at &2 (simulated)` | `Equipment &1 in &2 eingebaut (simuliert)` |
| 010 | `File could not be read as XLSX: &1` | `Datei konnte nicht als XLSX gelesen werden: &1` |
| 011 | `File contains no data rows (row 1 is the header)` | `Datei enthält keine Datenzeilen (Zeile 1 ist die Überschrift)` |
| 012 | `&1 rows read from file &2` | `&1 Zeilen aus Datei &2 gelesen` |
| 013 | `Processing of &1 rows started` | `Verarbeitung von &1 Zeilen gestartet` |
| 014 | `Equipment ID is missing` | `Equipment-ID fehlt` |

---

## 6. CDS

### 6.1 `ZI_{P}_XlsStatusVH`

Uses `ZI_PRC_DomainValues` of the PRC core (checked: local repo `abap-prc`, used the same
way by `ZI_PRC_DEMO_BR_ErrorModeVH`).

```cds
@AbapCatalog.viewEnhancementCategory: [ #NONE ]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Excel upload: status value help'
@ObjectModel.resultSet.sizeCategory: #XS

define view entity ZI_{P}_XlsStatusVH
  as select from ZI_PRC_DomainValues( p_domain_name: 'Z{P}_XLS_STATUS' )
{
      @ObjectModel.text.element: [ 'Text' ]
  key Value as Status,
      @Semantics.text: true
      Text
}
```

### 6.2 `ZR_{P}_XlsUpload`

```cds
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Excel upload'
@Metadata.allowExtensions: true

define root view entity ZR_{P}_XlsUpload
  as select from z{p}_xu
  composition [0..*] of ZR_{P}_XlsLine     as _Line
  association [0..1] to ZI_{P}_XlsStatusVH as _Status on $projection.Status = _Status.Status
{
  key upload_uuid           as UploadUUID,
      description           as Description,

      // The uploaded file itself is stored with the upload
      @Semantics.largeObject: { mimeType: 'MimeType',
                                fileName: 'FileName',
                                contentDispositionPreference: #ATTACHMENT,
                                acceptableMimeTypes: [ 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' ] }
      attachment            as Attachment,
      @Semantics.mimeType: true
      mime_type             as MimeType,
      file_name             as FileName,

      @ObjectModel.foreignKey.association: '_Status'
      status                as Status,
      status_criticality    as StatusCriticality,
      line_count            as LineCount,

      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,

      _Line,
      _Status
}
```

### 6.3 `ZR_{P}_XlsLine`

```cds
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Excel staging line'
@Metadata.allowExtensions: true

define view entity ZR_{P}_XlsLine
  as select from z{p}_xl
  association to parent ZR_{P}_XlsUpload as _Upload on $projection.UploadUUID = _Upload.UploadUUID
  // The PRC processes of this line: processed object UUID = line UUID
  association [0..*] to ZR_PRC_ProcessedObjectTP as _ProcessedObject
    on  $projection.LineUUID         = _ProcessedObject.ExternalProcessedObjectUUID
    and _ProcessedObject.ProcessName = '{PN}'
{
  key line_uuid             as LineUUID,
      upload_uuid           as UploadUUID,
      line_number           as LineNumber,
      equipment_id          as EquipmentID,
      equipment_category    as EquipmentCategory,
      serial_number         as SerialNumber,
      install_location      as InstallLocation,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,

      _Upload,
      _ProcessedObject
}
```

### 6.4 `ZC_{P}_XlsUpload`

```cds
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Excel upload'
@Metadata.allowExtensions: true

define root view entity ZC_{P}_XlsUpload
  provider contract transactional_query
  as projection on ZR_{P}_XlsUpload
{
  key UploadUUID,
      Description,
      Attachment,
      MimeType,
      FileName,
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZI_{P}_XlsStatusVH', element: 'Status' } } ]
      @ObjectModel.text.element: [ 'StatusText' ]
      Status,
      _Status.Text as StatusText,
      StatusCriticality,
      LineCount,
      CreatedBy,
      CreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt,

      _Line : redirected to composition child ZC_{P}_XlsLine,
      _Status
}
```

### 6.5 `ZC_{P}_XlsLine`

```cds
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Excel staging line'
@Metadata.allowExtensions: true

define view entity ZC_{P}_XlsLine
  as projection on ZR_{P}_XlsLine
{
  key LineUUID,
      UploadUUID,
      LineNumber,
      EquipmentID,
      EquipmentCategory,
      SerialNumber,
      InstallLocation,
      LocalLastChangedAt,

      _Upload          : redirected to parent ZC_{P}_XlsUpload,
      // With the PRC's own UI annotations (pattern: ZC_PRC_DEMO_BR_PpPrc)
      _ProcessedObject : redirected to ZC_PRC_ProcessedObject
}
```

---

## 7. RAP behavior and classes

### 7.1 BDEF `ZR_{P}_XlsUpload`

```abap
managed implementation in class zbp_r_{p}_xlsupload unique;
strict ( 2 );
with draft;

// Upload of an XLSX file: the file is stored, its rows become staging lines.
// Start processing registers one ABAP-PRC processed object per line (save sequence).
define behavior for ZR_{P}_XlsUpload alias Upload
persistent table z{p}_xu
draft table z{p}_xu_d
etag master LocalLastChangedAt
lock master total etag LastChangedAt
authorization master ( global )
with additional save and cleanup
{
  field ( numbering : managed, readonly ) UploadUUID;
  field ( readonly ) Status, StatusCriticality, LineCount,
                     CreatedBy, CreatedAt, LocalLastChangedBy, LocalLastChangedAt, LastChangedAt;
  field ( mandatory ) Description;

  create;
  update;
  delete;

  association _Line { create; with draft; }

  // A new file replaces the staging lines of the previous one
  determination deserialize on modify { create; field Attachment; }

  // Only for an active upload in status R (ready)
  action ( features : instance ) startProcessing result [1] $self;

  draft action ( features : instance ) Edit;
  draft action Activate optimized;
  draft action Discard;
  draft action Resume;
  draft determine action Prepare;

  side effects
  {
    field Attachment affects entity _Line, field Status, field StatusCriticality, field LineCount;
    action startProcessing affects field Status, field StatusCriticality,
                                   permissions ( action startProcessing, action Edit );
  }

  mapping for z{p}_xu
    {
      UploadUUID         = upload_uuid;
      Description        = description;
      FileName           = file_name;
      MimeType           = mime_type;
      Attachment         = attachment;
      Status             = status;
      StatusCriticality  = status_criticality;
      LineCount          = line_count;
      CreatedBy          = created_by;
      CreatedAt          = created_at;
      LocalLastChangedBy = local_last_changed_by;
      LocalLastChangedAt = local_last_changed_at;
      LastChangedAt      = last_changed_at;
    }
}

define behavior for ZR_{P}_XlsLine alias Line
persistent table z{p}_xl
draft table z{p}_xl_d
etag master LocalLastChangedAt
lock dependent by _Upload
authorization dependent by _Upload
{
  field ( numbering : managed, readonly ) LineUUID;
  field ( readonly ) UploadUUID, LineNumber, LocalLastChangedAt;

  update;
  delete;

  association _Upload { with draft; }

  mapping for z{p}_xl
    {
      LineUUID           = line_uuid;
      UploadUUID         = upload_uuid;
      LineNumber         = line_number;
      EquipmentID        = equipment_id;
      EquipmentCategory  = equipment_category;
      SerialNumber       = serial_number;
      InstallLocation    = install_location;
      LocalLastChangedAt = local_last_changed_at;
    }
}
```

### 7.2 BDEF `ZC_{P}_XlsUpload`

Lines are only created from the file: the projection does not expose create-by-association.

```abap
projection;
strict ( 2 );
use draft;
use side effects;

define behavior for ZC_{P}_XlsUpload alias Upload
{
  use create;
  use update;
  use delete;

  use action startProcessing;

  use action Edit;
  use action Activate;
  use action Discard;
  use action Resume;
  use action Prepare;

  use association _Line { with draft; }
}

define behavior for ZC_{P}_XlsLine alias Line
{
  use update;
  use delete;

  use association _Upload { with draft; }
}
```

### 7.3 Behavior pool `ZBP_R_{P}_XLSUPLOAD`

Global class:

```abap
CLASS zbp_r_{p}_xlsupload DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF zr_{p}_xlsupload.
ENDCLASS.

CLASS zbp_r_{p}_xlsupload IMPLEMENTATION.
ENDCLASS.
```

Local types (`locals_imp`):

```abap
"! Status of an upload (domain Z{P}_XLS_STATUS) and its criticality
CLASS lcl_status DEFINITION FINAL ABSTRACT.
  PUBLIC SECTION.
    CONSTANTS: BEGIN OF co_status,
                 new        TYPE z{p}_xls_status VALUE 'N',
                 ready      TYPE z{p}_xls_status VALUE 'R',
                 processing TYPE z{p}_xls_status VALUE 'P',
                 error      TYPE z{p}_xls_status VALUE 'E',
               END OF co_status.

    CLASS-METHODS criticality IMPORTING i_status        TYPE z{p}_xls_status
                              RETURNING VALUE(r_result) TYPE int1.
ENDCLASS.


CLASS lcl_status IMPLEMENTATION.
  METHOD criticality.
    r_result = SWITCH #( i_status WHEN co_status-error      THEN 1
                                  WHEN co_status-ready      THEN 2
                                  WHEN co_status-processing THEN 3
                                  ELSE 0 ).
  ENDMETHOD.
ENDCLASS.


"! Work for the save, collected by the action. Keys only.
"! Cleared by the saver's CLEANUP - after every save and after ROLLBACK ENTITIES.
CLASS lcl_buffer DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES tt_keys TYPE SORTED TABLE OF sysuuid_x16 WITH UNIQUE KEY table_line.
    "! Uploads whose lines are registered as PRC processed objects in the save
    CLASS-DATA start_processing TYPE tt_keys.
    CLASS-METHODS clear.
ENDCLASS.


CLASS lcl_buffer IMPLEMENTATION.
  METHOD clear.
    CLEAR start_processing.
  ENDMETHOD.
ENDCLASS.


CLASS lhc_upload DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS co_msgid TYPE symsgid VALUE 'Z{P}_XLS'.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Upload RESULT result.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Upload RESULT result.

    METHODS deserialize FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Upload~deserialize.

    METHODS startprocessing FOR MODIFY
      IMPORTING keys FOR ACTION Upload~startProcessing RESULT result.
ENDCLASS.


CLASS lhc_upload IMPLEMENTATION.

  METHOD get_global_authorizations.
    result = VALUE #( %create                 = if_abap_behv=>auth-allowed
                      %update                 = if_abap_behv=>auth-allowed
                      %delete                 = if_abap_behv=>auth-allowed
                      %action-startProcessing = if_abap_behv=>auth-allowed ).
  ENDMETHOD.


  METHOD get_instance_features.
    " Start: only an active upload that is ready. Edit: not once the processing started.
    READ ENTITIES OF zr_{p}_xlsupload IN LOCAL MODE
         ENTITY Upload FIELDS ( Status ) WITH CORRESPONDING #( keys )
         RESULT DATA(uploads)
         FAILED failed.

    result = VALUE #( FOR upload IN uploads
                      ( %tky                    = upload-%tky
                        %action-startProcessing = COND #( WHEN upload-%is_draft = if_abap_behv=>mk-off
                                                           AND upload-Status    = lcl_status=>co_status-ready
                                                          THEN if_abap_behv=>fc-o-enabled
                                                          ELSE if_abap_behv=>fc-o-disabled )
                        %action-Edit            = COND #( WHEN upload-Status = lcl_status=>co_status-processing
                                                          THEN if_abap_behv=>fc-o-disabled
                                                          ELSE if_abap_behv=>fc-o-enabled ) ) ).
  ENDMETHOD.


  METHOD deserialize.
    DATA updates TYPE TABLE FOR UPDATE zr_{p}_xlsupload\\Upload.
    DATA creates TYPE TABLE FOR CREATE zr_{p}_xlsupload\\Upload\_Line.

    READ ENTITIES OF zr_{p}_xlsupload IN LOCAL MODE
         ENTITY Upload FIELDS ( Attachment FileName ) WITH CORRESPONDING #( keys )
         RESULT DATA(uploads).

    " A new file replaces the lines of the previous one
    READ ENTITIES OF zr_{p}_xlsupload IN LOCAL MODE
         ENTITY Upload BY \_Line FIELDS ( LineUUID ) WITH CORRESPONDING #( keys )
         RESULT DATA(old_lines).
    IF old_lines IS NOT INITIAL.
      MODIFY ENTITIES OF zr_{p}_xlsupload IN LOCAL MODE
             ENTITY Line DELETE FROM VALUE #( FOR old IN old_lines ( %tky = old-%tky ) ).
    ENDIF.

    LOOP AT uploads INTO DATA(upload).
      DATA(rows)  = VALUE zcl_{p}_xls_file=>tt_row( ).
      DATA(error) = ``.
      IF upload-Attachment IS NOT INITIAL.
        zcl_{p}_xls_file=>read( EXPORTING i_file_content = upload-Attachment
                                IMPORTING e_rows         = rows
                                          e_error        = error ).
      ENDIF.

      DATA(status) = COND z{p}_xls_status( WHEN upload-Attachment IS INITIAL          THEN lcl_status=>co_status-new
                                           WHEN error IS NOT INITIAL OR rows IS INITIAL THEN lcl_status=>co_status-error
                                           ELSE lcl_status=>co_status-ready ).

      APPEND VALUE #( %tky              = upload-%tky
                      Status            = status
                      StatusCriticality = lcl_status=>criticality( status )
                      LineCount         = lines( rows ) ) TO updates.

      IF status = lcl_status=>co_status-ready.
        APPEND VALUE #( %tky    = upload-%tky
                        %target = VALUE #( FOR row IN rows INDEX INTO index
                                           ( %cid              = |L{ index }-{ upload-UploadUUID }|
                                             %is_draft         = upload-%is_draft
                                             LineNumber        = row-line_number
                                             EquipmentID       = row-equipment_id
                                             EquipmentCategory = row-equipment_category
                                             SerialNumber      = row-serial_number
                                             InstallLocation   = row-install_location ) ) ) TO creates.
      ENDIF.

      " One message per upload, bound to the file field
      DATA(msg) = COND #(
        WHEN error IS NOT INITIAL
        THEN new_message( id = co_msgid number = '010' severity = if_abap_behv_message=>severity-error v1 = error )
        WHEN status = lcl_status=>co_status-error
        THEN new_message( id = co_msgid number = '011' severity = if_abap_behv_message=>severity-error )
        WHEN status = lcl_status=>co_status-ready
        THEN new_message( id = co_msgid number = '012' severity = if_abap_behv_message=>severity-success
                          v1 = lines( rows ) v2 = upload-FileName ) ).
      IF msg IS BOUND.
        APPEND VALUE #( %tky                = upload-%tky
                        %element-Attachment = if_abap_behv=>mk-on
                        %msg                = msg ) TO reported-upload.
      ENDIF.
    ENDLOOP.

    MODIFY ENTITIES OF zr_{p}_xlsupload IN LOCAL MODE
           ENTITY Upload
             UPDATE FIELDS ( Status StatusCriticality LineCount ) WITH updates
           ENTITY Upload
             CREATE BY \_Line
             FIELDS ( LineNumber EquipmentID EquipmentCategory SerialNumber InstallLocation ) WITH creates.
  ENDMETHOD.


  METHOD startprocessing.
    " Only remembered - the processed objects are registered in the save sequence
    LOOP AT keys INTO DATA(key).
      INSERT key-UploadUUID INTO TABLE lcl_buffer=>start_processing.
    ENDLOOP.

    MODIFY ENTITIES OF zr_{p}_xlsupload IN LOCAL MODE
           ENTITY Upload
           UPDATE FIELDS ( Status StatusCriticality )
           WITH VALUE #( FOR k IN keys
                         ( %tky              = k-%tky
                           Status            = lcl_status=>co_status-processing
                           StatusCriticality = lcl_status=>criticality( lcl_status=>co_status-processing ) ) ).

    READ ENTITIES OF zr_{p}_xlsupload IN LOCAL MODE
         ENTITY Upload ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(uploads).
    result = VALUE #( FOR upload IN uploads ( %tky = upload-%tky %param = upload ) ).

    LOOP AT uploads INTO DATA(started).
      APPEND VALUE #( %tky = started-%tky
                      %msg = new_message( id       = co_msgid
                                          number   = '013'
                                          severity = if_abap_behv_message=>severity-success
                                          v1       = started-LineCount ) ) TO reported-upload.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.


"! Saver: registers one PRC processed object per staging line. No COMMIT here:
"! the RAP commit saves the processed objects and starts bgPF.
CLASS lsc_zr_{p}_xlsupload DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS save_modified REDEFINITION.
    METHODS cleanup       REDEFINITION.
ENDCLASS.


CLASS lsc_zr_{p}_xlsupload IMPLEMENTATION.

  METHOD save_modified.
    CHECK lcl_buffer=>start_processing IS NOT INITIAL.

    READ ENTITIES OF zr_{p}_xlsupload IN LOCAL MODE
         ENTITY Upload BY \_Line ALL FIELDS
         WITH VALUE #( FOR uuid IN lcl_buffer=>start_processing ( UploadUUID = uuid ) )
         RESULT DATA(lines).

    TRY.
        zcl_prc_processing_api=>get_instance( )->create_and_schedule_bgpf(
            VALUE #( FOR line IN lines
                     ( processName         = zcl_{p}_xls_proc=>co_process_name
                       factoryClassName    = zcl_{p}_xls_proc=>co_class_name
                       processedObject     = COND #( WHEN line-EquipmentID IS INITIAL
                                                     THEN |Row { line-LineNumber }|
                                                     ELSE line-EquipmentID )
                       processedObjectUUID = line-LineUUID
                       payloadJson         = zcl_{p}_xls_proc=>to_payload(
                                                 VALUE #( line_number        = line-LineNumber
                                                          equipment_id       = line-EquipmentID
                                                          equipment_category = line-EquipmentCategory
                                                          serial_number      = line-SerialNumber
                                                          install_location   = line-InstallLocation ) ) ) ) ).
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

### 7.4 `ZCL_{P}_XLS_FILE` – read and write XLSX (XCO)

XCO classes `XCO_CP_XLSX`, `XCO_CP_XLSX_SELECTION`, `XCO_CP_XLSX_READ_ACCESS`,
`XCO_CP_JSON` and the method chain: **assumed** for 2023 (seen on a 2025 system before the
target was corrected; **not checked in the 2023 system**).

```abap
"! <p class="shorttext synchronized">Excel upload: read and write XLSX</p>
"! Columns A-D of the first worksheet; row 1 is the header.
CLASS zcl_{p}_xls_file DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    "! One data row; LINE_NUMBER = row number in Excel
    TYPES: BEGIN OF ty_row,
             line_number        TYPE i,
             equipment_id       TYPE c LENGTH 10,
             equipment_category TYPE c LENGTH 10,
             serial_number      TYPE c LENGTH 18,
             install_location   TYPE c LENGTH 30,
           END OF ty_row,
           tt_row TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.

    "! Cell values of one row as text, columns A-D
    TYPES: BEGIN OF ty_cells,
             a TYPE string,
             b TYPE string,
             c TYPE string,
             d TYPE string,
           END OF ty_cells,
           tt_cells TYPE STANDARD TABLE OF ty_cells WITH EMPTY KEY.

    CONSTANTS co_mime_type TYPE string VALUE `application/vnd.openxmlformats-officedocument.spreadsheetml.sheet`.

    "! Reads the data rows (from row 2). Empty rows are skipped; IDs and categories in upper case.
    "!
    "! @parameter i_file_content | XLSX file.
    "! @parameter e_rows         | Data rows; initial on error.
    "! @parameter e_error        | Text of the error if the file is no readable XLSX.
    CLASS-METHODS read IMPORTING i_file_content TYPE xstring
                       EXPORTING e_rows         TYPE tt_row
                                 e_error        TYPE string.

    "! Writes the rows into columns A-D of a new XLSX file, starting in row 1.
    CLASS-METHODS write IMPORTING i_cells               TYPE tt_cells
                        RETURNING VALUE(r_file_content) TYPE xstring.

    "! The sample file of the scenario: header and 3 rows.
    CLASS-METHODS sample RETURNING VALUE(r_file_content) TYPE xstring.

ENDCLASS.


CLASS zcl_{p}_xls_file IMPLEMENTATION.

  METHOD read.
    DATA cells TYPE tt_cells.

    CLEAR: e_rows, e_error.
    TRY.
        DATA(worksheet) = xco_cp_xlsx=>document->for_file_content( i_file_content
                            )->read_access( )->get_workbook( )->worksheet->at_position( 1 ).
        DATA(pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                          )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
                          )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'D' )
                          )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )
                          )->get_pattern( ).
        worksheet->select( pattern )->row_stream( )->operation->write_to( REF #( cells )
          )->set_value_transformation( xco_cp_xlsx_read_access=>value_transformation->string_value
          )->if_xco_xlsx_ra_operation~execute( ).
      CATCH cx_root INTO DATA(exception).
        e_error = exception->get_text( ).
        RETURN.
    ENDTRY.

    LOOP AT cells INTO DATA(cell).
      DATA(line_number) = sy-tabix + 1.
      IF condense( val = cell-a ) IS INITIAL AND condense( val = cell-b ) IS INITIAL
     AND condense( val = cell-c ) IS INITIAL AND condense( val = cell-d ) IS INITIAL.
        CONTINUE.
      ENDIF.
      APPEND VALUE #( line_number        = line_number
                      equipment_id       = to_upper( condense( val = cell-a ) )
                      equipment_category = to_upper( condense( val = cell-b ) )
                      serial_number      = condense( val = cell-c )
                      install_location   = condense( val = cell-d ) ) TO e_rows.
    ENDLOOP.
  ENDMETHOD.


  METHOD write.
    DATA(cells)        = i_cells.
    DATA(write_access) = xco_cp_xlsx=>document->empty( )->write_access( ).
    DATA(worksheet)    = write_access->get_workbook( )->worksheet->at_position( 1 ).
    DATA(pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
                      )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
                      )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'D' )
                      )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 1 )
                      )->get_pattern( ).
    worksheet->select( pattern )->row_stream( )->operation->write_from( REF #( cells ) )->execute( ).
    r_file_content = write_access->get_file_content( ).
  ENDMETHOD.


  METHOD sample.
    r_file_content = write( VALUE #( ( a = `Equipment` b = `Category` c = `Serial Number` d = `Installation Location` )
                                     ( a = `EQ-1000`   b = `PUMP`     c = `SN-0001`       d = `PLANT-01/HALL-A` )
                                     ( a = `EQ-1001`   b = `MOTOR`    c = `SN-0002`       d = `` )
                                     ( a = `EQ-1002`   b = ``         c = `SN-0003`       d = `PLANT-01/HALL-B` ) ) ) ##NO_TEXT.
  ENDMETHOD.

ENDCLASS.
```

Test class (`testclasses`):

```abap
CLASS ltc_file DEFINITION FINAL FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS reads_sample              FOR TESTING.
    METHODS skips_empty_rows          FOR TESTING.
    METHODS header_only_gives_no_rows FOR TESTING.
    METHODS invalid_file_gives_error  FOR TESTING.
ENDCLASS.


CLASS ltc_file IMPLEMENTATION.

  METHOD reads_sample.
    zcl_{p}_xls_file=>read( EXPORTING i_file_content = zcl_{p}_xls_file=>sample( )
                            IMPORTING e_rows         = DATA(rows)
                                      e_error        = DATA(error) ).

    cl_abap_unit_assert=>assert_initial( error ).
    cl_abap_unit_assert=>assert_equals(
        exp = VALUE zcl_{p}_xls_file=>tt_row(
                ( line_number = 2 equipment_id = 'EQ-1000' equipment_category = 'PUMP'
                  serial_number = 'SN-0001' install_location = 'PLANT-01/HALL-A' )
                ( line_number = 3 equipment_id = 'EQ-1001' equipment_category = 'MOTOR'
                  serial_number = 'SN-0002' )
                ( line_number = 4 equipment_id = 'EQ-1002'
                  serial_number = 'SN-0003' install_location = 'PLANT-01/HALL-B' ) )
        act = rows ).
  ENDMETHOD.

  METHOD skips_empty_rows.
    DATA(file) = zcl_{p}_xls_file=>write( VALUE #( ( a = `Equipment` b = `Category` )
                                                   ( a = `eq-1`      b = `pump` )
                                                   ( )
                                                   ( a = `EQ-3` ) ) ).

    zcl_{p}_xls_file=>read( EXPORTING i_file_content = file
                            IMPORTING e_rows         = DATA(rows) ).

    " Only count and content: whether XCO returns the empty row is not asserted
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( rows ) ).
    cl_abap_unit_assert=>assert_equals( exp = 'EQ-1' act = rows[ 1 ]-equipment_id ).
    cl_abap_unit_assert=>assert_equals( exp = 'PUMP' act = rows[ 1 ]-equipment_category ).
    cl_abap_unit_assert=>assert_equals( exp = 'EQ-3' act = rows[ 2 ]-equipment_id ).
  ENDMETHOD.

  METHOD header_only_gives_no_rows.
    DATA(file) = zcl_{p}_xls_file=>write( VALUE #( ( a = `Equipment` b = `Category` ) ) ).

    zcl_{p}_xls_file=>read( EXPORTING i_file_content = file
                            IMPORTING e_rows         = DATA(rows) ).

    cl_abap_unit_assert=>assert_initial( rows ).
  ENDMETHOD.

  METHOD invalid_file_gives_error.
    zcl_{p}_xls_file=>read( EXPORTING i_file_content = CONV xstring( 'DEADBEEF' )
                            IMPORTING e_rows         = DATA(rows)
                                      e_error        = DATA(error) ).

    cl_abap_unit_assert=>assert_not_initial( error ).
    cl_abap_unit_assert=>assert_initial( rows ).
  ENDMETHOD.

ENDCLASS.
```

### 7.5 `ZCL_{P}_XLS_PROC` – PRC process

Pattern: `ZCL_PRC_DEMO_CREATE_EQUI_PROC` (RFC inbound demo, checked in local repo), but
deterministic: the payload decides, no simulated errors. State graph:

```
START --validate--> CREATE_EQUI --create--> CHECK_INSTALL --(location)--> INSTALL_EQUI --> FINISHED
                                                          \--(no location)--------------> FINISHED
```

Global class:

```abap
"! <p class="shorttext synchronized">Excel upload: PRC process</p>
"! One processed object per staging line; the payload is the line as JSON.
"! Validation fails without equipment ID or category; the installation location decides the fork.
CLASS zcl_{p}_xls_proc DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_prc_process.

    ALIASES tt_transition FOR zif_prc_process~tt_transition.
    ALIASES ty_state      FOR zif_prc_process~ty_state.

    CONSTANTS co_create_equi   TYPE ty_state VALUE 'CREATE_EQUI'.
    CONSTANTS co_check_install TYPE ty_state VALUE 'CHECK_INSTALL'.
    CONSTANTS co_install_equi  TYPE ty_state VALUE 'INSTALL_EQUI'.

    CONSTANTS co_class_name   TYPE zprc_process_impl_class VALUE 'ZCL_{P}_XLS_PROC'.
    CONSTANTS co_process_name TYPE zprc_process_name       VALUE '{PN}'.

    "! Staging line as payload (JSON, PascalCase names)
    CLASS-METHODS to_payload IMPORTING i_row                 TYPE zcl_{p}_xls_file=>ty_row
                             RETURNING VALUE(r_payload_json) TYPE zprc_payload_json.

    "! Payload back to the staging line
    CLASS-METHODS from_payload IMPORTING i_payload_json TYPE zprc_payload_json
                               RETURNING VALUE(r_row)   TYPE zcl_{p}_xls_file=>ty_row.

ENDCLASS.


CLASS zcl_{p}_xls_proc IMPLEMENTATION.

  METHOD zif_prc_process~get_transitions.
    r_transitions = VALUE tt_transition( ( start_state = zif_prc_process~co_start end_state = co_create_equi )
                                         ( start_state = co_create_equi           end_state = co_check_install )
                                         ( start_state = co_check_install         end_state = co_install_equi )
                                         ( start_state = co_check_install         end_state = zif_prc_process~co_finished )
                                         ( start_state = co_install_equi          end_state = zif_prc_process~co_finished ) ).
  ENDMETHOD.


  METHOD zif_prc_process~get_transition_handler.
    CASE i_start_state.
      WHEN zif_prc_process~co_start.
        r_transition_handler = NEW lcl_validate( ).
      WHEN co_create_equi.
        r_transition_handler = NEW lcl_create_equi( ).
      WHEN co_check_install.
        r_transition_handler = NEW lcl_check_install( ).
      WHEN co_install_equi.
        r_transition_handler = NEW lcl_install_equi( ).
    ENDCASE.
  ENDMETHOD.


  METHOD zif_prc_process~get_url_for_processed_object.
    " No link: the scenario only simulates the creation, the equipments do not exist
    CLEAR r_relative_url.
  ENDMETHOD.


  METHOD to_payload.
    r_payload_json = xco_cp_json=>data->from_abap( i_row )->apply(
                       VALUE #( ( xco_cp_json=>transformation->underscore_to_pascal_case ) ) )->to_string( ).
  ENDMETHOD.


  METHOD from_payload.
    xco_cp_json=>data->from_string( i_payload_json )->apply(
      VALUE #( ( xco_cp_json=>transformation->pascal_case_to_underscore ) ) )->write_to( REF #( r_row ) ).
  ENDMETHOD.

ENDCLASS.
```

Local types (`locals_imp`):

```abap
"! Common base: log prefix "Equipment X:"
CLASS lcl_root DEFINITION INHERITING FROM zcl_prc_transition_handlr_base ABSTRACT.
  PROTECTED SECTION.
    METHODS get_message_prefix_for_log REDEFINITION.
ENDCLASS.


CLASS lcl_root IMPLEMENTATION.
  METHOD get_message_prefix_for_log.
    MESSAGE i001(z{p}_xls) WITH i_processed_object_ext_id INTO DATA(dummy) ##NEEDED.
    r_message = sy_message( ).
  ENDMETHOD.
ENDCLASS.


"! START -> CREATE_EQUI: equipment ID and category are mandatory
CLASS lcl_validate DEFINITION INHERITING FROM lcl_root.
  PROTECTED SECTION.
    METHODS perform_transition  REDEFINITION.
    METHODS get_success_message REDEFINITION.
    METHODS get_failure_message REDEFINITION.
ENDCLASS.


CLASS lcl_validate IMPLEMENTATION.
  METHOD perform_transition.
    DATA(row) = zcl_{p}_xls_proc=>from_payload( c_payload_json ).
    IF row-equipment_id IS INITIAL.
      MESSAGE e014(z{p}_xls) INTO DATA(dummy) ##NEEDED.
      get_message_handler( )->add_message_from_sy( ).
    ENDIF.
    IF row-equipment_category IS INITIAL.
      MESSAGE e003(z{p}_xls) INTO dummy.
      get_message_handler( )->add_message_from_sy( ).
    ENDIF.
  ENDMETHOD.

  METHOD get_success_message.
    MESSAGE s002(z{p}_xls) WITH i_processed_object_ext_id INTO DATA(dummy) ##NEEDED.
    r_message = sy_message( ).
  ENDMETHOD.

  METHOD get_failure_message.
    get_processed_object( IMPORTING e_processed_object_ext_id = DATA(equipment) ).
    MESSAGE e004(z{p}_xls) WITH equipment INTO DATA(dummy) ##NEEDED.
    r_message = sy_message( ).
  ENDMETHOD.
ENDCLASS.


"! CREATE_EQUI -> CHECK_INSTALL: creation is simulated
CLASS lcl_create_equi DEFINITION INHERITING FROM lcl_root.
  PROTECTED SECTION.
    METHODS perform_transition  REDEFINITION.
    METHODS get_success_message REDEFINITION.
ENDCLASS.


CLASS lcl_create_equi IMPLEMENTATION.
  METHOD perform_transition.
    " Demo: the equipment is not really created - nothing to do
    RETURN.
  ENDMETHOD.

  METHOD get_success_message.
    MESSAGE s005(z{p}_xls) WITH i_processed_object_ext_id INTO DATA(dummy) ##NEEDED.
    r_message = sy_message( ).
  ENDMETHOD.
ENDCLASS.


"! CHECK_INSTALL -> INSTALL_EQUI | FINISHED: fork by the installation location of the payload
CLASS lcl_check_install DEFINITION INHERITING FROM lcl_root.
  PROTECTED SECTION.
    METHODS perform_transition  REDEFINITION.
    METHODS get_success_message REDEFINITION.
  PRIVATE SECTION.
    DATA location TYPE zcl_{p}_xls_file=>ty_row-install_location.
ENDCLASS.


CLASS lcl_check_install IMPLEMENTATION.
  METHOD perform_transition.
    location    = zcl_{p}_xls_proc=>from_payload( c_payload_json )-install_location.
    r_new_state = COND #( WHEN location IS INITIAL
                          THEN zif_prc_process=>co_finished
                          ELSE zcl_{p}_xls_proc=>co_install_equi ).
  ENDMETHOD.

  METHOD get_success_message.
    IF location IS INITIAL.
      MESSAGE s006(z{p}_xls) WITH i_processed_object_ext_id INTO DATA(dummy) ##NEEDED.
    ELSE.
      MESSAGE s007(z{p}_xls) WITH i_processed_object_ext_id location INTO dummy.
    ENDIF.
    r_message = sy_message( ).
  ENDMETHOD.
ENDCLASS.


"! INSTALL_EQUI -> FINISHED: installation is simulated
CLASS lcl_install_equi DEFINITION INHERITING FROM lcl_root.
  PROTECTED SECTION.
    METHODS perform_transition  REDEFINITION.
    METHODS get_success_message REDEFINITION.
  PRIVATE SECTION.
    DATA location TYPE zcl_{p}_xls_file=>ty_row-install_location.
ENDCLASS.


CLASS lcl_install_equi IMPLEMENTATION.
  METHOD perform_transition.
    location = zcl_{p}_xls_proc=>from_payload( c_payload_json )-install_location.
  ENDMETHOD.

  METHOD get_success_message.
    MESSAGE s008(z{p}_xls) WITH i_processed_object_ext_id location INTO DATA(dummy) ##NEEDED.
    r_message = sy_message( ).
  ENDMETHOD.
ENDCLASS.
```

Test class (`testclasses`), base `ZCL_PRC_TRANSITION_HANDLR_TEST` (checked in local repo:
`initialize( … i_payload_json … )`, `perform_transition`, `assert_header`,
`assert_message_exists`, `get_message_prefix_for_log`). 14 tests:

```abap
"! Shared arrangement: process, processed object EQ-1000 and a row as payload
CLASS ltc_transition DEFINITION INHERITING FROM zcl_prc_transition_handlr_test ABSTRACT
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PROTECTED SECTION.
    CONSTANTS co_msgid     TYPE symsgid VALUE 'Z{P}_XLS'.
    CONSTANTS co_equipment TYPE zi_prc_processedobject-ExternalProcessedObjectID VALUE 'EQ-1000'.

    METHODS arrange      IMPORTING i_row TYPE zcl_{p}_xls_file=>ty_row.
    METHODS complete_row RETURNING VALUE(r_row) TYPE zcl_{p}_xls_file=>ty_row.
ENDCLASS.


CLASS ltc_transition IMPLEMENTATION.
  METHOD arrange.
    initialize( i_process_class           = zcl_{p}_xls_proc=>co_class_name
                i_process_name            = zcl_{p}_xls_proc=>co_process_name
                i_processed_object_ext_id = co_equipment
                i_payload_json            = zcl_{p}_xls_proc=>to_payload( i_row ) ).
  ENDMETHOD.

  METHOD complete_row.
    r_row = VALUE #( line_number = 2 equipment_id = 'EQ-1000' equipment_category = 'PUMP'
                     serial_number = 'SN-0001' install_location = 'PLANT-01/HALL-A' ).
  ENDMETHOD.
ENDCLASS.


"! Payload: JSON round trip, PascalCase names
CLASS ltc_payload DEFINITION INHERITING FROM ltc_transition FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS round_trip           FOR TESTING.
    METHODS names_in_pascal_case FOR TESTING.
ENDCLASS.


CLASS ltc_payload IMPLEMENTATION.
  METHOD round_trip.
    DATA(row) = complete_row( ).
    cl_abap_unit_assert=>assert_equals(
        exp = row
        act = zcl_{p}_xls_proc=>from_payload( zcl_{p}_xls_proc=>to_payload( row ) ) ).
  ENDMETHOD.

  METHOD names_in_pascal_case.
    DATA(json) = zcl_{p}_xls_proc=>to_payload( complete_row( ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( json CS `"EquipmentId"` ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( json CS `"InstallLocation"` ) ).
  ENDMETHOD.
ENDCLASS.


"! START -> CREATE_EQUI
CLASS ltc_validate DEFINITION INHERITING FROM ltc_transition FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS complete_row_passes        FOR TESTING RAISING zcx_prc_unit_of_work_failed.
    METHODS missing_category_fails     FOR TESTING.
    METHODS missing_equipment_id_fails FOR TESTING.
ENDCLASS.


CLASS ltc_validate IMPLEMENTATION.
  METHOD complete_row_passes.
    arrange( complete_row( ) ).

    DATA(new_state) = perform_transition( zif_prc_process=>co_start ).

    cl_abap_unit_assert=>assert_equals( exp = zcl_{p}_xls_proc=>co_create_equi act = new_state ).
    assert_header( i_msgid = co_msgid i_msgty = 'S' i_msgno = '002' ).
  ENDMETHOD.

  METHOD missing_category_fails.
    DATA(row) = complete_row( ).
    CLEAR row-equipment_category.
    arrange( row ).

    TRY.
        perform_transition( zif_prc_process=>co_start ).
        cl_abap_unit_assert=>fail( `Transition should have failed` ).
      CATCH zcx_prc_unit_of_work_failed.
        assert_header( i_msgid = co_msgid i_msgty = 'E' i_msgno = '004' ).
        assert_message_exists( i_msgid = co_msgid i_msgty = 'E' i_msgno = '003' ).
    ENDTRY.
  ENDMETHOD.

  METHOD missing_equipment_id_fails.
    DATA(row) = complete_row( ).
    CLEAR row-equipment_id.
    arrange( row ).

    TRY.
        perform_transition( zif_prc_process=>co_start ).
        cl_abap_unit_assert=>fail( `Transition should have failed` ).
      CATCH zcx_prc_unit_of_work_failed.
        assert_header( i_msgid = co_msgid i_msgty = 'E' i_msgno = '004' ).
        assert_message_exists( i_msgid = co_msgid i_msgty = 'E' i_msgno = '014' ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.


"! CREATE_EQUI -> CHECK_INSTALL
CLASS ltc_create_equi DEFINITION INHERITING FROM ltc_transition FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS success_reports_creation FOR TESTING RAISING zcx_prc_unit_of_work_failed.
ENDCLASS.


CLASS ltc_create_equi IMPLEMENTATION.
  METHOD success_reports_creation.
    arrange( complete_row( ) ).

    DATA(new_state) = perform_transition( zcl_{p}_xls_proc=>co_create_equi ).

    cl_abap_unit_assert=>assert_equals( exp = zcl_{p}_xls_proc=>co_check_install act = new_state ).
    assert_header( i_msgid = co_msgid i_msgty = 'S' i_msgno = '005' ).
  ENDMETHOD.
ENDCLASS.


"! CHECK_INSTALL -> INSTALL_EQUI | FINISHED
CLASS ltc_check_install DEFINITION INHERITING FROM ltc_transition FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS location_leads_to_install FOR TESTING RAISING zcx_prc_unit_of_work_failed.
    METHODS no_location_finishes      FOR TESTING RAISING zcx_prc_unit_of_work_failed.
ENDCLASS.


CLASS ltc_check_install IMPLEMENTATION.
  METHOD location_leads_to_install.
    arrange( complete_row( ) ).

    DATA(new_state) = perform_transition( zcl_{p}_xls_proc=>co_check_install ).

    cl_abap_unit_assert=>assert_equals( exp = zcl_{p}_xls_proc=>co_install_equi act = new_state ).
    assert_header( i_msgid = co_msgid i_msgty = 'S' i_msgno = '007' ).
  ENDMETHOD.

  METHOD no_location_finishes.
    DATA(row) = complete_row( ).
    CLEAR row-install_location.
    arrange( row ).

    DATA(new_state) = perform_transition( zcl_{p}_xls_proc=>co_check_install ).

    cl_abap_unit_assert=>assert_equals( exp = zif_prc_process=>co_finished act = new_state ).
    assert_header( i_msgid = co_msgid i_msgty = 'S' i_msgno = '006' ).
  ENDMETHOD.
ENDCLASS.


"! INSTALL_EQUI -> FINISHED
CLASS ltc_install_equi DEFINITION INHERITING FROM ltc_transition FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS success_reports_install FOR TESTING RAISING zcx_prc_unit_of_work_failed.
ENDCLASS.


CLASS ltc_install_equi IMPLEMENTATION.
  METHOD success_reports_install.
    arrange( complete_row( ) ).

    DATA(new_state) = perform_transition( zcl_{p}_xls_proc=>co_install_equi ).

    cl_abap_unit_assert=>assert_equals( exp = zif_prc_process=>co_finished act = new_state ).
    assert_header( i_msgid = co_msgid i_msgty = 'S' i_msgno = '008' ).
  ENDMETHOD.
ENDCLASS.


"! Log prefix names the equipment
CLASS ltc_message_prefix DEFINITION INHERITING FROM ltc_transition FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS prefix_names_equipment FOR TESTING.
ENDCLASS.


CLASS ltc_message_prefix IMPLEMENTATION.
  METHOD prefix_names_equipment.
    arrange( complete_row( ) ).

    DATA(prefix) = get_message_prefix_for_log( zcl_{p}_xls_proc=>co_create_equi ).

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE symsg( msgty = 'I' msgid = co_msgid msgno = '001' msgv1 = co_equipment )
        act = prefix ).
  ENDMETHOD.
ENDCLASS.


"! Paths through the graph (no persistence, not an engine test)
CLASS ltc_path DEFINITION INHERITING FROM ltc_transition FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS path_with_install    FOR TESTING RAISING zcx_prc_unit_of_work_failed.
    METHODS path_without_install FOR TESTING RAISING zcx_prc_unit_of_work_failed.
    METHODS walk RETURNING VALUE(r_states) TYPE string_table
                 RAISING   zcx_prc_unit_of_work_failed.
ENDCLASS.


CLASS ltc_path IMPLEMENTATION.
  METHOD walk.
    DATA(state) = zif_prc_process=>co_start.
    WHILE state <> zif_prc_process=>co_finished AND lines( r_states ) < 10.
      APPEND CONV string( state ) TO r_states.
      state = perform_transition( state ).
    ENDWHILE.
  ENDMETHOD.

  METHOD path_with_install.
    arrange( complete_row( ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `START` ) ( `CREATE_EQUI` ) ( `CHECK_INSTALL` ) ( `INSTALL_EQUI` ) )
        act = walk( ) ).
    assert_header( i_msgid = co_msgid i_msgty = 'S' i_msgno = '008' ).
  ENDMETHOD.

  METHOD path_without_install.
    DATA(row) = complete_row( ).
    CLEAR row-install_location.
    arrange( row ).

    cl_abap_unit_assert=>assert_equals(
        exp = VALUE string_table( ( `START` ) ( `CREATE_EQUI` ) ( `CHECK_INSTALL` ) )
        act = walk( ) ).
    assert_header( i_msgid = co_msgid i_msgty = 'S' i_msgno = '006' ).
  ENDMETHOD.
ENDCLASS.
```

Test count: payload 2, validate 3, create 1, check_install 2, install 1, prefix 1,
path 2 = **12** in `ZCL_{P}_XLS_PROC` + 4 in `ZCL_{P}_XLS_FILE` = **16**.

### 7.6 `ZCL_{P}_XLS_INIT` – sample data (pattern `ZCL_PRC_DEMO_CREATE_EQUI_INIT`)

```abap
"! <p class="shorttext synchronized">Excel upload: sample data</p>
"! Creates the sample upload from ZCL_{P}_XLS_FILE=>SAMPLE and starts its processing.
CLASS zcl_{p}_xls_init DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

    CONSTANTS co_description TYPE c LENGTH 80 VALUE 'Sample upload' ##NO_TEXT.

    "! Replaces earlier sample uploads, creates a new one and starts the processing.
    "!
    "! @parameter r_upload_uuid | UUID of the new upload.
    CLASS-METHODS initialize RETURNING VALUE(r_upload_uuid) TYPE sysuuid_x16.

ENDCLASS.


CLASS zcl_{p}_xls_init IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    DATA(upload_uuid) = initialize( ).
    out->write( |Sample upload { upload_uuid } created, processing started| ).
  ENDMETHOD.


  METHOD initialize.
    " Earlier sample uploads (their lines are deleted with them; PRC objects stay)
    SELECT UploadUUID FROM zr_{p}_xlsupload
      WHERE Description = @co_description
      INTO TABLE @DATA(old_uploads).
    IF old_uploads IS NOT INITIAL.
      MODIFY ENTITIES OF zr_{p}_xlsupload
             ENTITY Upload DELETE FROM VALUE #( FOR old IN old_uploads ( UploadUUID = old-UploadUUID ) ).
      COMMIT ENTITIES.
    ENDIF.

    " Active instance directly; the determination DESERIALIZE creates the lines
    MODIFY ENTITIES OF zr_{p}_xlsupload
           ENTITY Upload
           CREATE FIELDS ( Description FileName MimeType Attachment )
           WITH VALUE #( ( %cid        = 'SAMPLE'
                           Description = co_description
                           FileName    = 'equipment-sample.xlsx'
                           MimeType    = zcl_{p}_xls_file=>co_mime_type
                           Attachment  = zcl_{p}_xls_file=>sample( ) ) )
           MAPPED DATA(mapped).
    COMMIT ENTITIES.
    r_upload_uuid = mapped-upload[ 1 ]-UploadUUID.

    MODIFY ENTITIES OF zr_{p}_xlsupload
           ENTITY Upload EXECUTE startProcessing
           FROM VALUE #( ( UploadUUID = r_upload_uuid ) ).
    COMMIT ENTITIES.
  ENDMETHOD.

ENDCLASS.
```

### 7.7 Deployment descriptor (pattern `ZCL_PRC_DEMO_DEPL_APP_EQUI`, checked in local repo)

Class `ZCL_{P}_DEPL_APP_XLS`:

```abap
"! <p class="shorttext synchronized">Deployment descriptor: Excel upload app</p>
"! BAdI ZAIK_FIORI_APP_DEPLOYMENT, filter SERVICE_BINDING = ZUI_{P}_XLSUPL_O4: launchpad app and SU24
"! values of the service group.
"! Read by installation tools, not used at runtime.
CLASS zcl_{p}_depl_app_xls DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_aik_fiori_app_deployment.

ENDCLASS.


CLASS zcl_{p}_depl_app_xls IMPLEMENTATION.

  METHOD zif_aik_fiori_app_deployment~get_descriptor.
    " launchpad texts are data per language (not translated via text elements)
    result-launchpad_app = VALUE #(
      catalog = `ZABAP_PROCESSING_CENTER` semantic_object = `{SO}` action = `manage`
      ui5_app_id = `{U}` bsp = `{B}`
      texts = VALUE #( ( langu = `E` title = `Demo: Excel Upload` subtitle = `Upload and Process` ) ##NO_TEXT
                       ( langu = `D` title = `Demo: Excel-Upload` subtitle = `Hochladen und verarbeiten` ) ) ) ##NO_TEXT.
    " SU24: start authorization (check only); the app checks no further authorization objects
    result-su24 = VALUE #(
      object = `G4BA` name = `ZUI_{P}_XLSUPL_O4`
      authorizations = VALUE #( ( object = `S_START` okflag = `X` ) ) ).
  ENDMETHOD.

ENDCLASS.
```

ENHO `Z{P}_DEPL_APP_XLS`: BAdI implementation of enhancement spot
`ZAIK_DEPLOYMENT_DESCRIPTORS`, BAdI `ZAIK_FIORI_APP_DEPLOYMENT`, implementation class
`ZCL_{P}_DEPL_APP_XLS`, active, filter `SERVICE_BINDING = ZUI_{P}_XLSUPL_O4`, short text
`Deployment descriptor: Excel upload app`. Variant B: copy
`zprc_demo_depl_app_equi.enho.xml` and replace names and filter value.

---

## 8. UI: metadata extensions, service

### 8.1 DDLX `ZC_{P}_XlsUpload`

```cds
@Metadata.layer: #PARTNER
@UI.headerInfo: {
    typeName: 'Excel Upload',
    typeNamePlural: 'Excel Uploads',
    title: { type: #STANDARD, value: 'Description' },
    description: { type: #STANDARD, value: 'FileName' }
}
@UI.presentationVariant: [ { sortOrder: [ { by: 'CreatedAt', direction: #DESC } ] } ]

annotate entity ZC_{P}_XlsUpload with
{
  @UI.facet: [ { id: 'Upload', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE,
                 label: 'Upload', position: 10 },
               { id: 'Lines',  purpose: #STANDARD, type: #LINEITEM_REFERENCE,
                 label: 'Staging Lines', position: 20, targetElement: '_Line' } ]
  @UI.hidden: true
  UploadUUID;

  @EndUserText.label: 'Description'
  @UI: { lineItem:       [ { position: 10 },
                           { type: #FOR_ACTION, dataAction: 'startProcessing', label: 'Start Processing', position: 10 } ],
         identification: [ { position: 10 },
                           { type: #FOR_ACTION, dataAction: 'startProcessing', label: 'Start Processing', position: 10 } ],
         selectionField: [ { position: 10 } ] }
  Description;

  @EndUserText.label: 'File'
  @UI: { lineItem: [ { position: 20 } ], identification: [ { position: 20 } ] }
  Attachment;

  @UI.hidden: true
  MimeType;

  @EndUserText.label: 'File Name'
  @UI: { lineItem: [ { position: 30 } ] }
  FileName;

  @EndUserText.label: 'Status'
  @UI: { lineItem:       [ { position: 40, criticality: 'StatusCriticality' } ],
         identification: [ { position: 40, criticality: 'StatusCriticality' } ],
         selectionField: [ { position: 20 } ] }
  Status;

  @UI.hidden: true
  StatusText;

  @UI.hidden: true
  StatusCriticality;

  @EndUserText.label: 'Lines'
  @UI: { lineItem: [ { position: 50 } ], identification: [ { position: 50 } ] }
  LineCount;

  @EndUserText.label: 'Created By'
  @UI: { lineItem: [ { position: 60 } ] }
  CreatedBy;

  @EndUserText.label: 'Created At'
  @UI: { lineItem: [ { position: 70 } ] }
  CreatedAt;

  @UI.hidden: true
  LocalLastChangedBy;

  @UI.hidden: true
  LocalLastChangedAt;

  @UI.hidden: true
  LastChangedAt;
}
```

### 8.2 DDLX `ZC_{P}_XlsLine`

```cds
@Metadata.layer: #PARTNER
@UI.headerInfo: {
    typeName: 'Staging Line',
    typeNamePlural: 'Staging Lines',
    title: { type: #STANDARD, value: 'EquipmentID' },
    description: { type: #STANDARD, value: 'SerialNumber' }
}
@UI.presentationVariant: [ { sortOrder: [ { by: 'LineNumber', direction: #ASC } ] } ]

annotate entity ZC_{P}_XlsLine with
{
  @UI.facet: [ { id: 'Line',       purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE,
                 label: 'Staging Line', position: 10 },
               { id: 'Processing', purpose: #STANDARD, type: #LINEITEM_REFERENCE,
                 label: 'Processing (ABAP-PRC)', position: 20, targetElement: '_ProcessedObject' } ]
  @UI.hidden: true
  LineUUID;

  @UI.hidden: true
  UploadUUID;

  @EndUserText.label: 'Row'
  @UI: { lineItem: [ { position: 10 } ], identification: [ { position: 10 } ] }
  LineNumber;

  @EndUserText.label: 'Equipment'
  @UI: { lineItem: [ { position: 20 } ], identification: [ { position: 20 } ] }
  EquipmentID;

  @EndUserText.label: 'Category'
  @UI: { lineItem: [ { position: 30 } ], identification: [ { position: 30 } ] }
  EquipmentCategory;

  @EndUserText.label: 'Serial Number'
  @UI: { lineItem: [ { position: 40 } ], identification: [ { position: 40 } ] }
  SerialNumber;

  @EndUserText.label: 'Installation Location'
  @UI: { lineItem: [ { position: 50 } ], identification: [ { position: 50 } ] }
  InstallLocation;

  @UI.hidden: true
  LocalLastChangedAt;
}
```

### 8.3 SRVD `ZUI_{P}_XLSUPL_O4`

```cds
@EndUserText.label: 'Excel upload with staging'
define service ZUI_{P}_XLSUPL_O4 {
  expose ZC_{P}_XlsUpload        as Upload;
  expose ZC_{P}_XlsLine          as Line;
  expose ZI_{P}_XlsStatusVH      as Status;
  expose ZC_PRC_ProcessedObject  as ProcessedObject;
  expose ZC_PRC_ProcessedStep    as ProcessedStep;
  expose ZC_PRC_ProcessedMessage as ProcessedMessage;
}
```

### 8.4 SRVB `ZUI_{P}_XLSUPL_O4`

Binding type **OData V4 – UI**, service definition `ZUI_{P}_XLSUPL_O4`, version 0001,
**published**. Variant B: copy `zui_prc_demo_br_ppprc_o4.srvb.xml` and replace names.
Whether abapGit / ZAIK publishes the binding on pull is **not checked** → if it is not
published after the pull, publish via ARC-1 and log it as an extra step.

---

## 9. German translations (AC7)

Object descriptions (DE): tables `Excel-Upload`, `Excel-Upload Entwurf`, `Excel-Staging-Zeile`,
`Excel-Staging-Zeile Entwurf`; domain / data element `Excel-Upload: Status`; CDS
`Excel-Upload`, `Excel-Staging-Zeile`, `Excel-Upload: Status-Wertehilfe`; classes
`Excel-Upload: Verhaltensimplementierung`, `Excel-Upload: XLSX lesen und schreiben`,
`Excel-Upload: PRC-Prozess`, `Excel-Upload: Beispieldaten`,
`Deployment-Deskriptor: App Excel-Upload`; service `Excel-Upload mit Staging`.

UI texts (DDLX `@EndUserText.label`, header info, facets, action):

| EN | DE |
|---|---|
| Excel Upload / Excel Uploads | Excel-Upload / Excel-Uploads |
| Upload | Upload |
| Staging Lines / Staging Line | Staging-Zeilen / Staging-Zeile |
| Start Processing | Verarbeitung starten |
| Description | Beschreibung |
| File / File Name | Datei / Dateiname |
| Status | Status |
| Lines | Zeilen |
| Created By / Created At | Angelegt von / Angelegt am |
| Row | Zeile |
| Equipment | Equipment |
| Category | Kategorie |
| Serial Number | Serialnummer |
| Installation Location | Einbauort |
| Processing (ABAP-PRC) | Verarbeitung (ABAP-PRC) |

Domain values and messages: sections 5.1 and 5.3.

---

## 10. Sample file

`specs/scenario-2-sample.xlsx` (sheet 1, row 1 = header) – identical content to
`ZCL_{P}_XLS_FILE=>SAMPLE`:

| A Equipment | B Category | C Serial Number | D Installation Location |
|---|---|---|---|
| EQ-1000 | PUMP | SN-0001 | PLANT-01/HALL-A |
| EQ-1001 | MOTOR | SN-0002 | |
| EQ-1002 | | SN-0003 | PLANT-01/HALL-B |

Expected PRC result (AC6): EQ-1000 → START, CREATE_EQUI, CHECK_INSTALL, INSTALL_EQUI,
FINISHED; EQ-1001 → START, CREATE_EQUI, CHECK_INSTALL, FINISHED; EQ-1002 → fails in
START (header `Z{P}_XLS/004`, detail `Z{P}_XLS/003`), retried by the PRC retry logic.

---

## 11. Variant B: repository files

### 11.1 Layout (abapGit, folder logic FULL)

```
.abapgit.xml                                  (copy of abap-prc/.abapgit.xml)
installer/installation-descriptor.json        (11.2)
src/package.devc.xml                          ZABAP_BENCH_B  "Benchmark variant B (off-stack)"
src/zabap_bench_b_xu/package.devc.xml         ZABAP_BENCH_B_XU
src/zabap_bench_b_xu/<objects>
```

Examples per object type (checked, `abap/abap-prc-demo/src/zabap_prc_demo_ac/…`):

| Type | Example |
|---|---|
| TABL (+ draft) | `zabap_prc_demo_bapi_rap_ac/zabap_prc_demo_br_pp_prc_ac/zprc_demo_brc.tabl.xml`, `zprc_demo_brc_d.tabl.xml` |
| DOMA / DTEL | `zabap_prc_demo_bapi_rap_ac/zabap_prc_demo_br_common_ac/zprc_demo_br_error_mode.doma.xml` / `.dtel.xml` |
| DDLS / BDEF / DDLX / SRVD / SRVB / CLAS (behavior pool) | `…/zabap_prc_demo_br_pp_prc_ac/` (`zr_prc_demo_br_ppprc.*`, `zc_prc_demo_br_ppprc.*`, `zui_prc_demo_br_ppprc_o4.*`, `zbp_r_prc_demo_br_ppprc.*`) |
| CLAS with local types and tests | `zabap_prc_demo_rfc_inbound/zcl_prc_demo_create_equi_proc.*` |
| MSAG | `zabap_prc_demo_bapi_job_ac/zabap_prc_demo_bj_common_ac/zprc_demo_bapi_job.msag.xml` |
| ENHO (BAdI impl.) | `zabap_prc_demo_common/zabap_prc_demo_equipment/zprc_demo_depl_app_equi.enho.xml` |
| Translation | `*.i18n.de.po` next to each example |

### 11.2 `installer/installation-descriptor.json`

Contract checked in `abap-installation-kit/installer/zaik_install_and_repair.abap`
(`lcl_descriptor`: required are `schemaVersion = 1`, `rootPackage`, `repositories`).
Installs only this repository; core and ZAIK must already be installed.

```json
{
  "schemaVersion": 1,
  "rootPackage": "ZABAP_BENCH_B",
  "packages": [
    { "name": "ZABAP_BENCH_B_XU", "parent": "ROOT", "languageVersion": "abapCloud",
      "description": "Benchmark scenario 2: Excel upload with staging (ABAP-PRC)" }
  ],
  "repositories": [
    { "name": "Benchmark B", "url": "https://github.com/marcelhermanns-create/abap-dev-benchmark",
      "package": "ZABAP_BENCH_B", "optional": false, "dependsOn": [],
      "description": "Benchmark variant B (off-stack). Requires ABAP-PRC core and demos." }
  ]
}
```

Run: `ZAIK_INSTALL_AND_REPAIR`, `P_URL = https://github.com/marcelhermanns-create/abap-dev-benchmark`,
`P_TRKORR` empty (local packages without transport layer), first with `P_TEST = X`, then real run.

---

## 12. Checked / assumed

| Item | Status |
|---|---|
| PRC API `create_and_schedule_bgpf`, `ZA_PRC_CreateProcessedObject` (incl. `payloadJson`), `ZIF_PRC_PROCESS`, `ZCL_PRC_TRANSITION_HANDLR_BASE`, `ZCL_PRC_TRANSITION_HANDLR_TEST` | checked (local repo `abap-prc`) |
| Pattern action → buffer → `save_modified` → bgPF; `with additional save and cleanup`; side effects; redirect to `ZC_PRC_ProcessedObject` | checked (demo `br_pp_prc`, installed on 2023) |
| `ZI_PRC_DomainValues`, `ZPRC_PROCESS_NAME` CHAR 30, `ZPRC_PAYLOAD_JSON` STRING | checked (local repos) |
| Deployment descriptor BAdI `ZAIK_FIORI_APP_DEPLOYMENT` | checked (local repos) |
| Installation descriptor contract | checked (installer source) |
| XCO XLSX / XCO JSON availability and method chains on 2023 (758) | assumed, not checked in 2023 system |
| `@Semantics.largeObject` with FE V4 draft on 2023 | assumed (available since 2022) |
| `draft action ( features : instance ) Edit` and `%action-Edit` in instance features | assumed |
| Readonly fields set in determination via `IN LOCAL MODE` | assumed (common RAP pattern) |
| Create of an active instance via EML in a draft BO (init class) | assumed |
| abapGit publishes SRVB on pull | not checked |
| ARC-1 can create ENHO / translations | not checked |
| Whole spec compiled | **no** – sources not compiled; deviations are logged by the agents (rule 3) |

---

## 13. Open points (for Marcel)

1. **UI5 app (BSP `{B}`):** the deployment descriptor needs a UI5 app for `Deploy one app`.
   Recommendation: not part of the benchmark (FE preview is enough); for the demo repo
   generate a FE V4 app later in `fiori/abap-prc` like `zprcdemoequi`.
2. **Process name in the demo repo:** rule gives `PRC_DEMO_XLS_EQUI`; existing demos use
   `DEMO_…` (`DEMO_EQUI_TRANSITION`). Recommendation: `DEMO_XLS_EQUI` when taken over.
3. **Repository package = root package** (`ZABAP_BENCH_B` in 11.2): whether ZAIK accepts the
   repository on the root package itself is not checked. Alternative: root
   `ZABAP_BENCH_B_ALL`, repository package `ZABAP_BENCH_B` (like `ZABAP_PROCESSING_CENTER_ALL`).
   Recommendation: try as specified; on error switch to the alternative and log it.
4. **Real equipment:** the process only simulates creation. Creating real demo equipment
   (`ZR_PRC_DEMO_Equipment`) would trigger the local RAP event demo (equi assign).
   Recommendation: keep simulated for the benchmark.
