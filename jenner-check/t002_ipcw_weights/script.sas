/* Adapted from "SAS code for target trial emulation.sas" (STEP 3-4)
   Source repo: yadanXiao/LDL_revision_tte

   STEP 3: Estimate probabilities for denominator of the IP weights
   STEP 4: Build the unstabilized IP weights

   The original PROC LOGISTIC MODEL statements list ~90 baseline
   covariates (sex sdin_cat bmi0_cat cholesterol0_cat drink_status0
   smoking_status_ordinal0 age0 age0*age0 dis_duration first_ldl
   first_ldl*first_ldl diabetes hypertension ... asp bisphosphonates
   dmards thiazide ... hospitalization0 visit_n0 refer0). This bundle
   keeps the technique -- the same class/ref parameterization, the same
   two-model-by-treat-arm structure, and the same PROC SQL left join +
   1/p unstabilized-weight formula -- against a smaller representative
   slice of that covariate list (sized so the mock cohort's logistic
   model actually converges) and a small mock cohort, so the modeling
   logic runs unmodified end to end. */

/* STEP 3: Estimate probabilities for denominator of the IP weights */

/* pre-filter to the same subset the original script's inline WHERE
   targets (time_b=0 and treat=0/1); the WHERE clause is kept below,
   matching the source, and is a no-op once the input is already
   restricted. */
data pooled_TTE4_t0; set pooled_TTE4; where time_b = 0 and treat = 0; run;

proc logistic data = pooled_TTE4_t0 descending;
class adhr_1(ref="0") sex(ref="2") drink_status0(ref="0") / param=ref;
MODEL adhr_1 = sex drink_status0 age0 dis_duration first_ldl hospitalization0;
output out = _modelAd_0 (keep = subjid pdenom_0 time_b) p = pdenom_0;
where time_b = 0 and treat = 0;
run;

data pooled_TTE4_t1; set pooled_TTE4; where time_b = 0 and treat = 1; run;

proc logistic data = pooled_TTE4_t1 descending;
class adhr_1(ref="0") sex(ref="2") drink_status0(ref="0") / param=ref;
MODEL adhr_1 = sex drink_status0 age0 dis_duration first_ldl hospitalization0;
output out = _modelAd_1 (keep = subjid pdenom_1 time_b) p = pdenom_1;
where time_b = 0 and treat = 1;
run;

/* STEP 4: Build the unstabilized IP weights */
data pooled_TTE4_1 pooled_TTE4_0;
set pooled_TTE4;
if treat = 1 then output pooled_TTE4_1;
if treat = 0 then output pooled_TTE4_0;
run;

proc sql;
create table pooled_TTE4_11 as
select a.*, b.pdenom_1 from pooled_TTE4_1 a left join _modelAd_1 b
on a.subjid = b.subjid;
quit;

data pooled_TTE4_11;
set pooled_TTE4_11;
unsw = 1.0 / pdenom_1;
run;

data pooled_TTE4_11;
set pooled_TTE4_11;
if time_b=0 then unsw=1;
else if c=1 then unsw=0;
run;

proc sql;
create table pooled_TTE4_00 as
select a.*, b.pdenom_0 from pooled_TTE4_0 a left join _modelAd_0 b
on a.subjid = b.subjid;
quit;

data pooled_TTE4_00;
set pooled_TTE4_00;
unsw = 1.0 / pdenom_0;
run;

data pooled_TTE4_00;
set pooled_TTE4_00;
if c=1 then unsw=0;
run;

data pooled_TTE5;
set pooled_TTE4_11 pooled_TTE4_00;
run;

data pooled_TTE5;
set pooled_TTE5;
if unsw=0 then delete;
run;

proc means data=pooled_TTE5 n mean std min max;
var unsw;
run;

proc print data=pooled_TTE5;
var subjid treat time_b unsw;
run;
