/* options obs=100; caps input rows for the captured run */
options obs=100;

/* Mock weighted pooled-clone cohort shaped like the repo's pooled_TTE6:
   one row per subject per follow-up block with the competing-risk event
   time/status pair (follow_y, status_t: 1=revision, 0=censor), the IPCW
   weight (unsw_t), the binary outcome used by the GENMOD risk-difference
   step (Y), the treatment arm (treat), the follow-up block (time_b), and
   a small slice of baseline covariates matching t002's model (sex,
   drink_status0, age0, dis_duration, first_ldl, hospitalization0).
   Y is deliberately noisy (overlapping across treat/time_b) so the
   logistic fit converges to finite coefficients instead of separating
   perfectly. Only 5 subjects carry a time_b=0 record so the final
   per-subject 5-year survival projection (STEP 6's DO time_b = 0 to 4
   loop, run once per source row) stays well under the 100-observation
   unlicensed-tier output cap. */
data pooled_TTE6;
input subjid treat time_b follow_y status_t Y unsw_t sex drink_status0 age0 dis_duration first_ldl hospitalization0;
datalines;
1  0 0 1.0 0 0 1.10 1 0 58 1.1 3.3 0
1  1 0 1.0 0 1.00 1.00 1 0 58 1.1 3.3 0
2  0 0 1.0 0 0 1.30 2 1 66 0.4 4.0 2
2  1 0 1.0 0 0 1.00 2 1 66 0.4 4.0 2
3  0 0 1.0 0 1 1.20 1 1 49 2.6 2.8 1
3  1 0 1.0 1 1 1.00 1 1 49 2.6 2.8 1
4  0 0 1.0 0 0 1.40 2 0 71 1.9 3.6 3
4  1 0 1.0 0 1 1.00 2 0 71 1.9 3.6 3
5  0 0 1.0 0 0 1.10 1 1 55 0.8 3.1 0
5  1 0 1.0 1 1 1.00 1 1 55 0.8 3.1 0
6  0 1 2.0 0 1 1.30 2 0 63 3.0 4.4 2
6  1 1 2.0 0 0 1.00 2 0 63 3.0 4.4 2
7  0 1 2.0 0 0 1.10 1 0 60 1.0 3.0 1
7  1 1 2.0 1 1 1.00 1 0 60 1.0 3.0 1
8  0 1 2.0 0 0 1.20 2 1 68 2.1 3.8 2
8  1 1 2.0 0 1 1.00 2 1 68 2.1 3.8 2
9  0 1 2.0 0 1 1.10 1 0 52 0.6 2.9 0
9  1 1 2.0 1 1 1.00 1 0 52 0.6 2.9 0
1  0 1 2.0 0 0 1.15 1 0 58 1.1 3.3 0
1  1 1 2.0 1 1 1.55 1 0 58 1.1 3.3 0
2  0 1 2.0 1 1 1.35 2 1 66 0.4 4.0 2
2  1 1 2.0 0 0 1.05 2 1 66 0.4 4.0 2
3  0 1 2.0 0 0 1.25 1 1 49 2.6 2.8 1
3  1 1 2.0 1 1 2.10 1 1 49 2.6 2.8 1
4  0 1 2.0 0 1 1.45 2 0 71 1.9 3.6 3
4  1 1 2.0 0 0 1.10 2 0 71 1.9 3.6 3
5  0 1 2.0 1 0 1.15 1 1 55 0.8 3.1 0
5  1 1 2.0 0 1 1.30 1 1 55 0.8 3.1 0
1  0 2 3.0 0 1 1.20 1 0 58 1.1 3.3 0
2  0 2 3.0 0 0 1.40 2 1 66 0.4 4.0 2
3  0 2 3.0 1 1 1.30 1 1 49 2.6 2.8 1
4  0 2 3.0 0 0 1.50 2 0 71 1.9 3.6 3
;
run;
