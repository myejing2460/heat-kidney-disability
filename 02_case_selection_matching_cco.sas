/* Purpose: outcome selection, 1:1 matching and case-crossover structure for each outcome
   Input  : wrk.ED_WARM
   Output : &path_out/CCO_<group>_<outcome>.csv, &path_out/TableS1_matching_summary.csv */

%include "00_config.sas";

/* calendar for control days */
data wrk.DATE_BASE;
  do DT = mdy(1,1,&year_start) to mdy(12,31,&year_end);
    DATE    = put(DT, yymmddn8.);
    YEAR    = year(DT);
    MONTH   = month(DT);
    WEEKDAY = weekday(DT);
    output;
  end;
  drop DT;
run;

data wrk.PS_SUMMARY;
  length outcome $8 group $16 status $8 n_pwd n_comparator mean_ps_diff 8;
  stop;
run;

/*------------------------------------------------------------------------------
  1:1 propensity score matching, one disability group vs comparators
------------------------------------------------------------------------------*/
%macro psm(group, outcome);

  data matching;
    set wrk.CASES_&outcome;
    if &group = 1 or pwod = 1;
  run;

  proc psmatch data=matching;
    class sex_type age_group covid_period &group;
    psmodel &group(Treated='1') = sex_type age_group covid_period;
    match method=greedy(k=1) stat=lps caliper=0.2
          exact=(sex_type age_group covid_period);
    output out(obs=all)=ps_all matchid=_MatchID;
  run;

  /* sample size and mean PS difference before and after matching */
  proc sql;
    create table ps_sum as
    select "&outcome" as outcome length=8, "&group" as group length=16,
           "Before" as status length=8,
           sum(&group = 1) as n_pwd, sum(&group = 0) as n_comparator,
           mean(case when &group = 1 then _PS_ end)
             - mean(case when &group = 0 then _PS_ end) as mean_ps_diff
    from ps_all
    union all
    select "&outcome", "&group", "After",
           sum(&group = 1), sum(&group = 0),
           mean(case when &group = 1 then _PS_ end)
             - mean(case when &group = 0 then _PS_ end)
    from ps_all
    where _MatchID ne .;
  quit;

  proc append base=wrk.PS_SUMMARY data=ps_sum force; run;

  data wrk.MATCHED_&group._&outcome;
    set ps_all;
    if _MatchID ne .;
  run;

%mend psm;

/*------------------------------------------------------------------------------
  Time-stratified case-crossover structure and export
------------------------------------------------------------------------------*/
%macro make_cco(group, outcome);

  data step1;
    set wrk.MATCHED_&group._&outcome;
    EVENT_DT      = input(MDCARE_STRT_DT, yymmdd8.);
    EVENT_YEAR    = year(EVENT_DT);
    EVENT_MONTH   = month(EVENT_DT);
    EVENT_WEEKDAY = weekday(EVENT_DT);
  run;

  /* case day and control days in the same year, month and day of week */
  proc sql;
    create table step2 as
    select A.*,
           B.DATE as MATCHED_DATE,
           case when A.MDCARE_STRT_DT = B.DATE then 1 else 0 end as CASE_YN
    from step1 as A
    left join wrk.DATE_BASE as B
      on  A.EVENT_YEAR    = B.YEAR
      and A.EVENT_MONTH   = B.MONTH
      and A.EVENT_WEEKDAY = B.WEEKDAY
    order by A.INDI_DSCM_NO, A.MDCARE_STRT_DT, CASE_YN desc;
  quit;

  data wrk.CCO_&group._&outcome;
    set step2;
    retain ID 0;
    if CASE_YN = 1 then ID = ID + 1;
    keep CMN_KEY INDI_DSCM_NO MDCARE_STRT_DT STD_YYYY SEX_TYPE AGE
         RVSN_ADDR_CD MAIN_DSB_TYPE MATCHED_DATE CASE_YN ID;
  run;

  proc export data=wrk.CCO_&group._&outcome
              outfile="&path_out/CCO_&group._&outcome..csv"
              dbms=csv replace;
  run;

%mend make_cco;

/*------------------------------------------------------------------------------
  Pipeline for one outcome
------------------------------------------------------------------------------*/
%macro run_outcome(cond=, outcome=);

  /* (1) outcome by principal diagnosis */
  data step_dx;
    set wrk.ED_WARM;
    where &cond;
  run;

  /* (2) first ED visit per individual */
  proc sort data=step_dx; by INDI_DSCM_NO MDCARE_STRT_DT; run;

  data step_first;
    set step_dx;
    by INDI_DSCM_NO;
    if first.INDI_DSCM_NO;
  run;

  /* (3) exclude missing district code, Jeju and Ulleung */
  data step_region;
    set step_first;
    where RVSN_ADDR_CD not in ('', '50110', '50130', '47940');
  run;

  /* counts by disability type for the flow chart */
  proc freq data=step_region;
    tables MAIN_DSB_TYPE / missing;
  run;

  /* (4) study disability types and people without disability */
  data wrk.CASES_&outcome;
    set step_region;
    where MAIN_DSB_TYPE in ('01','02','03','04','06','08') or missing(MAIN_DSB_TYPE);

    physical     = (MAIN_DSB_TYPE = '01');
    brain        = (MAIN_DSB_TYPE = '02');
    vision_hear  = (MAIN_DSB_TYPE in ('03','04'));
    intellectual = (MAIN_DSB_TYPE = '06');
    mental       = (MAIN_DSB_TYPE = '08');
    main         = (physical + brain + vision_hear + intellectual + mental >= 1);
    pwod         = missing(MAIN_DSB_TYPE);

    covid_period = (input(STD_YYYY, 8.) in (2020, 2021, 2022));
    age_group    = floor(AGE / 10) * 10;
  run;

  /* (5) matching and case-crossover structure by disability group */
  %local i group;
  %do i = 1 %to 6;
    %let group = %scan(main physical brain vision_hear intellectual mental, &i);
    %psm(&group, &outcome);
    %make_cco(&group, &outcome);
  %end;

%mend run_outcome;

/*------------------------------------------------------------------------------
  Run
------------------------------------------------------------------------------*/
%run_outcome(outcome=N39, cond=%str(substr(SICK_SYM1,1,3) between 'N00' and 'N39'));
%run_outcome(outcome=AKI, cond=%str(substr(SICK_SYM1,1,3) = 'N17'));
%run_outcome(outcome=UTI, cond=%str(substr(SICK_SYM1,1,3) in ('N10','N30') or substr(SICK_SYM1,1,4) = 'N390'));
%run_outcome(outcome=URO, cond=%str(substr(SICK_SYM1,1,3) in ('N20','N21','N23')));

proc export data=wrk.PS_SUMMARY
            outfile="&path_out/TableS1_matching_summary.csv"
            dbms=csv replace;
run;
