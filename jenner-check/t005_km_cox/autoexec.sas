options obs=100; /* cap input rows for the captured run */

/* the script reads <project>.eval and <project>.dbext_rd from a study library; here both are small mock tables in WORK */
%let project=work;

data eval;
  length evtest $40;
  do randoid = 1 to 12;
    do visitdy = 0, 14, 28, 42, 56;
      evtest = "Number of inflammatory lesions";
      tpt = ""; tptref = "";
      if mod(randoid, 2) = 0 then evstresn = 30 - visitdy/(4 + mod(randoid, 3)*2);
      else evstresn = 30 - visitdy/(6 + mod(randoid, 4)*2);
      output;
    end;
  end;
run;

data dbext_rd;
  length rdstresc $20 rdtest $10 rdsource $10;
  do randoid = 1 to 12;
    if mod(randoid, 2) = 0 then rdstresc = "Formulation X";
    else rdstresc = "Formulation Y";
    rdtest = "RAND"; rdsource = "DB";
    output;
  end;
run;
