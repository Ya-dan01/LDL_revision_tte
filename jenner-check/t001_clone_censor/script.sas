/* Adapted from "SAS code for target trial emulation.sas" (STEP 1-2)
   Source repo: yadanXiao/LDL_revision_tte

   Original comments preserved:
   Target trial emulation.
   data d_all represents the person-year format data of LDL-C-lowering
   medications initiators. time_b indicates the follow-up block.
   A=1 represents that individual actually achieve the target LDL-C during
   the first year after the index date. A=0 represents that individual
   actually does not achieve the target LDL-C during the first year after
   the index date. C1=1 indicates individuals who discontinued follow-up
   (e.g., due to loss to follow-up or death) before the LDL-C update date.

   This bundle exercises STEP 1 (create replicates/clones for each
   individual) and STEP 2 (censor clones when they deviate from their
   assigned strategy) against a small mock person-year dataset (d_all)
   shaped like the columns the original script reads: subjid, time_b, A,
   C1, revision, index_date, revision_date, ldl_update_date. */

/* STEP 1: Create replicates (clones) for each individual */
data pooled_TTE3;
set d_all;
treat=0; output ;
treat=1; output ;
run;

/* STEP 2: Censor clones when they deviate from their assigned strategy */
proc sort data=pooled_TTE3; by subjid treat time_b; run;

data pooled_TTE3;
set pooled_TTE3;
by subjid treat time_b;
retain c_1;
if first.treat then c_1=0;
if treat=0 and A=1 then c_1=1;
if treat=1 and A=0 then c_1=1;

if c_1=0 then adhr=1;
if c_1=1 then adhr=0;
run;

data pooled_TTE3_1;
set  pooled_TTE3;
if revision=1 and index_date<=revision_date<=ldl_update_date then adhr_1=1;
else if C1=1  then adhr_1=1;
else adhr_1=adhr;
run;

data pooled_TTE3_2;
set pooled_TTE3_1;
if adhr_1=0 then c=1;
if adhr_1=1 then c=0;
run;

data nocensor censor;
set pooled_TTE3_2;
if c=0 then output nocensor;
if c=1 then output censor;
run;

proc sort data=censor; by subjid treat time_b; run;
data censor;
set censor;
by subjid treat time_b;
if first.treat;
run;

data pooled_TTE4;
set nocensor censor;
run;

proc sort data=pooled_TTE4; by subjid treat time_b; run;

proc print data=pooled_TTE4;
var subjid treat time_b A C1 revision adhr adhr_1 c;
run;

proc freq data=pooled_TTE4;
tables treat*c / nocol norow nopercent;
run;
