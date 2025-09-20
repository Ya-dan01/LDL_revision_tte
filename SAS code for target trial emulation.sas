/*Target trial emulation */
/*data d_all represents the person-year format data of LDL-C-lowering medications initiators*/
/*time_b indicates the follow-up block*/
/*A=1 represents that individual actually achieve the target LDL-C during the first year after the index date*/
/*A=0 represents that individual actually does not achieve the target LDL-C during the first year after the index date*/
/*index_date refers to the initiation date of LDL-C¨Clowering medications*/
/*ldl_update_date refers to the date when LDL-C was updated during the 1-year grace period*/
/*revision_date refers to the date of knee or hip replacement revision surgery*/
/* C1=1 indicates individuals who discontinued follow-up (e.g., due to loss to follow-up or death) before the LDL-C update date */
/*tkhr_date refers to the date of knee or hip replacement surgery*/
/*Y refers to revision*/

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

data pooled_TTE4;
set pooled_TTE4;
dis_duration=yrdif(tkhr_date, index_date, 'act/act');
run;

*****************************************
***********MULTIPLE IMPUTATION***********
*****************************************;

/* STEP 3: Estimate probabilities for denominator of the IP weights */
proc logistic data = pooled_TTE4 descending;
class adhr_1(ref="0") sex(ref="2") sdin_cat(ref="1") bmi0_cat(ref="1") cholesterol0_cat(ref="1")
drink_status0(ref="0") smoking_status_ordinal0(ref="0") / param=ref;
MODEL adhr_1 = sex sdin_cat bmi0_cat cholesterol0_cat drink_status0 smoking_status_ordinal0 
age0 age0*age0 dis_duration first_ldl first_ldl*first_ldl 
diabetes hypertension liver_dis pneu_infl dementia depression COPD mi ihd pvd heartf angina
tia af stroke vte oa ckd Anxiety osteoporosis fracture fall varicose gi_bleed ra trauma gout
nsaids_total ACE beta antico opio_total CCBs ppi ARB Glucocorticoids nitrate estrogen asp bisphosphonates 
dmards thiazide corticosteroid antidiab ssri snri loop potsparing insulin colchicine thiazidelike
diabetes0 hypertension0 liver_dis0 pneu_infl0 dementia0 depression0 COPD0 mi0 ihd0 pvd0 heartf0 angina0 
tia0 af0 stroke0 vte0 oa0 ckd0 Anxiety0 osteoporosis0 fracture0 fall0 varicose0 gi_bleed0 ra0 trauma0 gout0
nsaids_total0 ACE0 beta0 antico0 opio_total0 CCBs0 ppi0 ARB0 Glucocorticoids0 nitrate0 estrogen0 asp0 bisphosphonates0 
dmards0 thiazide0 corticosteroid0 antidiab0 ssri0 snri0 loop0 potsparing0 insulin0 colchicine0 thiazidelike0
hospitalization0 visit_n0 refer0;
output out = _modelAd_0 (keep = subjid pdenom_0 time_b) p = pdenom_0;
where time_b = 0 and treat = 0;
run;

proc logistic data = pooled_TTE4 descending;
class adhr_1(ref="0") sex(ref="2") sdin_cat(ref="1") bmi0_cat(ref="1") cholesterol0_cat(ref="1")
drink_status0(ref="0") smoking_status_ordinal0(ref="0") / param=ref;
MODEL adhr_1 = sex sdin_cat bmi0_cat cholesterol0_cat drink_status0 smoking_status_ordinal0
age0 age0*age0 dis_duration first_ldl first_ldl*first_ldl 
diabetes hypertension liver_dis pneu_infl dementia depression COPD mi ihd pvd heartf angina
tia af stroke vte oa ckd Anxiety osteoporosis fracture fall varicose gi_bleed ra trauma gout
nsaids_total ACE beta antico opio_total CCBs ppi ARB Glucocorticoids nitrate estrogen asp bisphosphonates 
dmards thiazide corticosteroid antidiab ssri snri loop potsparing insulin colchicine thiazidelike
diabetes0 hypertension0 liver_dis0 pneu_infl0 dementia0 depression0 COPD0 mi0 ihd0 pvd0 heartf0 angina0 
tia0 af0 stroke0 vte0 oa0 ckd0 Anxiety0 osteoporosis0 fracture0 fall0 varicose0 gi_bleed0 ra0 trauma0 gout0
nsaids_total0 ACE0 beta0 antico0 opio_total0 CCBs0 ppi0 ARB0 Glucocorticoids0 nitrate0 estrogen0 asp0 bisphosphonates0 
dmards0 thiazide0 corticosteroid0 antidiab0 ssri0 snri0 loop0 potsparing0 insulin0 colchicine0 thiazidelike0
hospitalization0 visit_n0 refer0;
output out = _modelAd_1 (keep = subjid pdenom_1 time_b) p = pdenom_1;
where time_b = 0 and treat = 1;
run;

/*  STEP 4: Build the unstabilized IP weights */
data pooled_TTE4_1 pooled_TTE4_0;
set pooled_TTE4;
if treat = 1 then output pooled_TTE4_1;
if treat = 0 then output pooled_TTE4_0;
run;

/*  STEP 4_1 Build the weights for subjects who were assigned to achieving the target LDL-C during the first year */
proc sql;
create table pooled_TTE4_11 as
select a.*, b.pdenom_1 from pooled_TTE4_1 a left join _modelAd_1 b 
on a.subjid = b.subjid;
quit;

data pooled_TTE4_11;
set pooled_TTE4_11;
unsw = 1.0 / pdenom_1;
run;

/* weight set to 1 for subjects who were assigned to achieving the target LDL-C during the first year */
/* subjects were censored if they did not achieve the target LDL-C level at the end of the first year*/
data pooled_TTE4_11;
set pooled_TTE4_11;
if time_b=0 then unsw=1;
else if c=1 then unsw=0; 
run;

/* STEP 4_2 Build the weights for subjects who were assigned to not achieving the target LDL-C during the first year */
proc sql;
create table pooled_TTE4_00 as
select a.*, b.pdenom_0 from pooled_TTE4_0 a left join _modelAd_0 b 
on a.subjid = b.subjid;
quit;

data pooled_TTE4_00;
set pooled_TTE4_00;
unsw = 1.0 / pdenom_0;
run;

/* subjects were censored if they achieved the target LDL-C level*/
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

/* STEP 5: Truncate the weights at the 99th percentile	*/
proc means data = pooled_TTE5 p99 noprint;
var unsw;
output out = pctl (keep = p99) p99 = p99;
run;
data temp;
set pctl;
call symput ('cutoff', p99);
run;
data pooled_TTE6;
set pooled_TTE5;
unsw_t = unsw;
if unsw>%sysevalf(&cutoff) then do;
	unsw_t = %sysevalf(&cutoff);
end;
run;

proc univariate data=pooled_TTE6; var unsw unsw_t; run;

/*STEP 6: Estimate weighted hazard ratio*/
proc phreg covs(aggregate) data=pooled_TTE6 nosummary; 
Id subjid; 
class  treat (ref="0") sex(ref="2") sdin_cat(ref="1")  bmi0_cat(ref="1")  cholesterol0_cat(ref="1")
drink_status0 (ref="0") smoking_status_ordinal0(ref="0")/param=ref;
MODEL follow_y*status_t(0)=treat time_b time_b*time_b 
sex sdin_cat bmi0_cat cholesterol0_cat drink_status0 smoking_status_ordinal0 
age0 age0*age0 dis_duration  first_ldl first_ldl*first_ldl 
diabetes0 hypertension0  liver_dis0 pneu_infl0 dementia0 depression0 COPD0 mi0 ihd0 pvd0 heartf0 angina0 
tia0 af0 stroke0 vte0 oa0 ckd0 Anxiety0 osteoporosis0 fracture0 fall0 varicose0 gi_bleed0 ra0 trauma0 gout0
nsaids_total0 ACE0 beta0 antico0 opio_total0 CCBs0 ppi0 ARB0 Glucocorticoids0 nitrate0 estrogen0 asp0 bisphosphonates0 
dmards0 thiazide0 corticosteroid0 antidiab0 ssri0 snri0 loop0 potsparing0 insulin0 colchicine0 thiazidelike0
hospitalization0 visit_n0 refer0/ eventcode=1 rl;
weight unsw_t;
/*by _Imputation_;*/
/*ODS output parameterestimates=parm_treat;*/
run;

/*
proc mianalyze parms=parm_treat;
modeleffects treat;
ods output parameterestimates=miestimate_treat;
run;
*/


/*Calculating the five-year risk difference*/
data pooled_TTE7;
set pooled_TTE6;
time_b2=time_b*time_b;
randtime_b=treat*time_b;
randtime_b2=treat*time_b2;
run;


/*The confidence intervals from this model will not be valid
Instead, we should use bootstraps to get valid, non-conservative confidence intervals*/
proc genmod data=pooled_TTE7 descending;
class treat(ref="0") /param=ref;
model Y=treat time_b time_b2 randtime_b randtime_b2/link=logit dist=bin; 
weight unsw_t;
ods output ParameterEstimates  = plrFit_ix_SWT;
run;

data plrFit_ix_SWT;
set plrFit_ix_SWT;
	if PARAMETER = "Scale" then delete;
run;

proc sql noprint;
	select ESTIMATE FORMAT =16.12 INTO: IBC_ESTIMATE separated by ' ' from plrFit_ix_SWT;
quit;

proc sql noprint;
	select PARAMETER INTO: MODEL separated by ' ' from plrFit_ix_SWT;
quit;

proc means sum noprint data = plrFit_ix_SWT;	
	var DF;
	output out = nobs (drop = _type_ _freq_ where=(_stat_ ="N"));
run;

proc sql noprint;	
	select DF into:NVAR separated by ' ' from nobs;	quit;

data untreated (keep = s ci treat time_b);
set pooled_TTE7;
where time_b = 0;
	array var{&nvar} &model;
	array coef{&nvar} (&ibc_estimate);
	intercept = 1;
	s=1;
	treat = 0;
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