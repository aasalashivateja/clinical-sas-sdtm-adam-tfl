/*=============================================================================
  Program: run_all.sas
  Purpose: Master driver script to run the entire clinical SAS pipeline in order.
  Note:    Update uXXXXXXXX below AND in 00_setup.sas before running.
=============================================================================*/

%let path = /home/uXXXXXXXX/clinical-sas-sdtm-adam-tfl;

%include "&path/programs/00_setup.sas";
%include "&root/programs/01_sdtm_dm.sas";
%include "&root/programs/02_sdtm_ae.sas";
%include "&root/programs/03_adam_adsl.sas";
%include "&root/programs/04_adam_adae.sas";
%include "&root/programs/05_tables.sas";
%include "&root/programs/06_qc_adsl.sas";
