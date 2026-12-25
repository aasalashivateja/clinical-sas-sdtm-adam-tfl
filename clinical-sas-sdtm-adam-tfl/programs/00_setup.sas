/*=============================================================================
  Program: 00_setup.sas
  Purpose: Define project root path, study ID, SAS options, and libraries.
           Run this file first in every SAS Studio session.
=============================================================================*/

/* STEP 1: Replace uXXXXXXXX with your SAS OnDemand username.
   Tip: Right-click your project folder > Properties > Location to copy it. */
%let root    = /home/uXXXXXXXX/clinical-sas-sdtm-adam-tfl;
%let studyid = DRUGX-001;

/* Automatically create library folders if they do not exist yet */
options dlcreatedir validvarname=upcase nodate nonumber;

/* Assign permanent SAS libraries */
libname out  "&root/output";
libname sdtm "&root/output/sdtm";
libname adam "&root/output/adam";
