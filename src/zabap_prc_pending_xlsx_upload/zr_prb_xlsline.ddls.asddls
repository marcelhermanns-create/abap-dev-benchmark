@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Excel staging line'
@Metadata.allowExtensions: true

define view entity ZR_PRB_XlsLine
  as select from zprb_xl
  association to parent ZR_PRB_XlsUpload as _Upload on $projection.UploadUUID = _Upload.UploadUUID
  // The PRC processes of this line: processed object UUID = line UUID
  association [0..*] to ZR_PRC_ProcessedObjectTP as _ProcessedObject
    on  $projection.LineUUID         = _ProcessedObject.ExternalProcessedObjectUUID
    and _ProcessedObject.ProcessName = 'PRB_XLS_EQUI'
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
