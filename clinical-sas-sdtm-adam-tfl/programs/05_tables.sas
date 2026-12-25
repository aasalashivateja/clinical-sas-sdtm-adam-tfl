/*=============================================================================
  Program: 05_tables.sas
  Purpose: Generate beginner-friendly clinical Tables, Listing, and Figure
           using core Base SAS procedures (PROC MEANS, PROC FREQ, PROC SQL,
           PROC REPORT, and PROC SGPLOT).
  Input:   adam.adsl, adam.adae
  Output:  t_14_1_demographics.rtf, t_14_3_1_teae.rtf,
           l_16_2_7_sae.rtf, f_14_3_1_teae_soc.rtf
=============================================================================*/

/*-----------------------------------------------------------------------------
  1. TABLE 14.1: Demographic Characteristics (ITT Population)
     Uses PROC MEANS for continuous Age stats and PROC FREQ for Sex & Age Group
-----------------------------------------------------------------------------*/
ods rtf file="&root/output/t_14_1_demographics.rtf" style=journal;

title1 "Table 14.1: Demographic Characteristics (ITT Population)";
title2 "Summary of Age (Years) by Planned Treatment Arm";
footnote "Synthetic data for practice. ITT Population (ITTFL = 'Y').";

proc means data=adam.adsl(where=(ittfl="Y")) n mean std median min max maxdec=1;
  class trt01p;
  var age;
run;

title2 "Summary of Sex and Age Group by Planned Treatment Arm";
proc freq data=adam.adsl(where=(ittfl="Y"));
  tables (sex agegr1)*trt01p / norow nopercent;
run;

ods rtf close;


/*-----------------------------------------------------------------------------
  2. TABLE 14.3.1: Treatment-Emergent Adverse Events (Safety Population)
     Uses PROC SQL to count unique subjects (COUNT(DISTINCT USUBJID))
     and PROC REPORT to display a clean summary table.
-----------------------------------------------------------------------------*/
proc sql;
  /* Count subjects with at least one TEAE per treatment arm */
  create table work.any_teae as
  select trt01a label="Actual Treatment",
         count(distinct usubjid) as n_any_teae label="Subjects with >= 1 TEAE (n)"
  from adam.adae
  where trtemfl = "Y"
  group by trt01a;

  /* Count unique subjects by Treatment, System Organ Class, and Preferred Term */
  create table work.teae_summary as
  select trt01a,
         aebodsys,
         aedecod,
         count(distinct usubjid) as n_subj
  from adam.adae
  where trtemfl = "Y"
  group by trt01a, aebodsys, aedecod
  order by trt01a, aebodsys, aedecod;
quit;

ods rtf file="&root/output/t_14_3_1_teae.rtf" style=journal;

title1 "Table 14.3.1: Treatment-Emergent Adverse Events (Safety Population)";
title2 "Part A: Subjects with Any TEAE";
footnote "Subjects are counted once per term. Synthetic data (not MedDRA coded).";

proc report data=work.any_teae nowd;
  column trt01a n_any_teae;
  define trt01a     / display "Actual Treatment";
  define n_any_teae / display "Subjects with >= 1 TEAE (n)";
run;

title2 "Part B: TEAEs by System Organ Class and Preferred Term";
proc report data=work.teae_summary nowd;
  column trt01a aebodsys aedecod n_subj;
  define trt01a   / order "Actual Treatment";
  define aebodsys / order "System Organ Class";
  define aedecod  / display "Preferred Term";
  define n_subj   / display "Subjects (n)";
run;

ods rtf close;


/*-----------------------------------------------------------------------------
  3. LISTING 16.2.7: Serious Adverse Events (SAEs)
     Uses PROC SORT and PROC REPORT filtered on AESER = 'Y'.
-----------------------------------------------------------------------------*/
proc sort data=adam.adae(where=(aeser="Y")) out=work.sae_list;
  by usubjid astdt;
run;

ods rtf file="&root/output/l_16_2_7_sae.rtf" style=journal;

title1 "Listing 16.2.7: Serious Adverse Events";
title2;
footnote "Synthetic data for practice.";

proc report data=work.sae_list nowd;
  column usubjid trt01a aedecod aesev aerel astdt aendt;
  define usubjid / display "Subject ID";
  define trt01a  / display "Actual Treatment";
  define aedecod / display "Preferred Term";
  define aesev   / display "Severity";
  define aerel   / display "Relationship";
  define astdt   / display "Start Date";
  define aendt   / display "End Date";
run;

ods rtf close;


/*-----------------------------------------------------------------------------
  4. FIGURE 14.3.1: Subjects with a TEAE by System Organ Class
     Deduplicates by subject + SOC first, then plots a horizontal bar chart.
-----------------------------------------------------------------------------*/
proc sort data=adam.adae(where=(trtemfl="Y")) out=work.fig_teae nodupkey;
  by usubjid aebodsys;
run;

ods rtf file="&root/output/f_14_3_1_teae_soc.rtf" style=journal;

title1 "Figure 14.3.1: Subjects with a TEAE by System Organ Class";
footnote "Synthetic data for practice.";

proc sgplot data=work.fig_teae;
  hbar aebodsys / group=trt01a groupdisplay=cluster;
  xaxis label="Number of Subjects" integer;
  yaxis label="System Organ Class";
run;

ods rtf close;
title;
footnote;
