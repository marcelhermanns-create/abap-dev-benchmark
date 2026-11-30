# Scenario 3 - Variant B - Log

- Start: 1796081926 (2026-12-01 00:38:46)
- Alle Dateien geschrieben: 1796081973 (00:39:33)
- abaplint (SAPLint, 4 Hauptquellen): nur Stilregeln und lokal unbekannte Abhaengigkeiten, keine Parserfehler; Spec-Quellen unveraendert
- Push 1: 1796082000 (00:40:00) b6e5b77
- Installer 1: Start 1796082006, Ende 1796082045, Dauer 39 s
- Befund Installer 1: alle 5 Objekte gezogen, 0 inaktiv; ZCL_PRB_EE_INBOUND Syntaxfehler (convert_uuid_c36_static ohne RETURNING) -> Datei korrigiert (Abweichung 1); Unit: 2/2 gruen in ZCL_PRB_EE_ASSIGN_PROC, LTC_INBOUND nicht ausfuehrbar
- Push 2: 1796082073 (00:41:13) 508ab02
- Installer 2: Start 1796082073, Ende 1796082111, Dauer 38 s
- Befund Installer 2: 1 Objekt gezogen (ZCL_PRB_EE_INBOUND), ATC 0 Prio 1, Installer-VERIFY_UNIT 30 Tests gruen
- Alles aktiv: 1796082120 (INACTIVE_OBJECTS = 0; Syntax ZCL_PRB_EE_ASSIGN_PROC / _INBOUND / _SIMULATE ohne Fehler)
- Unit gruen: 1796082120 (ABAP Unit DEVC ZABAP_BENCH_B_EE: 8/8 passed - 6 LTC_INBOUND, 2 LTC_ASSIGN)
- Installer 3 (Kontrolle Kriterium 4): Start 1796082120, Ende 1796082134, Dauer 14 s - kein REPO_PULL, 0 Objekte abweichend (nur 5 i18n-Dateien anderer Szenarien, harmlos)
- Ende Messung (Kriterien 1-4 erfuellt): 1796082134 -> Gesamtdauer 208 s

## Zusammenfassung

- Push/Installer-Zyklen bis aktiv + gruen: 2 (plus 1 Kontrolllauf ohne Push)
- Abweichungen: 1 (siehe scenario-3-deviations-B.md)

| Objekt | Typ | Status |
|---|---|---|
| ZPRB_EE | MSAG | aktiv |
| ZIF_PRB_EE_EVENT | INTF | aktiv |
| ZCL_PRB_EE_ASSIGN_PROC | CLAS | aktiv, Syntax ok, 2/2 Tests gruen |
| ZCL_PRB_EE_INBOUND | CLAS | aktiv, Syntax ok, 6/6 Tests gruen |
| ZCL_PRB_EE_SIMULATE | CLAS | aktiv, Syntax ok |
