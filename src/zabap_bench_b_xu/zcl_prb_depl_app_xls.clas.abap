"! <p class="shorttext synchronized">Deployment descriptor: Excel upload app</p>
"! BAdI ZAIK_FIORI_APP_DEPLOYMENT, filter SERVICE_BINDING = ZUI_PRB_XLSUPL_O4: launchpad app and SU24
"! values of the service group.
"! Read by installation tools, not used at runtime.
CLASS zcl_prb_depl_app_xls DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_aik_fiori_app_deployment.

ENDCLASS.


CLASS zcl_prb_depl_app_xls IMPLEMENTATION.

  METHOD zif_aik_fiori_app_deployment~get_descriptor.
    " launchpad texts are data per language (not translated via text elements)
    result-launchpad_app = VALUE #(
      catalog = `ZABAP_PROCESSING_CENTER` semantic_object = `ABAP_PRC_PRB_XlsUpload` action = `manage`
      ui5_app_id = `abap.bench.prbxlsupl` bsp = `ZPRBXLSUPL`
      texts = VALUE #( ( langu = `E` title = `Demo: Excel Upload` subtitle = `Upload and Process` ) ##NO_TEXT
                       ( langu = `D` title = `Demo: Excel-Upload` subtitle = `Hochladen und verarbeiten` ) ) ) ##NO_TEXT.
    " SU24: start authorization (check only); the app checks no further authorization objects
    result-su24 = VALUE #(
      object = `G4BA` name = `ZUI_PRB_XLSUPL_O4`
      authorizations = VALUE #( ( object = `S_START` okflag = `X` ) ) ).
  ENDMETHOD.

ENDCLASS.
