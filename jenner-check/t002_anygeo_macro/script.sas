/* Adapted from "ACS 5-year Estimates Import Code.sas" (AndrewTDey/Geospatial-Database-Creation)
   Exercises Macro 1 (AnyGeo), which reads a fixed-width ACS geographic header
   file (INFILE + INPUT with the documented column positions from the Census
   Summary File technical documentation) and labels every geography field.
   The macro body is unchanged from the source except the INFILE source: the
   source reads from "&sourced.&geography..txt" (an external, machine-specific
   Census download directory via %let sourced = '...'); here that one line
   reads from a "geosrc" fileref instead, populated inline just above from
   DATALINES, so the bundle stays a single self-contained script with no
   external file dependency. The inline sample mimics three rows of a real
   ACS 2011 5-year geography header file (a state row + two place-level rows
   for Massachusetts) built to the exact column layout the INPUT statement
   expects. */

filename geosrc temp;

data _null_;
  file geosrc;
  input line $char415.;
  put line;
  datalines4;
ACSSF MA0400000000011112525                                                                                                    00102138                                        0400000US25                             Massachusetts
ACSSF MA1600000000021112525                     07000                                                                          02102139                                        1600000US2507000                        Cambridge city, Massachusetts
ACSSF MA1600000000031112525                     37000                                                                          02102140                                        1600000US2537000                        Somerville city, Massachusetts
;;;;
run;

/*** Macro 1: AnyGeo: Imports the Geography File ***/
%macro AnyGeo(geography);
/*  All ACS geographic Summary File headers have the same following layout
    See Technical documentation for more information on geographic header files
    and additional ACS Geography information          */

data work.&geography;

  INFILE geosrc MISSOVER TRUNCOVER LRECL=500;

  LABEL FILEID  ='File Identification'          STUSAB   ='State Postal Abbreviation'
        SUMLEVEL='Summary Level'                COMPONENT='geographic Component'
        LOGRECNO='Logical Record Number'        US       ='US'
        REGION  ='Region'                       DIVISION ='Division'
        STATECE ='State (Census Code)'          STATE    ='State (FIPS Code)'
        COUNTY  ='County'                       COUSUB   ='County Subdivision (FIPS)'
        PLACE   ='Place (FIPS Code)'            TRACT    ='Census Tract'
        BLKGRP  ='Block Group'                  CONCIT   ='Consolidated City'
        CSA     ='Combined Statistical Area'    METDIV  ='Metropolitan Division'
        UA      ='Urban Area'                   UACP    ='Urban Area Central Place'
        VTD     ='Voting District'              ZCTA3  ='ZIP Code Tabulation Area (3-digit)'
        SUBMCD  ='Subbarrio (FIPS)'             SDELM  ='School District (Elementary)'
        SDSEC   ='School District (Secondary)'  SDUNI  ='School District (Unified)'
        UR      ='Urban/Rural'                  PCI    ='Principal City Indicator'
        TAZ     ='Traffic Analysis Zone'        UGA    ='Urban Growth Area'
        GEOID   ='geographic Identifier'        NAME   ='Area Name'
        AIANHH  ='American Indian Area/Alaska Native Area/Hawaiian Home Land (Census)'
        AIANHHFP='American Indian Area/Alaska Native Area/Hawaiian Home Land (FIPS)'
        AIHHTLI ='American Indian Trust Land/Hawaiian Home Land Indicator'
        AITSCE  ='American Indian Tribal Subdivision (Census)'
        AITS    ='American Indian Tribal Subdivision (FIPS)'
        ANRC    ='Alaska Native Regional Corporation (FIPS)'
        CBSA    ='Metropolitan and Micropolitan Statistical Area'
        MACC    ='Metropolitan Area Central City'
        MEMI    ='Metropolitan/Micropolitan Indicator Flag'
        NECTA   ='New England City and Town Combined Statistical Area'
        CNECTA  ='New England City and Town Area'
        NECTADIV='New England City and Town Area Division'
        CDCURR  ='Current Congressional District'
        SLDU    ='State Legislative District Upper'
        SLDL    ='State Legislative District Lower'
        ZCTA5   ='ZIP Code Tabulation Area (5-digit)'
        PUMA5   ='Public Use Microdata Area - 5% File'
        PUMA1   ='Public Use Microdata Area - 1% File'                                  ;
  INPUT
        FILEID    $ 1-6         STUSAB    $ 7-8         SUMLEVEL  $ 9-11
        COMPONENT $ 12-13       LOGRECNO  $ 14-20       US        $ 21-21
        REGION    $ 22-22       DIVISION  $ 23-23       STATECE   $ 24-25
        STATE     $ 26-27       COUNTY    $ 28-30       COUSUB    $ 31-35
        PLACE     $ 36-40       TRACT     $ 41-46       BLKGRP    $ 47-47
	/***AD 6/6/23: Commented out geographies that are not needed***/
/*        CONCIT    $ 48-52       AIANHH    $ 53-56       AIANHHFP  $ 57-61*/
/*        AIHHTLI   $ 62-62       AITSCE    $ 63-65       AITS      $ 66-70                           */
/*        ANRC      $ 71-75       CBSA      $ 76-80       CSA       $ 81-83*/
/*        METDIV    $ 84-88       MACC      $ 89-89       MEMI      $ 90-90                           */
/*        NECTA     $ 91-95       CNECTA    $ 96-98       NECTADIV  $ 99-103  */
/*        UA        $ 104-108     UACP      $ 109-113     CDCURR    $ 114-115                         */
/*        SLDU      $ 116-118     SLDL      $ 119-121     VTD       $ 122-127 */
  	    ZCTA3     $ 128-130     ZCTA5     $ 131-135     SUBMCD    $ 136-137
/*        SDELM     $ 138-142     SDSEC     $ 143-147     SDUNI     $ 148-152*/
/*        UR        $ 153-153     PCI       $ 154-154     TAZ       $ 155-160                         */
/*        UGA       $ 161-165     PUMA5     $ 166-170     PUMA1     $ 171-175*/
        GEOID     $ 176-215     NAME      $ 216-415                           ;
run;
%mend;

%AnyGeo(e20115ma);

proc print data=work.e20115ma label;
  var stusab sumlevel logrecno state zcta5 geoid name;
run;
