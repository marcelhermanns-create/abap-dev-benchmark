@AbapCatalog.viewEnhancementCategory: [ #NONE ]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Excel upload: status value help'
@ObjectModel.resultSet.sizeCategory: #XS

define view entity ZI_PRB_XlsStatusVH
  as select from ZI_PRC_DomainValues( p_domain_name: 'ZPRB_XLS_STATUS' )
{
      @ObjectModel.text.element: [ 'Text' ]
  key Value as Status,
      @Semantics.text: true
      Text
}
