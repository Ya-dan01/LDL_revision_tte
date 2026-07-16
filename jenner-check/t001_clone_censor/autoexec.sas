/* options obs=100; caps input rows for the captured run */
options obs=100;

/* Mock person-year panel shaped like the repo's d_all: one row per
   subject per follow-up block (time_b), with the achieve-target-LDL-C
   flag (A), the early-discontinuation flag (C1), whether a knee/hip
   replacement revision happened in this block (revision), and the three
   dates the original script compares (index_date, revision_date,
   ldl_update_date). 6 subjects x up to 3 follow-up blocks each. */
data d_all;
informat subjid 8. time_b 8. A 8. C1 8. revision 8.
         index_date date9. revision_date date9. ldl_update_date date9.;
format index_date date9. revision_date date9. ldl_update_date date9.;
input subjid time_b A C1 revision index_date revision_date ldl_update_date;
datalines;
1 0 1 0 0 01JAN2015 . 15DEC2015
1 1 1 0 0 01JAN2015 . 15DEC2015
1 2 1 0 0 01JAN2015 . 15DEC2015
2 0 0 0 0 03FEB2015 . 20DEC2015
2 1 0 0 0 03FEB2015 . 20DEC2015
3 0 0 1 0 10MAR2015 . 01NOV2015
4 0 1 0 1 05APR2015 20NOV2015 30DEC2015
4 1 1 0 0 05APR2015 20NOV2015 30DEC2015
5 0 0 0 1 12MAY2015 01JUN2015 25DEC2015
6 0 1 0 0 22JUN2015 . 18DEC2015
6 1 0 0 0 22JUN2015 . 18DEC2015
6 2 1 0 0 22JUN2015 . 18DEC2015
;
run;
