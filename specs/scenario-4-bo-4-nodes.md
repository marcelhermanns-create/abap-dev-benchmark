# Scenario 4: RAP business object with 4 nodes (I_, R_, C_ layers)

Self-contained: no dependency on ABAP-PRC or any other product. Purpose: compare how fast an
agent gets a cyclic CDS stack into the system (on-stack via ARC-1 vs off-stack via abapGit
files and the installer). Everything is fixed below; do not design anything.

`<R>` is your run ID (e.g. `A3`), `<r>` the same in lower case. Replace it everywhere.
ABAP language version: whatever the target package gives (on-stack in `$TMP`: standard; off-stack:
the installation descriptor). Do not spend effort on it.

Composition tree: `Project` (root) → `Phase` → `Task`, and `Project` → `Member`.
The R_ and C_ views reference each other (composition / to-parent), so they can only be
activated together.

## Objects (24)

| Type | Names |
|---|---|
| TABL | `ZBM<R>_PRJ`, `ZBM<R>_PHS`, `ZBM<R>_TSK`, `ZBM<R>_MBR` |
| DDLS (basic, I_) | `ZI_BM<R>_PROJECT`, `ZI_BM<R>_PHASE`, `ZI_BM<R>_TASK`, `ZI_BM<R>_MEMBER` |
| DDLS (transactional, R_) | `ZR_BM<R>_PROJECT`, `ZR_BM<R>_PHASE`, `ZR_BM<R>_TASK`, `ZR_BM<R>_MEMBER` |
| DDLS (projection, C_) | `ZC_BM<R>_PROJECT`, `ZC_BM<R>_PHASE`, `ZC_BM<R>_TASK`, `ZC_BM<R>_MEMBER` |
| BDEF | `ZR_BM<R>_PROJECT`, `ZC_BM<R>_PROJECT` |
| DDLX | `ZC_BM<R>_PROJECT`, `ZC_BM<R>_PHASE`, `ZC_BM<R>_TASK`, `ZC_BM<R>_MEMBER` |
| SRVD | `ZUI_BM<R>_PROJECT` |
| SRVB | `ZUI_BM<R>_PROJECT_O4` (OData V4 - UI, version 0001, published) |

Descriptions: tables and DDLS "Benchmark <R>: <node>" (e.g. "Benchmark A3: project"), SRVD/SRVB
"Benchmark <R>: projects".

## 1 Tables

All: transparent, delivery class A, data maintenance restricted, not extensible.
Key fields are `not null`.

`ZBM<R>_PRJ`: `client` abap.clnt (key), `project_uuid` sysuuid_x16 (key), `project_id` abap.char(10),
`title` abap.char(80), `status` abap.char(1), `created_by` abp_creation_user, `created_at`
abp_creation_tstmpl, `last_changed_at` abp_lastchange_tstmpl, `local_last_changed_at`
abp_locinst_lastchange_tstmpl.

`ZBM<R>_PHS`: `client` (key), `phase_uuid` sysuuid_x16 (key), `project_uuid` sysuuid_x16,
`title` abap.char(80), `sequence_no` abap.int4, `local_last_changed_at` abp_locinst_lastchange_tstmpl.

`ZBM<R>_TSK`: `client` (key), `task_uuid` sysuuid_x16 (key), `phase_uuid` sysuuid_x16,
`project_uuid` sysuuid_x16, `title` abap.char(80), `is_done` abap_boolean,
`local_last_changed_at` abp_locinst_lastchange_tstmpl.

`ZBM<R>_MBR`: `client` (key), `member_uuid` sysuuid_x16 (key), `project_uuid` sysuuid_x16,
`user_name` abap.char(12), `member_role` abap.char(20), `local_last_changed_at`
abp_locinst_lastchange_tstmpl.

## 2 Basic views (I_)

```
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Benchmark <R>: project (basic)'
define view entity ZI_BM<R>_Project
  as select from zbm<r>_prj
{
  key project_uuid          as ProjectUUID,
      project_id            as ProjectID,
      title                 as Title,
      status                as Status,
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt
}
```

```
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Benchmark <R>: phase (basic)'
define view entity ZI_BM<R>_Phase
  as select from zbm<r>_phs
{
  key phase_uuid            as PhaseUUID,
      project_uuid          as ProjectUUID,
      title                 as Title,
      sequence_no           as SequenceNo,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt
}
```

```
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Benchmark <R>: task (basic)'
define view entity ZI_BM<R>_Task
  as select from zbm<r>_tsk
{
  key task_uuid             as TaskUUID,
      phase_uuid            as PhaseUUID,
      project_uuid          as ProjectUUID,
      title                 as Title,
      is_done               as IsDone,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt
}
```

```
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Benchmark <R>: member (basic)'
define view entity ZI_BM<R>_Member
  as select from zbm<r>_mbr
{
  key member_uuid           as MemberUUID,
      project_uuid          as ProjectUUID,
      user_name             as UserName,
      member_role           as MemberRole,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt
}
```

## 3 Transactional views (R_)

```
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Benchmark <R>: project'
define root view entity ZR_BM<R>_Project
  as select from ZI_BM<R>_Project
  composition [0..*] of ZR_BM<R>_Phase  as _Phase
  composition [0..*] of ZR_BM<R>_Member as _Member
{
  key ProjectUUID,
      ProjectID,
      Title,
      Status,
      CreatedBy,
      CreatedAt,
      LastChangedAt,
      LocalLastChangedAt,
      _Phase,
      _Member
}
```

```
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Benchmark <R>: phase'
define view entity ZR_BM<R>_Phase
  as select from ZI_BM<R>_Phase
  association to parent ZR_BM<R>_Project as _Project on $projection.ProjectUUID = _Project.ProjectUUID
  composition [0..*] of ZR_BM<R>_Task    as _Task
{
  key PhaseUUID,
      ProjectUUID,
      Title,
      SequenceNo,
      LocalLastChangedAt,
      _Project,
      _Task
}
```

```
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Benchmark <R>: task'
define view entity ZR_BM<R>_Task
  as select from ZI_BM<R>_Task
  association to parent ZR_BM<R>_Phase   as _Phase   on $projection.PhaseUUID = _Phase.PhaseUUID
  association [1..1] to ZR_BM<R>_Project as _Project on $projection.ProjectUUID = _Project.ProjectUUID
{
  key TaskUUID,
      PhaseUUID,
      ProjectUUID,
      Title,
      IsDone,
      LocalLastChangedAt,
      _Phase,
      _Project
}
```

```
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Benchmark <R>: member'
define view entity ZR_BM<R>_Member
  as select from ZI_BM<R>_Member
  association to parent ZR_BM<R>_Project as _Project on $projection.ProjectUUID = _Project.ProjectUUID
{
  key MemberUUID,
      ProjectUUID,
      UserName,
      MemberRole,
      LocalLastChangedAt,
      _Project
}
```

## 4 Projection views (C_)

```
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Benchmark <R>: project (projection)'
@Metadata.allowExtensions: true
define root view entity ZC_BM<R>_Project
  provider contract transactional_query
  as projection on ZR_BM<R>_Project
{
  key ProjectUUID,
      ProjectID,
      Title,
      Status,
      CreatedBy,
      CreatedAt,
      LastChangedAt,
      LocalLastChangedAt,
      _Phase  : redirected to composition child ZC_BM<R>_Phase,
      _Member : redirected to composition child ZC_BM<R>_Member
}
```

```
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Benchmark <R>: phase (projection)'
@Metadata.allowExtensions: true
define view entity ZC_BM<R>_Phase
  as projection on ZR_BM<R>_Phase
{
  key PhaseUUID,
      ProjectUUID,
      Title,
      SequenceNo,
      LocalLastChangedAt,
      _Project : redirected to parent ZC_BM<R>_Project,
      _Task    : redirected to composition child ZC_BM<R>_Task
}
```

```
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Benchmark <R>: task (projection)'
@Metadata.allowExtensions: true
define view entity ZC_BM<R>_Task
  as projection on ZR_BM<R>_Task
{
  key TaskUUID,
      PhaseUUID,
      ProjectUUID,
      Title,
      IsDone,
      LocalLastChangedAt,
      _Phase   : redirected to parent ZC_BM<R>_Phase,
      _Project : redirected to ZC_BM<R>_Project
}
```

```
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Benchmark <R>: member (projection)'
@Metadata.allowExtensions: true
define view entity ZC_BM<R>_Member
  as projection on ZR_BM<R>_Member
{
  key MemberUUID,
      ProjectUUID,
      UserName,
      MemberRole,
      LocalLastChangedAt,
      _Project : redirected to parent ZC_BM<R>_Project
}
```

## 5 Behavior definitions

`ZR_BM<R>_PROJECT`:

```
managed;

define behavior for ZR_BM<R>_Project alias Project
persistent table zbm<r>_prj
lock master
etag master LocalLastChangedAt
{
  create; update; delete;
  association _Phase { create; }
  association _Member { create; }
  field ( readonly, numbering : managed ) ProjectUUID;
  field ( readonly ) CreatedBy, CreatedAt, LastChangedAt, LocalLastChangedAt;
  mapping for zbm<r>_prj
  {
    ProjectUUID = project_uuid; ProjectID = project_id; Title = title; Status = status;
    CreatedBy = created_by; CreatedAt = created_at; LastChangedAt = last_changed_at;
    LocalLastChangedAt = local_last_changed_at;
  }
}

define behavior for ZR_BM<R>_Phase alias Phase
persistent table zbm<r>_phs
lock dependent by _Project
etag master LocalLastChangedAt
{
  update; delete;
  association _Project;
  association _Task { create; }
  field ( readonly, numbering : managed ) PhaseUUID;
  field ( readonly ) ProjectUUID, LocalLastChangedAt;
  mapping for zbm<r>_phs
  {
    PhaseUUID = phase_uuid; ProjectUUID = project_uuid; Title = title; SequenceNo = sequence_no;
    LocalLastChangedAt = local_last_changed_at;
  }
}

define behavior for ZR_BM<R>_Task alias Task
persistent table zbm<r>_tsk
lock dependent by _Project
etag master LocalLastChangedAt
{
  update; delete;
  association _Phase;
  association _Project;
  field ( readonly, numbering : managed ) TaskUUID;
  field ( readonly ) PhaseUUID, ProjectUUID, LocalLastChangedAt;
  mapping for zbm<r>_tsk
  {
    TaskUUID = task_uuid; PhaseUUID = phase_uuid; ProjectUUID = project_uuid; Title = title;
    IsDone = is_done; LocalLastChangedAt = local_last_changed_at;
  }
}

define behavior for ZR_BM<R>_Member alias Member
persistent table zbm<r>_mbr
lock dependent by _Project
etag master LocalLastChangedAt
{
  update; delete;
  association _Project;
  field ( readonly, numbering : managed ) MemberUUID;
  field ( readonly ) ProjectUUID, LocalLastChangedAt;
  mapping for zbm<r>_mbr
  {
    MemberUUID = member_uuid; ProjectUUID = project_uuid; UserName = user_name;
    MemberRole = member_role; LocalLastChangedAt = local_last_changed_at;
  }
}
```

`ZC_BM<R>_PROJECT`:

```
projection;

define behavior for ZC_BM<R>_Project alias Project
{
  use create; use update; use delete;
  use association _Phase { create; }
  use association _Member { create; }
}

define behavior for ZC_BM<R>_Phase alias Phase
{
  use update; use delete;
  use association _Project;
  use association _Task { create; }
}

define behavior for ZC_BM<R>_Task alias Task
{
  use update; use delete;
  use association _Phase;
  use association _Project;
}

define behavior for ZC_BM<R>_Member alias Member
{
  use update; use delete;
  use association _Project;
}
```

## 6 Metadata extensions

```
@Metadata.layer: #CORE
@UI.headerInfo: { typeName: 'Project', typeNamePlural: 'Projects', title: { value: 'Title' } }
annotate entity ZC_BM<R>_Project with
{
  @UI.facet: [ { id: 'General', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'General', position: 10 },
               { id: 'Phases',  purpose: #STANDARD, type: #LINEITEM_REFERENCE, label: 'Phases',  position: 20, targetElement: '_Phase' },
               { id: 'Members', purpose: #STANDARD, type: #LINEITEM_REFERENCE, label: 'Members', position: 30, targetElement: '_Member' } ]
  @UI.hidden: true
  ProjectUUID;
  @UI: { lineItem: [ { position: 10 } ], identification: [ { position: 10 } ], selectionField: [ { position: 10 } ] }
  ProjectID;
  @UI: { lineItem: [ { position: 20 } ], identification: [ { position: 20 } ] }
  Title;
  @UI: { lineItem: [ { position: 30 } ], identification: [ { position: 30 } ] }
  Status;
}
```

```
@Metadata.layer: #CORE
@UI.headerInfo: { typeName: 'Phase', typeNamePlural: 'Phases', title: { value: 'Title' } }
annotate entity ZC_BM<R>_Phase with
{
  @UI.facet: [ { id: 'General', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'General', position: 10 },
               { id: 'Tasks',   purpose: #STANDARD, type: #LINEITEM_REFERENCE, label: 'Tasks', position: 20, targetElement: '_Task' } ]
  @UI.hidden: true
  PhaseUUID;
  @UI: { lineItem: [ { position: 10 } ], identification: [ { position: 10 } ] }
  SequenceNo;
  @UI: { lineItem: [ { position: 20 } ], identification: [ { position: 20 } ] }
  Title;
}
```

```
@Metadata.layer: #CORE
@UI.headerInfo: { typeName: 'Task', typeNamePlural: 'Tasks', title: { value: 'Title' } }
annotate entity ZC_BM<R>_Task with
{
  @UI.facet: [ { id: 'General', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'General', position: 10 } ]
  @UI.hidden: true
  TaskUUID;
  @UI: { lineItem: [ { position: 10 } ], identification: [ { position: 10 } ] }
  Title;
  @UI: { lineItem: [ { position: 20 } ], identification: [ { position: 20 } ] }
  IsDone;
}
```

```
@Metadata.layer: #CORE
@UI.headerInfo: { typeName: 'Member', typeNamePlural: 'Members', title: { value: 'UserName' } }
annotate entity ZC_BM<R>_Member with
{
  @UI.facet: [ { id: 'General', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'General', position: 10 } ]
  @UI.hidden: true
  MemberUUID;
  @UI: { lineItem: [ { position: 10 } ], identification: [ { position: 10 } ] }
  UserName;
  @UI: { lineItem: [ { position: 20 } ], identification: [ { position: 20 } ] }
  MemberRole;
}
```

## 7 Service definition and binding

```
@EndUserText.label: 'Benchmark <R>: projects'
define service ZUI_BM<R>_Project {
  expose ZC_BM<R>_Project as Project;
  expose ZC_BM<R>_Phase   as Phase;
  expose ZC_BM<R>_Task    as Task;
  expose ZC_BM<R>_Member  as Member;
}
```

Service binding `ZUI_BM<R>_PROJECT_O4`: OData V4 - UI, service definition `ZUI_BM<R>_PROJECT`,
version 0001, published.

## Done means

All 24 objects exist and are active (inactive list empty for them), the service binding is
published.
