options obs=100; /* cap input rows for the captured run */

/* the script reads <project>.dbext_rd and <project>.ae (plus formats) from a study library; here small mock tables live in WORK */
%let project=work;

proc format;
  value sev 1="Mild" 2="Moderate" 3="Severe";
  value type 1="Local" 2="Systemic";
run;

data dbext_rd;
  length rdstresc $10;
  do randoid = 1 to 12;
    rdstresc = "Group " || put(mod(randoid, 3) + 1, 1.);
    output;
  end;
run;

data ae;
  length aeterm $30;
  input randoid aeyn aetype aeterm $ aesev;
  datalines;
1 1 1 Itching 1
2 1 1 Itching 2
3 1 1 Redness 1
4 1 2 Headache 1
5 1 2 Headache 2
6 1 1 Redness 3
7 0 . . .
8 1 1 Itching 1
9 1 2 Nausea 2
10 1 1 Itching 1
11 1 2 Headache 1
12 1 1 Redness 2
;
run;
