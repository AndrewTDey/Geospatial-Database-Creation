/* Adapted from "ACS 5-year Estimates Import Code.sas" (AndrewTDey/Geospatial-Database-Creation)
   Exercises Macro 5 (AllTableShells), which uses PROC SQL to collect the
   distinct table ids in the lookup metadata, then a CALL EXECUTE loop to
   dynamically invoke Macro 2 (TableShells) once per table id -- a different
   technique from the direct macro calls in the t001 bundle. AllTableShells and
   TableShells are unchanged in logic from the source: the PROC SQL column
   reference is corrected from the source's "select distinct(tableid)" to
   "select distinct(tblid)" (work.SeqTabLookup has no tableid column -- tblid is
   the column TableShells itself reads two lines below), and the closing
   "%mend(AllTableShells);" is written as "%mend AllTableShells;" per documented
   SAS 9.4 %MEND syntax. As in t001, work.SeqTabLookup is supplied as a small
   mock dataset (tblid/seq/order/title columns) in place of the Census-provided
   lookup file the source normally reads via LIBNAME stubs. */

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

/*** Macro 2: TableShells ***/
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

/****Macro 5: AllTableShells****/
%macro AllTableShells;
/*The AllTableShells macro will divide up the SeqTabLookup dataset into separate
  metadata files by table ID for more information on the SeqTabLookup dataset
  of the technical documentation
  NOTE:  This is just an example of getting multiple table shells               */
/*Create a dataset with distinct table ids                                      */
proc sql;
    create table work.tblids as select distinct(tblid) from work.SeqTabLookup;
quit;

/*Call the TableShells macro with each distinct Table ID                        */
data _null_;
  set work.tblids;
    call execute('%TableShells(' || compress(tblid) || ')');
run;
%mend AllTableShells;

%AllTableShells;

proc print data=work.Table_B25014;
run;

proc print data=work.Table_B25077;
run;

proc print data=work.Table_B06012;
run;

proc print data=work.Table_B19013;
run;
