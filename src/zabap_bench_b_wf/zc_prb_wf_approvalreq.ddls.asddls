@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Approval Request'
@Metadata.allowExtensions: true
define root view entity ZC_PRB_WF_ApprovalReq
  provider contract transactional_query
  as projection on ZR_PRB_WF_ApprovalReq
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
