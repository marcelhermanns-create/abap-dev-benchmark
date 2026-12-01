@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Excel staging line'
@Metadata.allowExtensions: true

define view entity ZC_PRB_XlsLine
  as projection on ZR_PRB_XlsLine
{
  key LineUUID,
      UploadUUID,
      LineNumber,
      EquipmentID,
      EquipmentCategory,
      SerialNumber,
      InstallLocation,
      LocalLastChangedAt,

      _Upload          : redirected to parent ZC_PRB_XlsUpload,
      // With the PRC's own UI annotations (pattern: ZC_PRC_DEMO_BR_PpPrc)
      _ProcessedObject : redirected to ZC_PRC_ProcessedObject
}
