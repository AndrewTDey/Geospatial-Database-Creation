/* Adapted from "ACS 5-year Estimates Import Code.sas" (AndrewTDey/Geospatial-Database-Creation)
   Exercises Macro 2 (TableShells) and Macro 3 (TablesBySeq), which filter the
   ACS Sequence-Number/Table lookup metadata by table id and by sequence number.
   These macros are unchanged in logic from the source file (the closing %mend of
   TablesBySeq is written as "%mend TablesBySeq;" per documented SAS 9.4 %MEND
   syntax, in place of the source's non-standard "%mend(TablesBySeq);"). The
   upstream program builds work.SeqTabLookup from a Census-provided lookup file via
   LIBNAME stubs; here we supply a small mock work.SeqTabLookup with the same
   columns (tblid, seq, order, title) that the macros read, in place of that
   external file. */

options validvarname=v7;

data work.SeqTabLookup;
  length tblid $ 6 seq $ 4 title $ 80 order 8;
  input tblid $ seq $ order title & $80.;
  datalines;
B25014 0015 1 Tenure by Occupants per Room
B25014 0015 . Universe: Occupied housing units
B25014 0015 2 Owner occupied
B25077 0043 1 Median Value (Dollars)
B25077 0043 . Universe: Owner-occupied housing units
B06012 0056 1 Total
B06012 0056 2 Below 100 percent of the poverty level
B19013 0072 1 Median Household Income in the Past 12 Months
;
run;

/*** Macro 2: TableShells: Imports the Geography File ***/
%macro TableShells(tblid);
data work.Table_&tblid;
  set work.SeqTabLookup;
   /*Remove single quotes from metadata (Note: This is done to simplify reading in the
     metadata                                                                        */
   title=tranwrd(title, "'", "''");
   /*Remove non data lines these lines end with .7 and do NOT have a linking
     field in the data files they are made available for readability (they can be kept)*/
   if index(order,".") then order = ".";
   if tblid=upcase("&tblid") then output;
run;
%mend;

/****Macro 3: TablesBySeq****/;
%macro TablesBySeq(Seq);
/*The TablesBySeq Macro is a basic SAS set statement that will get basic metadata
  information about ACS Detailed Tables from the SeqTabLookup dataset by sequence number
  see chapter 5 and 6 of technical documentation for more information                  */
data work.Seq_&seq;
  set work.SeqTabLookup;
   /*Remove single quotes from metadata (Note: This is done to simplify reading in the
     metadata)                                                                          */
   title=tranwrd(title, "'", "''");
   /*Remove non data lines these lines end with .7 and do NOT have a linking
     field in the data files they are made available for readability (they can be kept)*/
   if index(order,".") then order = ".";
   if seq=upcase("&seq") then output;
run;
%mend TablesBySeq;

%TableShells(B25014);
%TablesBySeq(0015);

proc print data=work.Table_B25014;
run;

proc print data=work.Seq_0015;
run;
