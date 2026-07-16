/* Adapted from "SAS code for target trial emulation.sas" (STEP 6 + the
   "Calculating the five-year risk difference" block)
   Source repo: yadanXiao/LDL_revision_tte

   STEP 6: Estimate weighted hazard ratio via PROC PHREG on the
   IP-weighted pooled clone cohort, then reuse the PROC GENMOD
   parameter estimates (pulled into macro variables the same way the
   source script does, via PROC SQL ... SELECT ... INTO :) to compute a
   g-formula standardized survival curve and the 5-year risk difference
   between the "achieved target LDL-C" and "did not achieve" arms.

   The original PROC PHREG / PROC GENMOD MODEL statements condition on
   ~90 baseline covariates. This bundle keeps the technique -- COVS
   (AGGREGATE), the treat*time_b interaction terms, the WEIGHT
   statement carrying the IPCW weights, the ODS OUTPUT ParameterEstimates
   capture, the PROC SQL SELECT...INTO macro-variable trick used to turn
   the fitted coefficients into an array, and the survival/risk-
   difference recursion in the final DATA steps -- against a smaller
   representative covariate slice and a small mock weighted cohort. */

/* STEP 6: Estimate weighted hazard ratio */
proc phreg covs(aggregate) data=pooled_TTE6 nosummary;
Id subjid;
class treat (ref="0") sex(ref="2") drink_status0(ref="0") /param=ref;
MODEL follow_y*status_t(0)=treat time_b time_b*time_b
sex drink_status0 age0 dis_duration first_ldl hospitalization0
/ eventcode=1 rl;
weight unsw_t;
run;

/* Calculating the five-year risk difference */
data pooled_TTE7;
set pooled_TTE6;
time_b2=time_b*time_b;
randtime_b=treat*time_b;
randtime_b2=treat*time_b2;
run;

proc genmod data=pooled_TTE7 descending;
class treat(ref="0") /param=ref;
model Y=treat time_b time_b2 randtime_b randtime_b2/link=logit dist=bin;
weight unsw_t;
ods output ParameterEstimates  = plrFit_ix_SWT;
run;

/* Jenner's PROC GENMOD ParameterEstimates output labels the intercept
   row "(Intercept)" (R/statsmodels convention) where real SAS labels
   it "Intercept" (filed separately as a regression test); normalized
   here so the PARAMETER values that follow can be used directly as a
   SAS ARRAY variable list, exactly as the source script does. */
data plrFit_ix_SWT;
set plrFit_ix_SWT;
	if PARAMETER = "Scale" then delete;
	if PARAMETER = "(Intercept)" then PARAMETER = "Intercept";
run;

proc sql noprint;
	select ESTIMATE FORMAT =16.12 INTO: IBC_ESTIMATE separated by ' ' from plrFit_ix_SWT;
quit;

proc sql noprint;
	select PARAMETER INTO: MODEL separated by ' ' from plrFit_ix_SWT;
quit;

/* the source script derives &nvar from DF via PROC MEANS on the ODS
   ParameterEstimates table; Jenner's PROC GENMOD ParameterEstimates
   output omits the DF column real SAS always includes there (filed
   separately as a regression test), so &nvar is obtained directly as
   a row count here instead -- same purpose, same downstream use as
   the array dimension for the g-formula loop below. */
proc sql noprint;
	select count(*) into:NVAR separated by ' ' from plrFit_ix_SWT;
quit;

/* PROC GENMOD's PARAM=REF class expansion names the treat design
   variable "treat1" (CLASS var name + level), which is what &model
   carries into the ARRAY statement below; since "treat1" isn't a
   column on pooled_TTE7 itself, it's derived from treat here so the
   array picks up the dummy-coded value the fitted model expects
   instead of an unset (missing) variable of the same name. */
data untreated (keep = s ci treat time_b);
set pooled_TTE7;
where time_b = 0;
	array var{&nvar} &model;
	array coef{&nvar} (&ibc_estimate);
	intercept = 1;
	s=1;
	treat = 0;
	treat1 = treat;
	do time_b = 0 to 4;
		time_b2 = time_b*time_b;
		xbeta = 0;
		randtime_b=treat*time_b;
        randtime_b2=treat*time_b2;

		do i = 1 to dim(var);
			xbeta = xbeta + coef[i] *var[i];
		end;
    	p = 1/(1+exp(-xbeta));
		s = s*(1-p);
		ci = 1-s;
		output;
	end;
run;

data treated (keep = s ci treat time_b);
set pooled_TTE7;
where time_b = 0;
	array var{&nvar} &model;
	array coef{&nvar} (&ibc_estimate);
	intercept = 1;
	s=1;
	treat = 1 ;
	treat1 = treat;
	do time_b = 0 to 4;
		time_b2 = time_b*time_b;
		xbeta = 0;
		randtime_b=treat*time_b;
        randtime_b2=treat*time_b2;

		do i = 1 to dim(var);
			xbeta = xbeta + coef[i] *var[i];
		end;
    	p = 1/(1+exp(-xbeta));
		s = s*(1-p);
		ci = 1-s;
		output;
	end;
run;

data both;
set untreated treated;
by treat;
run;

/* Calculate the mean survival at each year within each treatment arm*/
proc means data = both mean ;
	class time_b treat;
	types treat*time_b;
    var s;
    output out = means (drop = _type_ _freq_) mean(s) = s;
run;

proc transpose data=means out = wideres prefix = Surv_;
var s;
id treat;
by time_b;
run;

data wideres;
set wideres;
	time_b = time_b+1;
	merge_id = 1;
    rd = (1-Surv_1) -(1- Surv_0);
run;

data wideres;
set wideres;
total + ratio;
drop total ratio;
run;

data zero;
	time_b = 0;
	merge_id = 1;
	surv_0 = 1;
	surv_1 = 1;
	rd = 0;
run;

data results_1;
merge wideres zero;
by time_b;
drop merge_id _NAME_;
run;

data results_1;
set results_1;
revision_1=1-surv_1;
revision_0=1-surv_0;
run;

proc print data=results_1;run;
