@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Excel upload'
@Metadata.allowExtensions: true

define root view entity ZR_PRB_XlsUpload
  as select from zprb_xu
  composition [0..*] of ZR_PRB_XlsLine     as _Line
  association [0..1] to ZI_PRB_XlsStatusVH as _Status on $projection.Status = _Status.Status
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
