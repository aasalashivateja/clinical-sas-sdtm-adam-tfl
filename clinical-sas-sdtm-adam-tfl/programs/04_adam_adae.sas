/*=============================================================================
  Program: 04_adam_adae.sas
  Purpose: Create ADaM Adverse Event Analysis Dataset (ADAE).
  Input:   sdtm.ae, adam.adsl
  Output:  adam.adae
=============================================================================*/

/* 1. Sort SDTM.AE and ADAM.ADSL by USUBJID before merging */
proc sort data=sdtm.ae out=ae_s; by usubjid aeseq; run;
proc sort data=adam.adsl out=adsl_s; by usubjid; run;

/* 2. Merge treatment variables from ADSL and derive Treatment-Emergent Flag */
data adam.adae(label="Adverse Event Analysis Dataset");
  merge ae_s(in=inae)
        adsl_s(keep=usubjid age sex trt01a trt01an trtsdt trtedt saffl);
  by usubjid;
  if inae;

  length trtemfl $1;

  /* Convert AE character dates to numeric SAS dates */
  astdt = input(aestdtc, yymmdd10.);
  aendt = input(aeendtc, yymmdd10.);

  /* Treatment-Emergent AE: started on/after first dose and within 30 days of last dose */
  if saffl = "Y" and trtsdt <= astdt <= trtedt + 30 then trtemfl = "Y";

  format astdt aendt date9.;
run;
