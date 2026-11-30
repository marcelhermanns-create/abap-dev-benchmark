@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Excel upload'
@Metadata.allowExtensions: true

define root view entity ZC_PRB_XlsUpload
  provider contract transactional_query
  as projection on ZR_PRB_XlsUpload
{
  key UploadUUID,
      Description,
      Attachment,
      MimeType,
      FileName,
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZI_PRB_XlsStatusVH', element: 'Status' } } ]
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

      _Line : redirected to composition child ZC_PRB_XlsLine,
      _Status
}
