libname pro "D:\1.Data Science Course\6.SAS\2.Advanced SAS\SAS Project";
/*
=================================================================
	Author	 	: Shirmila Hewapathirana
	Create date	: 2025-01-03
	Description	: Mini Project - Advanced SAS Programming
=================================================================
/*IMPORT DATA*/
data pro.wireless;
infile "D:\1.Data Science Course\6.SAS\2.Advanced SAS\SAS Project\New_Wireless_Fixed.txt" 
dlm='09'x;
input 
@1 Acctno  		$14.
@15 Actdt  		mmddyy10.
@26 Deactdt  	mmddyy10.
@41 DeactReason $4.
@53 GoodCredit  $2.
@62 RatePlan  	$2.
@65 DealerType  $2.
@74 Age  		3.
@80 Province  	$2.
@83 Sales  		dollar8.2;

format
Actdt            mmddyy10.
Deactdt          mmddyy10.
Sales            dollar8.2 
;
run;

/*BROWSE DATASET*/
title Color=darkblue "BROWSE THE DATASET";
title2 Color=darkblue "FIRST AND LAST 10 OBSERVATIONS";
proc print data=pro.wireless(obs=10);
proc print data=pro.wireless(obs=102255 firstobs=102246);
run;
title;

/*CHECK LIST OF VARIABLES IN THE DATA SET*/
title Color=darkblue "VARIABLES LIST IN THE DATASET";
proc contents data=pro.wireless ;run;
title;

*CHECK FIVE NUMBER SUMMARY AND MISSING VALUES;
title Color=darkblue "FIVE NUMBER SUMMARY AND MISSING VALUES OF NUMERICAL VARIABLES";
proc means data=pro.wireless N NMISS MIN Q1 MEDIAN Q3 MAX MAXDEC=2;run;
title;

/*CHECK MISSING VALUES IN CATEGORICAL VARIABLES*/
title Color=darkblue "CHECK MISSING VALUES IN CATEGORICAL VARIABLES";
proc freq data=pro.wireless ;
tables DeactReason Province DealerType GoodCredit RatePlan;
run;title;

/*
1.1	EXPLORE AND DESCRIBE THE DATASET BRIEFLY.FOR EXAMPLE, IS THE ACCTNO UNIQUE?*/
Title Color=darkblue "IS THE 'Acctno' UNIQUE?";
Footnote Color=darkblue "It is evident that the 'Acctno' is unique";
Proc SQL;
select count(distinct Acctno) as UniqueAccounts, count(Acctno) as Accounts_Count
from pro.wireless;
Quit;title;footnote;

/*
1.1 WHAT IS THE NUMBER OF ACCOUNTS ACTIVATED?*/

title Color=darkblue "NUMBER OF ACCOUNTS ACTIVATED";
Proc SQL;
select count(Actdt) as Accounts_Activated
from pro.wireless;
Quit;title;

/*
1.1 WHAT IS THE NUMBER OF ACCOUNTS DEACTIVATED?*/
title Color=darkblue "NUMBER OF ACCOUNTS DEACTIVATED";
Proc SQL;
select count(Deactdt) as Accounts_Deactivated
from pro.wireless;
Quit;title;

/*
NUMBER OF ACCOUNTS REMAING ACTIVE*/

Title Color=darkblue "NUMBER OF ACCOUNTS REMAING ACTIVE";
Proc SQL;
select count(*) as Accounts_Remaining_Active
from pro.wireless
where Actdt is not null and Deactdt is missing;
Quit;title;

/*
1.1 WHEN ARE THE EARLIEST AND LATEST ACTIVATION/DEACTIVATION DATES AVAILABLE?*/
Title Color=darkblue "THE EARLIEST AND LATEST ACCOUNT ACTIVATION / DEACTIVATION DATES";
Proc SQL;
select 	
min(Actdt) as Earliest_Activation_Date format=mmddyy10., 
max(Actdt) as Latest_Activation_Date format=mmddyy10.,
min(Deactdt) as Earliest_Deactivation_Date format=mmddyy10., 
max(Deactdt) as Latest_Deactivation_Date format=mmddyy10.
from pro.wireless;
Quit;Title;


/*
1.2.A. WHAT ARE THE AGE AND PROVINCE DISTRIBUTIONS OF ACTIVE AND DEACTIVATED CUSTOMERS?

CREATE A HELPER COLUMN 'STATUS'(BASED ON 'Deactdt'/'Actdt') TO IDENTIFY STATUS OF ACCOUNTS.*/
proc sql;
create table pro.wireless_v1 as
select *,
case
when not missing(Deactdt) then 'Deactivated'
when not missing(Actdt) and missing(Deactdt) then 'Activated'
end 
as Status
from pro.wireless;
quit;
title Color=darkblue "DISTRIBUTION OF ACCOUNTS BY STATUS";
proc print data = pro.wireless_v1 (obs=5);run;title;
proc means data=pro.wireless_v1 N NMISS MIN Q1 MEDIAN Q3 MAX MAXDEC=2;run;

/*VISUALIZATION*/
/*PIE CHART*/
title color=darkblue "DISTRIBUTION OF ACCOUNTS BY STATUS";
proc gchart data=pro.wireless_v1;
pie Status /value=inside percent=outside;
pattern1 color=VLIYG;
pattern2 color=pink;
run;Title;


/*
1.2.A. WHAT ARE THE AGE AND PROVINCE DISTRIBUTIONS OF ACTIVE AND DEACTIVATED CUSTOMERS? 
*/

title Color=darkblue "AGE AND PROVINCE DISTRIBUTIONS OF ACTIVATED AND DEACTIVATED ACCOUNTS";
Proc Freq data=pro.wireless_v1 nlevels;
tables Status * Age; * / nocum  norow nocol;
tables Status * Province ; */nocum norow nocol;
Run;

/*VISUALIZATION*/
Title Color=darkblue "ACTIVATED ACCOUNTS BY PROVINCE";
Proc Sgplot data=pro.wireless_v1; 
styleattrs datacolors=(pink lightblue orange vliyg yellow);
vbar Province / datalabel group=Province Filltype=gradient;
where Status = 'Activated';
Run;

title color =darkblue "AGE DISTRIBUTION OF ACTIVATED ACCOUNTS";
Proc Sgplot data=pro.wireless_v1;
histogram Age / fillattrs=(color=vliyg) filltype = gradient;
density Age / lineattrs=(color=red);
where Status = 'Activated';
Run;

title color=darkblue "DEACTIVATED ACCOUNTS BY PROVINCE";
Proc Sgplot data=pro.wireless_v1; 
styleattrs datacolors=(pink lightblue orange vliyg yellow);
vbar Province / datalabel group=Province Filltype=gradient;
where Status = 'Deactivated';
Run;

title color=darkblue "AGE DISTRIBUTION OF DEACTIVATED ACCOUNTS";
Proc Sgplot data=pro.wireless_v1;
histogram Age / fillattrs=(color=pink) filltype = gradient;
density Age / lineattrs=(color=BLUE);
where Status = 'Deactivated';
Run;

/*
1.2.B. IS THERE ANY ASSOCIATION BETWEEN AGE AND ACTIVATION? 

AGE VS ACTIVATION
CONTINUOUS VS CATEGORICAL(LEVELS=2)
T-TEST

Assumptions for T-test:
1.Observations must be independent 
2.Data in each group should be normally distributed
3.Variances of the two groups should be equal
4.Both samples were obtained using a random sampling method.

TEST HYPOTHESIS
(H0): The mean Age is equal for both Accounts statuses.
	 (The mean test scores of both classes are equal)
(H1): The mean Age is not equal for both Accounts statuses.
	 (The mean test scores of both classes are not equal)
*/
Title color = darkblue "AGE DISTRIBUTION BY STATUS";
proc means data=pro.wireless_v1 N NMISS MEAN MEDIAN STD MIN MAX;
var Age; 
class Status;
run;

Title Color=darkblue "T-TEST: ASSOCIATION BETWEEN AGE AND ACCOUNT STATUS";
proc ttest data=pro.wireless_v1;
var Age; 
class Status;
run;

/*VISUALIZATION*/
title Color=darkblue 'AGE VS STATUS';
proc sgplot data = pro.wireless_v1;
styleattrs datacolors=(green red); 
vbox Age/ group= Status;
run;
title;


/* 
1.2.C: IS THERE ANY ASSOCIATION BETWEEN PROVINCE AND ACTIVATION

CATEGORICAL VS CATEGORICAL
CHI-SQUARE TEST OF INDEPENDENCE(ASSOCIATION)

Assumptions for Chi-square test:
1.Both variables are categorical.
2.All observations are independent
3.Levels in categorical variables should be mutually exclusive.
4.The total No of abservations should be 50 (or at least 30)
3.Expected value in each categoty should be at least 5

TEST HYPOTHESIS
(H0): There is no association between Province and Acccount Status;
	  Province and Acccount Status are independent.
(H1): There is an association between Province and Acccount Status;
	  Province and Acccount Status are not independent.
*/
Title Color=darkblue "CHI-SQUARE TEST OF INDEPENDENCE";
Title2 Color=darkblue "ASSOCIATION BETWEEN PROVINCE AND ACCOUNT STATUS";
proc freq data=pro.wireless_v1;
tables Status * Province / chisq; 
run;title;

/*VISUALIZATION*/
/*STACKED BAR CHART*/
title Color=darkblue "DISTRIBUTION OF ACCOUNT STATUS BY PROVINCE";
proc sgplot data=pro.wireless_v1;
vbar  Province/ datalabel group = Status filltype = gradient;
styleattrs datacolors=(VLIYG PINK);
run;

/*OR*/

/*GROUPED BAR CHART*/
title Color=darkblue "DISTRIBUTION OF ACCOUNT STATUS BY PROVINCE";
proc sgplot data=pro.wireless_v1;
VBAR Province/ datalabel group=Status groupdisplay=cluster filltype = gradient;
styleattrs datacolors=(VLIYG PINK);
run;

/*
1.3 SEGMENT THE CUSTOMERS BASED ON AGE, PROVINCE, AND SALES AMOUNT:
	SALES SEGMENT: < $100, $100-$500, $500-$800, $800 AND ABOVE.
	AGE SEGMENTS: < 20, 21-40, 41-60, 60 AND ABOVE.
*/

Proc Format;
value Sales_grp
 		.  = 'unknown'
low -< 100 = '< $100'
100 -< 500 = '$100-$500'
500 -< 800 = '$500-$800'
800 - high = '$800 and Above';

/*
AGE SEGMENTS: < 20, 21-40, 41-60, 60 AND ABOVE.*/
value Age_grp
        . = 'unknown'
low -< 21 = '< 21'
21 -< 41  = '21-40'
41 -< 61  = '41-60'
61 - high = '61 and Above';
Run;

/*
APPLY ABOVE FORMATS*/

data pro.wireless_v2;
set pro.wireless_v1;
*CREATE FORMATTED VARIABLES;
Age_grp = put(Age, Age_grp_fmt.);
Sales_grp = put(Sales, Sales_grp_fmt.);
run;
proc print data = pro.wireless_v2 (obs=5);run;

title Color=darkblue "DISTRIBUTION OF AGE GROUP";
proc freq data=pro.wireless_v2;
tables Age_grp;
/*where Status = 'Activated';*/
run;title;

/*GROUPED BAR CHART*/
title Color=darkblue "DISTRIBUTION OF AGE GROUP";
proc sgplot data=pro.wireless_v2;
VBAR Age_grp / datalabel groupdisplay=cluster Filltype=gradient;
run;

title Color=darkblue "DISTRIBUTION OF AGE GROUP BY ACCOUNT STATUS";
proc sgplot data=pro.wireless_v2;
VBAR Age_grp / datalabel group=Status groupdisplay=cluster Filltype=gradient;
styleattrs datacolors=(VLIYG PINK);
run;

title Color=darkblue "DISTRIBUTION OF SALES GROUP";
proc freq data=pro.wireless_v2;
tables Sales_grp;
run;title;

/*GROUPED BAR CHART*/
title Color=darkblue "DISTRIBUTION OF SALES GROUP";
proc sgplot data=pro.wireless_v2;
VBAR Sales_grp / datalabel groupdisplay=cluster Filltype=gradient;
run;

title Color=darkblue "DISTRIBUTION OF SALES GROUP BY ACCOUNT STATUS";
proc sgplot data=pro.wireless_v2;
VBAR Sales_grp / datalabel group=Status groupdisplay=cluster Filltype=gradient;
styleattrs datacolors=(VLIYG PINK);
run;


/* 1.4 Statistical Analysis:   

1) Calculate the tenure in days for each account and give its simple statistics.*/
Title Color=darkblue "CALCULATE THE TENURE IN DAYS FOR EACH ACCOUNT (From 01/20/1999 To 01/20/2001)";
Data pro.wireless_v3;
	set pro.wireless_v2;
	if not missing(Deactdt) then Tenure = Deactdt - Actdt;
	else if not missing(Actdt) and missing(Deactdt) then Tenure = mdy(01,20,2001) - Actdt; 
Run;
Proc Print data=pro.wireless_v3(obs=20 firstobs = 16);Run;title;


title Color=darkblue "SIMPLE STATISTICS";
Proc Means data=pro.wireless_v3 N Mean Median Std min max maxdec =2 ; *noprint;
var Tenure;
class Status;
Run;

/*
VISUALIZATION
TENURE DISTRIBUTION OF ACTIVE ACCOUNTS*/
title Color=darkblue "TENURE DISTRIBUTION OF ACTIVATED ACCOUNTS";
Proc Sgplot data=pro.wireless_v3;
histogram Tenure / fillattrs=(color=green) filltype = gradient;
density Tenure / lineattrs=(color=blue);
where Status = 'Activated';
Run;

/*
VISUALIZATION
TENURE DISTRIBUTION OF DEACTIVE ACCOUNTS*/
title Color=darkblue "TENURE DISTRIBUTION OF DEACTIVATED ACCOUNTS";
Proc Sgplot data=pro.wireless_v3;
histogram Tenure / fillattrs=(color=red) filltype = gradient;
density Tenure / lineattrs=(color=blue);
where Status = 'Deactivated';
Run;



/*
2) CALCULATE THE NUMBER OF ACCOUNTS DEACTIVATED FOR EACH MONTH.*/
data pro.wireless_v4; 
set pro.wireless_v3;
if not missing(Deactdt) then do;
	Deact_Month = Month(Deactdt);
	Deact_Year = Year(Deactdt);  
end;
else do;
	Deact_Month = .;
	Deact_Year = .;  
end;
format Deact_Month BEST12. Deact_Year BEST12.;  
run;

Title Color=darkblue "Number of Accounts Deactivated for Each Month, (By Year)";
proc print data = pro.wireless_v4 (obs=36 firstobs=27);
where Status = 'Deactivated';
run;title;

/*COUNT OF DEACT ACCOUNTS BY MONTH AND YEAR*/
title Color=darkblue "Summary of Deactivated Accounts by year/month";
footnote Color=darkblue "Missing values represent Number of Active accounts";
proc freq data=pro.wireless_v4;
tables Deact_Year * Deact_Month/ norow nocol; *list;
run;title;footnote;

/*COUNT OF DEACT ACCOUNTS BY MONTH*/
title Color=darkblue "Summary of Deactivated Accounts by year/month";
footnote Color=darkblue "Missing values represent Number of Active accounts";
proc freq data=pro.wireless_v4;
tables Deact_Year Deact_Month / nocum   norow nocol;  
run;title;footnote;

proc print data= pro.wireless_v4 (OBS = 56 firstobs=45);run;

/*
3) SEGMENT THE ACCOUNT, FIRST BY ACCOUNT STATUS “ACTIVE” AND “DEACTIVATED”, THEN BY 
   TENURE: < 30 DAYS, 31---60 DAYS, 61 DAYS--- ONE YEAR, OVER ONE YEAR. REPORT THE 
   NUMBER OF ACCOUNTS OF PERCENT OF ALL FOR EACH SEGMENT.
*/

*CREATE TENURE SEGMENTS;
Data pro.wireless_v5;
set pro.wireless_v4; 
length Tenure_Segment $20.;
	if missing(Tenure) then Tenure_Segment = 'Unknown';
	else if Tenure < 30 then Tenure_Segment = '< 30 days';
	else if Tenure <= 60 then Tenure_Segment = '31 - 60 days';
	else if Tenure <= 365 then Tenure_Segment = '61 days - one year';
	else Tenure_Segment = 'over one year';
Run;
proc print data = pro.wireless_v5 (obs=10);run;

Title Color=darkblue "NUMBER OF ACCOUNTS AS A PERCENT OF ALL FOR EACH SEGMENT";
Proc Freq data=pro.wireless_v5;
table Status * Tenure_Segment/ norow nocol; 
Run;

/*Contingency table*/
Title Color=darkblue "NUMBER OF ACCOUNTS AS A PERCENT OF DEACTIVATED ACCOUNTS BY 'TENURE SEGMENT' AND 'DEACTIVATED YEAR'";
proc freq data=pro.wireless_v5;
tables Status *Deact_Year * Tenure_Segment/ norow nocol; *list;
run;title;

/*VISUALIZATION*/
title Color=darkblue "ACCOUNT TENURE BY ACCOUNT STATUS";
proc sgplot data=pro.wireless_v5;
VBAR Tenure_Segment/ datalabel group=Status groupdisplay=cluster filltype = gradient;
styleattrs datacolors=(VLIYG PINK);
run;

title Color=darkblue "ACCOUNTS TENURE FOR DEACTIVATED ACCOUNTS";
Proc Sgplot data=pro.wireless_v5; 
styleattrs datacolors=(red);
vbar Tenure_segment / datalabel group=Status Filltype=gradient;
where Status = 'Deactivated';
Run;

title Color=darkblue "ACCOUNT TENURE BY PROVINCE FOR DEACTIVATED ACCOUNT STATUS";
proc sgplot data=pro.wireless_v5;
styleattrs datacolors= (red blue orange purple yellow);*(VLIYG PINK);
VBAR Tenure_Segment/ datalabel group=Province groupdisplay=cluster filltype = gradient;
where Status = 'Deactivated';
run;


*CROSS-TAB ACCOUNT STATUS AND TENURE SEGMENTS & REPORT COUNTS AND PERCENTAGES;
TITLE Color=darkblue "ACCOUNT SEGMENTATION BY STATUS AND TENURE";
proc freq data =pro.wireless_v5 ;
tables Status * Tenure_Segment / norow nocol nocum;* / list; 
where Status ne 'Activated'; 
run;title;


/*
4) TEST THE GENERAL ASSOCIATION BETWEEN THE TENURE SEGMENTS AND “GOOD CREDIT”
  “RATEPLAN ” AND “DEALERTYPE".

TENURE SEGMENT VS GOODCREDIT
CATEGORICAL VS CATEGORICAL
CHI-SQUARE TEST OF INDEPENDENCE

TEST HYPOTHESIS
(H0): There is no association between GoodCredit and Tenure_Segment;
	  GoodCredit and Tenure_Segment are independent.
(H1): There is an association between GoodCredit and Tenure_Segment;
	  GoodCredit and Tenure_Segment are not independent.

*/
title Color=darkblue "ASSOCIATION BETWEEN TENURE SEGMENT AND GOOD CREDIT";
proc freq data=pro.wireless_v5;
TABLES GoodCredit *Tenure_Segment  / CHISQ  norow nocol; *LIST;
/*WHERE Status ne 'Activated'; */
run;title;

/*VISUALIZATION*/
/*STACKED BAR CHART*/
title2 color = darkblue "TENURE SEGMENT - GOOD CREDIT";
proc sgplot data=pro.wireless_v5;
vbar  Tenure_Segment / datalabel group = GoodCredit filltype = gradient ;
styleattrs datacolors=(PINK VLIYG);
run;title;

/*GROUPED BAR CHART*/
title2 color = darkblue "TENURE SEGMENT - GOOD CREDIT";
proc sgplot data=pro.wireless_v5;
VBAR Tenure_segment/ datalabel GROUP = GoodCredit groupdisplay=cluster filltype = gradient ;
styleattrs datacolors=(PINK VLIYG);
RUN; Title;

/*
TENURE SEGMENT vs RATEPLAN
CATEGORICAL VS CATEGORICAL
CHI-SQUARE TEST OF INDEPENDENCE

TEST HYPOTHESIS
(H0): There is no association between;
	  Tenure_Segment and RatePlan are independent.
(H1): There is an association between Tenure_segment and RatePlan;
	  Tenure_Segment and RatePlan are not independent.
*/
title Color=darkblue "ASSOCIATION BETWEEN TENURE SEGMENT - RATE PLAN";
proc freq data=pro.wireless_v5;
TABLES RatePlan *Tenure_Segment  / CHISQ LIST norow nocol;
/*WHERE Status ne 'Activated'; */
run;title;

/*VISUALIZATION*/
/*STACKED BAR CHART*/
Title Color=darkblue "TENURE SEGMENT - RATE PLAN"; 
proc sgplot data=pro.wireless_v5;
vbar Tenure_Segment  / datalabel group =RatePlan filltype = gradient;
styleattrs datacolors=(VLIYG PINK lightblue orange);
run;title;

/*GROUPED BAR CHART*/
Title Color=darkblue "TENURE SEGMENT - RATE PLAN"; 
proc sgplot data=pro.wireless_v5;
VBAR Tenure_Segment/ datalabel GROUP =RatePlan  groupdisplay=cluster filltype = gradient;
styleattrs datacolors=(VLIYG PINK lightblue orange);
RUN; Title;

/*
TENURE SEGMENT VS DEALER TYPE
CATEGORICAL VS CATEGORICAL
CHI-SQUARE TEST OF INDEPENDENCE

TEST HYPOTHESIS
(H0): There is no association between DealerType and Tenure_Segment;
	  DealerType and Tenure_Segment are independent.
(H1): There is an association between DealerType and Tenure_Segment;
	  DealerType  and Tenure_Segment are not independent.

*/
title Color=darkblue "ASSOCIATION BETWEEN TENURE SEGMENT AND DEALER TYPE";
proc freq data=pro.wireless_v5;
TABLES DealerType *Tenure_Segment  / CHISQ  norow nocol; *LIST;
/*WHERE Status ne 'Activated'; */
run;title;

/*VISUALIZATION*/
/*STACKED BAR CHART*/
title2 color = darkblue "TENURE SEGMENT - DEALER TYPE";
proc sgplot data=pro.wireless_v5;
vbar  Tenure_Segment / datalabel group =DealerType filltype = gradient ;
styleattrs datacolors=(VLIYG PINK);
run;title;

/*GROUPED BAR CHART*/
title2 color = darkblue "TENURE SEGMENT - DEALER TYPE";
proc sgplot data=pro.wireless_v5;
VBAR Tenure_segment/ datalabel GROUP = DealerType groupdisplay=cluster filltype = gradient ;
styleattrs datacolors=(VLIYG PINK );
RUN; Title;


/*
DEALERTYPE vs RATEPLAN
CATEGORICAL VS CATEGORICAL
CHI-SQUARE TEST OF INDEPENDENCE

TEST HYPOTHESIS
(H0): There is no association between;
	  DealerType and RatePlan are independent.
(H1): There is an association between Tenure_segment and RatePlan;
	  DealerType and RatePlan are not independent.
*/
title Color=darkblue "ASSOCIATION BETWEEN DEALERTYPE- RATE PLAN";
proc freq data=pro.wireless_v5;
TABLES RatePlan * DealerType  / CHISQ LIST norow nocol;
/*WHERE Status ne 'Activated'; */
run;title;

/*VISUALIZATION*/
/*STACKED BAR CHART*/
Title Color=darkblue "DEALERTYPE - RATE PLAN"; 
proc sgplot data=pro.wireless_v5;
vbar DealerType / datalabel group =RatePlan filltype = gradient;
styleattrs datacolors=(VLIYG PINK lightblue orange);
run;title;

/*GROUPED BAR CHART*/
Title color=DARKBLUE "DEALERTYPE - RATE PLAN"; 
proc sgplot data=pro.wireless_v5;
VBAR RatePlan/ datalabel GROUP =DealerType  groupdisplay=cluster filltype = gradient;
styleattrs datacolors=(VLIYG PINK lightblue orange);
RUN; Title;


/*
5) IS THERE ANY ASSOCIATION BETWEEN THE ACCOUNT STATUS AND THE TENURE SEGMENTS?
   COULD YOU FIND A BETTER TENURE SEGMENTATION STRATEGY THAT IS MORE ASSOCIATED
   WITH THE ACCOUNT STATUS?

ACCOUNT STATUS vs TENURE_SEGMENTS
CATEGORICAL VS CATEGORICAL
CHI-SQUARE TEST OF INDEPENDENCE

TEST HYPOTHESIS
(H0): There is no association between 'Account_Status' and 'Tenure segment';
	  Tenure_segment and Account_Status are independent.
(H1): There is an association between 'Account_Status' and 'Tenure segment';
	  Tenure_segment and Account_Status are not independent.
*/
title Color=darkblue "ASSOCIATION BETWEEN ACCOUNT STATUS AND TENURE SEGMENT";
proc freq data=pro.wireless_v5; 
tables Status *Tenure_Segment / chisq norow nocol;
/*WHERE Status ne 'Activated'; */
RUN;title;
/*VISUALIZATION*/
/*STACKED BAR CHART*/ 
Title Color=darkblue "TENURE SEGMENT - ACCOUNT STATUS"; 
proc sgplot data=pro.wireless_v5;
vbar Tenure_Segment  / datalabel group = Status filltype = gradient;
styleattrs datacolors=(VLIYG PINK lightblue orange);
run;title;

/*GROUPED BAR CHART*/
Title Color=darkblue "TENURE SEGMENT - ACCOUNT STATUS"; 
proc sgplot data=pro.wireless_v5;
VBAR Tenure_Segment/ datalabel GROUP = Status  groupdisplay=cluster filltype = gradient;
styleattrs datacolors=(VLIYG PINK lightblue orange);
RUN; Title;

/*
COULD YOU FIND A BETTER TENURE SEGMENTATION STRATEGY THAT IS MORE ASSOCIATED
WITH THE ACCOUNT STATUS?*/

title Color=darkblue "EXPLORE TENURE DISTRIBUTION BY ACCOUNT STATUS";
title2 Color=darkblue "TENURE DISTRIBUTION FOR DEACTIVATED ACCOUNTS";
proc univariate data=pro.wireless_v5 normal plot;
var Tenure;
where Status = 'Deactivated';
run;

* CREATE REVISED TENURE SEGMENTS;
data pro.wireless_v6;
set pro.wireless_v5;  
length Tenure_Segment_R $21.;
    if missing(Tenure) then Tenure_Segment_R = 'Unknown';
    else if Tenure = 0 then Tenure_Segment_R = '0 days                            ';
/*	else if Tenure < 7 then Tenure_Segment_R = '1 - 7 days';*/
	else if Tenure < 30 then Tenure_Segment_R = '1 - 30 days';
	else if Tenure <= 90 then Tenure_Segment_R = '31 - 90 days';
	else if Tenure <= 180 then Tenure_Segment_R = '91 - 180 days';
	else if Tenure <= 365 then Tenure_Segment_R = '180 days - one year';
	else Tenure_Segment_R = 'over one year';
format Tenure_Segment_R $35.;
run;
proc print data=pro.wireless_v6 (obs = 26 firstobs = 17);run;

/*
ACCOUNT_STATUS VS REVISED TENURE SEGMENTS;
CATEGORICAL VS CATEGORICAL
CHI-SQUARE TEST OF INDEPENDENCE

TEST HYPOTHESIS
(H0): There is no association between 'Account Status' and 'Revised Tenure segment';
	  Revised_Tenure_segment and Acccount Status are independent.
(H1): There is an association between 'Account Status' and 'Revised Tenure segment';
	  Revised_Tenure_segment and Acccount Status are not independent.
*/

title Color=darkblue "ASSOCIATION BETWEEN ACCOUNT STATUS AND TENURE SEGMENT(REVISED)";
proc freq data=pro.wireless_v6;
tables Status * Tenure_Segment_R / CHISQ norow nocol;
run; title;

/*
CATEGORICAL VS CATEGORICAL
CHI-SQUARE TEST OF INDEPENDENCE

TEST HYPOTHESIS
(H0): There is no association between 'Account Active Status' and 'Revised Tenure segment';
	  Revised_Tenure_segment and Acccount Active Status are independent.
(H1): There is an association between 'Account Active Status' and 'Revised Tenure segment';
	  Revised_Tenure_segment and Acccount Active Status are not independent.
*/
proc freq data=pro.wireless_v6;
tables Status * Tenure_Segment_R / CHISQ norow nocol ;
/*where Status ne 'Activated';*/
run;

/*VISUALIZATION*/
/*STACKED BAR CHART*/
Title Color=darkblue "COMPARISON ACCOUNT STATUS - TENURE SEGMENT(REVISED)"; 
proc sgplot data=pro.wireless_v6;
vbar Tenure_Segment_R  / datalabel group =Status  filltype = gradient categoryorder=respasc;
styleattrs datacolors=(VLIYG PINK lightblue orange);
run;title;

/*GROUPED BAR CHART*/
Title Color=darkblue "COMPARISON ACCOUNT STATUS - TENURE SEGMENT(REVISED)"; 
proc sgplot data=pro.wireless_v6;
VBAR Tenure_Segment_R / datalabel GROUP = Status groupdisplay=cluster filltype = gradient categoryorder=respasc;
styleattrs datacolors=(VLIYG PINK lightblue orange);
RUN; Title;


/*
6) DOES THE SALES AMOUNT DIFFER AMONG DIFFERENT ACCOUNT STATUSES, GOODCREDIT, 
   AND CUSTOMER AGE SEGMENTS?

SALES AMOUNT BY ACCOUNT STATUS, GOOD CREDIT, AND CUSTOMER AGE SEGMENTS*/
Title Color=darkblue "COMPARISON OF SALES VS ACCOUNT STATUS, GOODCREDIT, AND CUSTOMER AGE";
Proc means data = pro.wireless_v6 maxdec =2;
class Status GoodCredit Age_grp;
var Sales;
Run;

/*
SALES VS STATUS
CONTINUOUS VS CATEGORICAL(LEVELS=2)
T-TEST

TEST HYPOTHESIS
(H0): The mean Sales is equal for both Accounts statuses.
	 (The mean test scores of both classes are equal)
(H1): The mean Sales is not equal for both Accounts statuses.
	 (The mean test scores of both classes are not equal)
*/
title Color=darkblue "SALES DISTRIBUTION BY STATUS";
proc ttest data = pro.wireless_v6;
var Sales;
class Status;
run;


/*
SALES VS GOODCREDIT
CONTINUOUS VS CATEGORICAL(LEVELS=2)
T-TEST

TEST HYPOTHESIS
(H0): The mean Sales is equal for both levels of Good Credit.
	 (The mean test scores of both classes are equal)
(H1): The mean Sales is not equal for both levels of Good Credit.
	 (The mean test scores of both classes are not equal)
*/
title Color=darkblue "SALES DISTRIBUTION BY GOODCREDIT";
proc ttest data = pro.wireless_v6;
var Sales;
class GoodCredit;
run;

/*VISUALIZATION*/
/*PIE CHART*/
title color=darkblue "DISTRIBUTION OF GOODCREDIT";
proc gchart data=pro.wireless_v1;
pie GoodCredit /value=inside percent=outside;
pattern1 color=pink;
pattern2 color=VLIYG;
run;Title;

/*
SALES VS AGE
CONTINUOUS VS CONTINUOUS
CORRELATION

TEST HYPOTHESIS
(H0): R=0 :There is no correlation between Sales and Age. 
	 	   The correlation coefficient (?) is zero.
(H1): R<>0:There is a correlation between Sales and Age. 
	 	   The correlation coefficient (?) is not zero.
*/
title Color=darkblue "SALES DISTRIBUTION BY AGE";
proc corr data = pro.wireless_v6;
var Sales Age;
run;

/*VISUALIZATION*/
*GRAPHICAL REPRESENTATION - SCATTER PLOT;
Title Color=darkblue "SALES DISTRIBUTION BY AGE(GROPED BY AGE GROUPS)";
proc sgplot data = pro.wireless_v6; 
scatter y=Sales x=Age / group=Age_grp markerattrs=(symbol=circlefilled);
run;


/*BACKUP*/
title Color=darkblue "DISTRIBUTION OF AGE GROUP(ACTIVE ACCOUNTS)";
proc freq data=pro.wireless_v6;
tables Age_grp;
where Status = 'Activated';
run;title;

/*GROUPED BAR CHART*/
title Color=darkblue "DISTRIBUTION OF AGE GROUP";
proc sgplot data=pro.wireless_v2;
where Status = 'Activated';
VBAR Age_grp / datalabel groupdisplay=cluster Filltype=gradient;
run;


/*================================================
  ACCOUNT DEACTIVATION PREDICTION FOR 6 MONTHS;
==================================================*/
proc print data=pro.wireless_v6 (obs=10);run;

/*Aggregate deactivations by month */
proc freq data=pro.wireless_v6;
tables Deactdt / out=pro.wireless_Deact_MonthCounts;
format Deactdt monyy7.;
run;

/*Remove the first row (missing or invalid data) */
data pro.wireless_Deact_MonthCounts;
set pro.wireless_Deact_MonthCounts;
if _n_ ne 1;
run;

proc print data=pro.wireless_Deact_MonthCounts;run;

/*Create the next 6 months */
title "Forecast the deactivation trends for the next 6 months";
data pro.wireless_6_Month;
input Deactdt monyy7.;
format Deactdt monyy7.;
cards;
FEB2001
MAR2001
APR2001
MAY2001
JUN2001
JUL2001
;
run;

proc print data=pro.wireless_6_Month;
run;

/* Combine historical and future data for prediction */
data pro.wireless_6_Month_Seq;
set pro.wireless_Deact_MonthCounts pro.wireless_6_Month;
if _n_ = 1 then do;
    if 0 then set pro.wireless_6_Month_Seq nobs=n_rows;
end;
Sequence = _n_ - 1;
run;
proc print data=pro.wireless_6_Month_Seq;run;

/* Checking correlation between Sequence and COUNT */
proc corr data=pro.wireless_6_Month_Seq plots=matrix(histogram);
var Sequence COUNT;
run;

/* Performing linear regression */
proc reg data=pro.wireless_6_Month_Seq;
model COUNT = Sequence;
output out=reg_out p=predicted r=residual;
run;

/* Diagnostic plots for regression */
proc sgplot data=reg_out;
scatter x=Sequence y=residual;
reg x=Sequence y=predicted;
title "Residual Plot";
run;

/* Predicting deactivations */
data pro.wireless_predict;
set pro.wireless_6_Month_Seq;
predicted = -269.78769 + 87.93231 * Sequence;
run;
proc print data=pro.wireless_predict;run;

/* Calculate the mean of predicted values */
proc means data=pro.wireless_predict mean;
var predicted;
run;

/* Calculate the mean of historical deactivations */
proc means data=pro.wireless_Deact_MonthCounts mean;
var COUNT;
run;

/*THANK YOU!*/
