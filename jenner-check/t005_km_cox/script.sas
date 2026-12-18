
proc format;
  invalue trtn "Formulation X"=1
               "Formulation Y"=2
			 ;
run;

/*** set the treatment macro variables ***/
%let control=%str(FM081701-Placebo);
%let active=%str(FM081702-Staphefekt);
%let trtC=2.Formulation X;
%let trtA=1.Formulation Y;
%let BaseTime=0;


ods graphics / noborder;


/*** create adeff ***/
data temp;
  set &project..eval;
run;

data rand;
  set &project..dbext_rd;
run;

proc sort data=temp;
  by randoid visitdy tpt tptref;
run;

proc sort data=rand nodupkey;
  by randoid;
run;

data temp1;
  merge temp rand;
  by randoid;
run;

proc freq data=temp1;
  tables evtest;
run;

data adeff;
  set temp1(rename=(rdstresc=trt));
  if evtest="Number of inflammatory lesions";
  if randoid not in (9, 24, 54);
  label trt="Treatment";
  drop rdtest rdsource;
run;

proc sort data=adeff;
  by randoid visitdy;
run;

data adeff;
  set adeff;
  by randoid visitdy;
  if first.randoid then base=.;
  retain base;
  if visitdy=0 then base=evstresn;
  chg=evstresn-base;
run;



/**********************************************************************************************/
/************************************* moderate effect ******************************************/
/**********************************************************************************************/
data surv_temp_mod;
  set adeff;
  by randoid;
  if chg < -5 then cnsr=0;
    else cnsr=1;
  do i =1 to 70 by 1;
    if randoid=i and chg < -5 then output;
	else if randoid=i and last.randoid then output;
	end;
  keep randoid trt chg visitdy cnsr;
run;

data surv_inf_lesion_mod;
  set surv_temp_mod;
  by randoid;
  if first.randoid;
run;

/*********** K-M Plot **************/
proc sort data=surv_inf_lesion_mod;
  by trt visitdy;
run;

data max_aval;
  set surv_inf_lesion_mod;
  by trt visitdy;
  if last.trt then do;
    name="max_x"||trt;
	max_x=visitdy;
	output;
	end;
  call symput("max_x", max(max_x));
  call symput("axis_by", 7);
run;

data _null_;
  length timelist $200;
  timelist="0";
  do i = 7 to &max_x by 7;
    timelist=catx(" ", timelist, put(i, 3.));
	end;
  call symput("timelist", timelist);
run;

proc lifetest data=surv_inf_lesion_mod timelist=&timelist outsurv=curve method=km;
  time visitdy*cnsr(1);
  strata trt;
 ods output ProductLimitEstimates=atrisk;
 ods output CensoredSummary=censorinfo;
 ods output Quartiles=median(where=(percent=50));
 ods output homtests=pvalue(where=(test="Log-Rank"));
run;
ods output close;

proc phreg data=surv_inf_lesion_mod;
  class trt(ref="Formulation X");
  model visitdy*cnsr(1)=trt / risklimits;
ods output ParameterEstimates=hratio;
run;
ods output close;
