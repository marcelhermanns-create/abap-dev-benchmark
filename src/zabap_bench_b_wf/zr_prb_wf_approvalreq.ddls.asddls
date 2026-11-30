@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Approval Request'
define root view entity ZR_PRB_WF_ApprovalReq
  as select from zprb_wfrq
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
