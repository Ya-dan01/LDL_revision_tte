/* options obs=100; caps input rows for the captured run */
options obs=100;

/* Mock cohort shaped like the repo's pooled_TTE4 (person-year records
   post clone/censor step): subjid, treat, time_b, c (censoring
   indicator), adhr_1 (adherence outcome modeled below), and a small
   slice of the baseline covariates the original PROC LOGISTIC models
   condition on (sex, drink_status0, age0, dis_duration, first_ldl,
   hospitalization0). 20 subjects x 2 treat arms at time_b=0, plus a
   handful of time_b=1 follow-up rows, sized and varied enough for the
   logistic fit to converge. */
data pooled_TTE4;
input subjid treat time_b c adhr_1 sex drink_status0 age0 dis_duration first_ldl hospitalization0;
datalines;
1  0 0 0 1 1 0 58 1.1 3.3 0
1  1 0 0 1 1 0 58 1.1 3.3 0
2  0 0 1 0 2 1 66 0.4 4.0 2
2  1 0 0 1 2 1 66 0.4 4.0 2
3  0 0 0 1 1 1 49 2.6 2.8 1
3  1 0 1 0 1 1 49 2.6 2.8 1
4  0 0 1 0 2 0 71 1.9 3.6 3
4  1 0 0 1 2 0 71 1.9 3.6 3
5  0 0 0 1 1 1 55 0.8 3.1 0
5  1 0 1 0 1 1 55 0.8 3.1 0
6  0 0 1 0 2 0 63 3.0 4.4 2
6  1 0 0 1 2 0 63 3.0 4.4 2
7  0 0 0 1 1 0 60 1.0 3.0 1
7  1 0 1 0 1 0 60 1.0 3.0 1
8  0 0 1 0 2 1 68 2.1 3.8 2
8  1 0 0 1 2 1 68 2.1 3.8 2
9  0 0 0 1 1 0 52 0.6 2.9 0
9  1 0 1 0 1 0 52 0.6 2.9 0
10 0 0 1 0 2 1 74 2.9 4.6 3
10 1 0 0 1 2 1 74 2.9 4.6 3
11 0 0 0 1 1 1 57 1.3 3.2 1
11 1 0 1 0 1 1 57 1.3 3.2 1
12 0 0 1 0 2 0 64 2.2 3.9 2
12 1 0 0 1 2 0 64 2.2 3.9 2
13 0 0 0 1 1 0 59 0.9 3.1 0
13 1 0 0 1 1 0 59 0.9 3.1 0
14 0 0 1 0 2 1 70 2.7 4.3 3
14 1 0 1 0 2 1 70 2.7 4.3 3
15 0 0 0 1 1 1 51 0.5 2.7 0
15 1 0 0 1 1 1 51 0.5 2.7 0
16 0 0 1 0 2 0 67 2.4 4.1 2
16 1 0 1 0 2 0 67 2.4 4.1 2
1  0 1 0 1 1 0 58 1.1 3.3 0
1  1 1 0 1 1 0 58 1.1 3.3 0
3  1 1 0 1 1 1 49 2.6 2.8 1
5  1 1 0 1 1 1 55 0.8 3.1 0
7  1 1 0 1 1 0 60 1.0 3.0 1
9  1 1 0 1 1 0 52 0.6 2.9 0
;
run;
