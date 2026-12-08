/* Purpose: extract warm-season ED visits linked to eligibility and disability data
   Input  : nhis.BFC_yyyy (eligibility/disability), nhis.T20_yyyy (claims), nhis.T30_yyyy (fee codes)
   Output : wrk.ED_WARM */

%include "00_config.sas";

/* (1) stack yearly tables */
data wrk.BFC_ALL;
  set nhis.BFC:;
  AGE = STD_YYYY - BYEAR;
run;

data wrk.T20_ALL; set nhis.T20:; run;
data wrk.T30_ALL; set nhis.T30:; run;

/* (2) claims with emergency medical management fee codes */
data wrk.T30_ED;
  set wrk.T30_ALL;
  where MCARE_DIV_CD_ADJ in ('AC101','AC103','AC105',
                             'VA100','VA200','VA210','VA220','VA300','VA310','VA320',
                             'VA400','VA500','VA510','VA520','VA800','VA810','VA820')
     or substr(MCARE_DIV_CD_ADJ,1,2) in ('V1','V2','V3','V4','V5','V6','V7','V8','V9');
run;

/* (3) link to claim-level records */
proc sql;
  create table wrk.ED_CLAIMS as
  select A.CMN_KEY, B.*, substr(B.MDCARE_STRT_DT,1,4) as YYYY
  from wrk.T30_ED as A
  left join wrk.T20_ALL as B
    on A.CMN_KEY = B.CMN_KEY;
quit;

/* (4) link to eligibility and disability data of the same year */
proc sql;
  create table wrk.ED_LINKED as
  select A.*, B.*
  from wrk.ED_CLAIMS as A
  left join wrk.BFC_ALL as B
    on A.INDI_DSCM_NO = B.INDI_DSCM_NO
   and A.YYYY = B.STD_YYYY;
quit;

/* (5) study period and warm season */
data wrk.ED_WARM;
  set wrk.ED_LINKED;
  where input(STD_YYYY, 8.) between &year_start and &year_end;
  month = input(substr(MDCARE_STRT_DT,5,2), 8.);
  if &month_start <= month <= &month_end;
run;
