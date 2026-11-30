@AbapCatalog.viewEnhancementCategory: [ #NONE ]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Excel upload: status value help'
@ObjectModel.resultSet.sizeCategory: #XS

// Deviation (benchmark B): ZI_PRC_DomainValues is not released for use from another
// software component; same logic directly on the released SAP views.
define view entity ZI_PRB_XlsStatusVH
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE( p_domain_name: 'ZPRB_XLS_STATUS' ) as DomainValue
  association [0..*] to DDCDS_CUSTOMER_DOMAIN_VALUE_T as _DomainValueText
    on  DomainValue.domain_name    = _DomainValueText.domain_name
    and DomainValue.value_position = _DomainValueText.value_position
{
      @ObjectModel.text.element: [ 'Text' ]
  key DomainValue.value_low as Status,
      @Semantics.text: true
      coalesce(
          _DomainValueText( p_domain_name: 'ZPRB_XLS_STATUS' )[1: language = $session.system_language].text,
          _DomainValueText( p_domain_name: 'ZPRB_XLS_STATUS' )[1: language = 'E'].text
          )                 as Text
}
