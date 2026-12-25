/*=============================================================================
  Program: 02_sdtm_ae.sas
  Purpose: Create SDTM Adverse Events (AE) domain from raw ae.csv and sdtm.dm.
  Input:   data/raw/ae.csv, sdtm.dm
  Output:  sdtm.ae
=============================================================================*/

/* 1. Read raw adverse events CSV */
data raw_ae;
  infile "&root/data/raw/ae.csv" dsd firstobs=2 truncover;
  input subjid :$3. aeterm :$40. aedecod :$40. aebodsys :$60.
        aestdat :yymmdd10. aeendat :yymmdd10. aesev :$8. aeser :$1. aerel :$11.;
run;

/* 2. Sort raw AE and grab reference start date (RFSTDTC) from SDTM.DM */
proc sort data=raw_ae; by subjid; run;
proc sort data=sdtm.dm(keep=subjid studyid usubjid rfstdtc) out=dmkey; by subjid; run;

/* 3. Merge and derive ISO 8601 dates and Study Days (AESTDY, AEENDY) */
data ae_pre;
  merge raw_ae(in=inae) dmkey;
  by subjid;
  if inae;

  length domain $2 aestdtc aeendtc $10;
  domain  = "AE";
  aeterm  = upcase(aeterm);
  aestdtc = put(aestdat, yymmdd10.);
  aeendtc = put(aeendat, yymmdd10.);

  /* Study Day rule: Day 1 is treatment start date (there is no Day 0) */
  rfst = input(rfstdtc, yymmdd10.);
  if not missing(rfst) then do;
    aestdy = aestdat - rfst + (aestdat >= rfst);
    aeendy = aeendat - rfst + (aeendat >= rfst);
  end;
run;

/* 4. Sort chronologically and assign unique sequence number (AESEQ) per subject */
proc sort data=ae_pre; by usubjid aestdtc aeterm; run;

data sdtm.ae(label="Adverse Events");
  retain studyid domain usubjid aeseq aeterm aedecod aebodsys aesev aeser aerel
         aestdtc aeendtc aestdy aeendy;
  set ae_pre;
  by usubjid;

  if first.usubjid then aeseq = 0;
  aeseq + 1;

  keep studyid domain usubjid aeseq aeterm aedecod aebodsys aesev aeser aerel
       aestdtc aeendtc aestdy aeendy;
run;
