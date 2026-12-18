options obs=100; /* cap input rows for the captured run */

/* formats the macro expects (defined in the project's Main script) and a small mock ADEFF dataset */
proc format;
  value trtn 1="Placebo" 2="Neutrogena Regenerating Cream" 3='0.15%SM 5253';
  value timenum 0="Day 0" 28="Day 28";
run;

data adeff;
  length test $40 evtest $40 treatment $10 trt $40 evstresc $30;
  do trtn = 1 to 3;
    treatment = "Group " || put(trtn, 1.);
    trt = put(trtn, trtn.);
    do randoid = 1 to 5;
      do visitdy = 0, 28;
        test = "Questionnaire-Feel";
        evtest = "Feel";
        site = 4;
        evstresn = 1 + mod(randoid*7 + trtn*trtn + (visitdy > 0)*trtn*randoid, 5);
        evstresc = put(evstresn, 1.);
        output;
      end;
    end;
  end;
run;

proc sort data=adeff;
  by test evtest trtn trt randoid visitdy;
run;
