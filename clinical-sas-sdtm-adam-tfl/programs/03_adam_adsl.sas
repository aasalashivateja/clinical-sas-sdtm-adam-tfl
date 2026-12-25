/*=============================================================================
  Program: 03_adam_adsl.sas
  Purpose: Create ADaM Subject-Level Analysis Dataset (ADSL) from sdtm.dm.
  Input:   sdtm.dm
  Output:  adam.adsl
=============================================================================*/

data adam.adsl(label="Subject-Level Analysis Dataset");
  length studyid $12 usubjid $20 subjid $3 siteid $3 age 8 ageu $5 agegr1 $5
         agegr1n 8 sex $1 sexn 8 race $40 ethnic $30 arm $20 trt01p $20
         trt01pn 8 trt01a $20 trt01an 8 trtsdt trtedt trtdurd 8 ittfl saffl $1;
  set sdtm.dm;

  /* Derive Age Groups */
  if age < 40 then do;
    agegr1 = "<40";   agegr1n = 1;
  end;
  else if age < 60 then do;
    agegr1 = "40-59"; agegr1n = 2;
  end;
  else do;
    agegr1 = ">=60";  agegr1n = 3;
  end;

  /* Numeric Sex code */
  if sex = "F" then sexn = 1;
  else sexn = 2;

  /* Planned and Actual Treatment variables */
  trt01p = arm;
  trt01a = actarm;

  if trt01p = "Drug X 10 mg" then trt01pn = 1;
  else if trt01p = "Placebo" then trt01pn = 2;

  if trt01a = "Drug X 10 mg" then trt01an = 1;
  else if trt01a = "Placebo" then trt01an = 2;

  /* Convert character ISO dates to numeric SAS dates and derive duration */
  if not missing(rfxstdtc) then trtsdt = input(rfxstdtc, yymmdd10.);
  if not missing(rfxendtc) then trtedt = input(rfxendtc, yymmdd10.);
  if nmiss(trtsdt, trtedt) = 0 then trtdurd = trtedt - trtsdt + 1;

  /* Population Flags: ITT (Randomized) and Safety (Received >= 1 dose) */
  if not missing(arm)    then ittfl = "Y"; else ittfl = "N";
  if not missing(trtsdt) then saffl = "Y"; else saffl = "N";

  format trtsdt trtedt date9.;
  keep studyid--saffl;
run;
