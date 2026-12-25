/*=============================================================================
  Program: 06_qc_adsl.sas
  Purpose: Independent QC of ADSL by re-deriving key variables with PROC SQL
           and verifying 100% match against adam.adsl using PROC COMPARE.
  Input:   sdtm.dm, adam.adsl
  Output:  output/qc_compare_adsl.rtf
=============================================================================*/

/* 1. Re-derive key ADSL variables independently using PROC SQL */
proc sql;
  create table qc_adsl as
  select usubjid,
         case when age < 40 then "<40"
              when age < 60 then "40-59"
              else ">=60" end as agegr1 length=5,
         case arm when "Drug X 10 mg" then 1
                  when "Placebo"      then 2
                  else . end as trt01pn,
         case when rfxstdtc ne " " then input(rfxstdtc, yymmdd10.)
              else . end as trtsdt format=date9.,
         case when rfxstdtc ne " " and rfxendtc ne " "
              then input(rfxendtc, yymmdd10.) - input(rfxstdtc, yymmdd10.) + 1
              else . end as trtdurd,
         case when arm ne " "      then "Y" else "N" end as ittfl length=1,
         case when rfxstdtc ne " " then "Y" else "N" end as saffl length=1
  from sdtm.dm
  order by usubjid;
quit;

/* 2. Sort production ADSL and compare against QC ADSL */
proc sort data=adam.adsl out=prod_adsl; by usubjid; run;

ods rtf file="&root/output/qc_compare_adsl.rtf" style=journal;

title "QC Verification: PROC COMPARE (Production ADSL vs. QC ADSL)";
proc compare base=prod_adsl compare=qc_adsl listall;
  id usubjid;
  var agegr1 trt01pn trtsdt trtdurd ittfl saffl;
run;

title "QC Check: ITT vs. Safety Population Flag Counts";
proc freq data=adam.adsl;
  tables ittfl*saffl / list missing;
run;

title;
ods rtf close;
/* Pass condition: "No unequal values were found" in the PROC COMPARE output. */
