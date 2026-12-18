options obs=100; /* cap input rows for the captured run */

/* formats the macro expects (defined in the project's Main script) and a small mock ADEFF dataset */
proc format;
  value trtn 1="Placebo" 2="Neutrogena Regenerating Cream" 3='0.15%SM 5253';
  value timenum 0="Day 0" 28="Day 28";
run;

data adeff;
  length test $40 evtest $40 evgrpid $10;
  do trtn = 1 to 3;
    trt = put(trtn, trtn.);
    do randoid = 1 to 5;
      do visitdy = 0, 28;
        test = "Questionnaire-Smoothness";
        evtest = "Smoothness";
        evgrpid = "VISUAL";
        site = 4;
        evstresn = mod(randoid*3 + trtn + (visitdy > 0)*randoid, 4);
        output;
      end;
    end;
  end;
run;

proc sort data=adeff;
  by test evtest trtn trt randoid visitdy;
run;
