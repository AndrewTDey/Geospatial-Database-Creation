/* Adapted from "ACS 5-year Estimates Import Code.sas" (AndrewTDey/Geospatial-Database-Creation)
   Exercises Macro 4 (ReadDataFile), which generates a SAS DATA-step program as
   text (via FILE/PUT against the sequence metadata built by TablesBySeq) and
   then %includes and runs the file it just wrote -- a self-modifying codegen
   technique distinct from the other bundles. ReadDataFile, TablesBySeq and
   AnyGeo are unchanged in logic; &rootdir (where the generated program is
   written) and &sourced (where the estimate data lives, exactly as in the
   source, a separate location from &rootdir) both point at subdirectories of
   the run's own writable working directory instead of the source's external,
   machine-specific paths. A small mock ACS 2011 5-year "e" (estimate)
   sequence file is written to &sourced inline -- via a DATA _NULL_ step using
   the exact comma-delimited layout ReadDataFile's generated INPUT statement
   expects -- in place of the Census-sourced .txt download, so the bundle
   needs no separate shipped input file. */

options validvarname=v7;

%let year = 2011;
%let sourced = ./data/;
%let rootdir = ./gen/;

data _null_;
  rc = dcreate('data', '.');
  rc = dcreate('gen', '.');
run;

data _null_;
  file "&sourced.e&year.5ma0015000.txt";
  put "ACSSF,e,ma,000,0015,0000001,45230,12";
  put "ACSSF,e,ma,000,0015,0000002,38120,9";
run;

data work.SeqTabLookup;
  length tblid $ 6 seq $ 4 title $ 80 order 8;
  input tblid $ seq $ order title & $80.;
  datalines;
B25014 0015 1 Tenure by Occupants per Room
B25014 0015 . Universe: Occupied housing units
B25014 0015 2 Owner occupied
;
run;

/****Macro 3: TablesBySeq****/
%macro TablesBySeq(Seq);
data work.Seq_&seq;
  set work.SeqTabLookup;
   title=tranwrd(title, "'", "''");
   if index(order,".") then order = ".";
   if seq=upcase("&seq") then output;
run;
%mend TablesBySeq;

/****Macro 4: ReadDataFile:****/
%macro ReadDataFile(type,geo,seq);
/*The ReadDataFile is a macro that will generate SAS code for a specific estimate type,
  a specific geography, by sequence number.  The macro will write the code into the RootDir, and also run the code that it generates  */

data _null_;
  set work.Seq_&seq;
    FILE "&rootdir.&type.&year.5&geo.&seq.000.txt" ;

    if _n_ =1 then       do;
        put "TITLE ""&type.&year.5&geo.&seq.000"";";
        put "DATA work.SF&type.&seq.&geo;";
        put " ";
        put "   LENGTH FILEID   $6";
        put "          FILETYPE $6";
        put "          STUSAB   $2";
        put "          CHARITER $3";
        put "          SEQUENCE $4";
        put "          LOGRECNO $7;";
        put " ";
        put "INFILE '&sourced.&type.&year.5&geo.&seq.000.txt' DSD TRUNCOVER DELIMITER =',' LRECL=3000;";
        put " ";
        put "LABEL FILEID  ='File Identification'";
        put "      FILETYPE='File Type'  ";
        put "      STUSAB  ='State/U.S.-Abbreviation (USPS)'";
        put "      CHARITER='Character Iteration'";
        put "      SEQUENCE='Sequence Number'";
        put "      LOGRECNO='Logical Record Number'";
        put " ";
     end;
    if position ^=. then put " ";
    if order =.     then put "/*" title "*/";
    if order =1     then put " ";
    if order ^=. then    do;
        lineout= compress(tblid)||"&type"||compress(order)||"='"||trim(title)||"'";
        put lineout;
    end;
run;

data _null_;
  set work.Seq_&seq;
   FILE "&rootdir.&type.&year.5&geo.&seq.000.txt" MOD;
    if _n_ =1 then do;
        put ";";            put " ";        put " ";
        put "INPUT";        put " ";
        put "FILEID   $ ";
        put "FILETYPE $ ";
        put "STUSAB   $ ";
        put "CHARITER $ ";
        put "SEQUENCE $ ";
        put "LOGRECNO $ ";
    end;
    if order =1 then put " ";
    if order ^=. then    do;
        lineout= compress(tblid)||"&type"||compress(order);
        put lineout;
    end;
run;

data _null_;
   FILE "&rootdir.&type.&year.5&geo.&seq.000.txt" MOD;
        put ";"; put "RUN;";
run;

/*Run the generated code                                                                        */
%include "&rootdir.&type.&year.5&geo.&seq.000.txt";
%mend ReadDataFile;

%TablesBySeq(0015);
%ReadDataFile(e,ma,0015);

proc print data=work.SFe0015ma;
run;
