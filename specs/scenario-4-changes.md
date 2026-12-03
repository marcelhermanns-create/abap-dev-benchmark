# Scenario 4 changes: two follow-up rounds on the project BO

Builds on scenario 4 (`scenario-4-bo-4-nodes.md`). The objects of run `<R>` already exist
(on-stack: in the system, `$TMP`; off-stack: in the local repo). `<R>`/`<r>` as there.
Each round is a separate task; do only the round you are given. Everything is fixed below.

## Round 1: task priority and due date

Node Task gets two new fields, through all layers:

- Table `ZBM<R>_TSK`: `priority` abap.int1, `due_date` abap.dats (after `is_done`).
- `ZI_BM<R>_Task`: `priority as Priority`, `due_date as DueDate` (after `IsDone`).
- `ZR_BM<R>_Task` and `ZC_BM<R>_Task`: `Priority`, `DueDate` (after `IsDone`).
- BDEF `ZR_BM<R>_PROJECT`, entity Task, mapping: `Priority = priority; DueDate = due_date;`.
- DDLX `ZC_BM<R>_TASK`: `Priority` lineItem/identification position 30, `DueDate` position 40.

## Round 2: phase end date and member e-mail

- Table `ZBM<R>_PHS`: `planned_end` abap.dats (after `sequence_no`).
  `ZI_BM<R>_Phase`: `planned_end as PlannedEnd`; `ZR_`/`ZC_BM<R>_Phase`: `PlannedEnd`
  (after `SequenceNo`). BDEF mapping of Phase: `PlannedEnd = planned_end;`.
  DDLX `ZC_BM<R>_PHASE`: `PlannedEnd` lineItem/identification next free position.
- Table `ZBM<R>_MBR`: `email` abap.char(241) (after `member_role`).
  `ZI_BM<R>_Member`: `email as Email`; `ZR_`/`ZC_BM<R>_Member`: `Email` (after `MemberRole`).
  BDEF mapping of Member: `Email = email;`.
  DDLX `ZC_BM<R>_MEMBER`: `Email` lineItem/identification next free position.

## Done when

On-stack: all changed objects active, inactive list empty. Off-stack: files written, local
check clean, committed and pushed (the installer then pulls and activates).
