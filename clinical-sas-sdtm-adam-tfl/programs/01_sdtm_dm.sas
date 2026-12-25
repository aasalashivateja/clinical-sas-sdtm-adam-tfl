/*=============================================================================
  Program: 01_sdtm_dm.sas
  Purpose: Create SDTM Demographics (DM) domain from raw demog & exposure CSVs.
  Input:   data/raw/demog.csv, data/raw/exposure.csv
  Output:  sdtm.dm
=============================================================================*/

/* 1. Read raw demographics CSV */
data raw_dm;
  infile "&root/data/raw/demog.csv" dsd firstobs=2 truncover;
  input subjid :$3. siteid :$3. brthdat :yymmdd10. sexraw :$6. raceraw :$40.
        ethnraw :$30. consdat :yymmdd10. randdat :yymmdd10. trtraw :$20.;
run;

/* 2. Read raw exposure (dosing dates) CSV */
data raw_ex;
  infile "&root/data/raw/exposure.csv" dsd firstobs=2 truncover;
  input subjid :$3. exstdat :yymmdd10. exendat :yymmdd10.;
run;

/* 3. Sort both datasets by subject ID before merging */
proc sort data=raw_dm; by subjid; run;
proc sort data=raw_ex; by subjid; run;

/* 4. Merge and map variables to CDISC SDTM DM standards */
data sdtm.dm(label="Demographics");
  length studyid $12 domain $2 usubjid $20 subjid $3 rfstdtc rfendtc rfxstdtc
         rfxendtc rficdtc $10 siteid $3 brthdtc $10 age 8 ageu $5 sex $1
         race $40 ethnic $30 armcd $8 arm actarmcd $20 actarm $20
         armnrs $30 country $3;

  merge raw_dm(in=indm) raw_ex;
  by subjid;
  if indm;

  /* Standard identifiers */
  studyid = "&studyid";
  domain  = "DM";
  usubjid = catx("-", studyid, siteid, subjid);

  /* Convert numeric dates to ISO 8601 character format (YYYY-MM-DD) */
  if not missing(exstdat) then do;
    rfstdtc  = put(exstdat, yymmdd10.);
    rfxstdtc = rfstdtc;
  end;
  if not missing(exendat) then do;
    rfendtc  = put(exendat, yymmdd10.);
    rfxendtc = rfendtc;
  end;
  rficdtc = put(consdat, yymmdd10.);
  brthdtc = put(brthdat, yymmdd10.);

  /* Calculate Age at informed consent and standardize demographics */
  age     = int(yrdif(brthdat, consdat, "AGE"));
  ageu    = "YEARS";
  sex     = substr(upcase(sexraw), 1, 1);
  race    = upcase(raceraw);
  ethnic  = upcase(ethnraw);
  country = "IND";

  /* Assign Planned Arm (ARM), Actual Arm (ACTARM), and Screen Failures */
  if missing(randdat) then armnrs = "SCREEN FAILURE";
  else do;
    arm = trtraw;
    if arm = "Placebo" then armcd = "PBO";
    else armcd = "DRUGX10";

    if missing(exstdat) then armnrs = "ASSIGNED, NOT TREATED";
    else do;
      actarm   = arm;
      actarmcd = armcd;
    end;
  end;

  keep studyid--country;
run;
