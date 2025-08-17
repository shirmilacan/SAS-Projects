libname sh "D:\1.Data Science Course\6.SAS\0.SAS_PROJECT_II\SAS_Final_Project\sh";
/*
=======================================================================
Author	 	: Shirmila Hewapathirana
Create date	: 2025-04-12
Description	: SAS Final Project
Business    :Primary  : Predict loan_amount to estimate loan sizes based on applicant characteristics.
Objectives   Secondary: Understand factors influencing loan_status (Approved/Rejected)
=======================================================================
/*import data*/
proc import datafile= "D:\1.Data Science Course\6.SAS\0.SAS_PROJECT_II\SAS_Final_Project\Loan.csv"
out=sh.loan_data
dbms=csv
replace;
guessingrows=500;
getnames=yes;
run;

/*Identify data types: Check and note the data types for each variable.*/
title color= darkblue "Variable Data Types";
proc contents data = sh.loan_data varnum; run;
title;

/*Display records: Show the first 5 and last 5 records of the dataset.*/
title color= darkblue "First 5 Records";
proc print data=sh.loan_data(obs=5);run;

title color= darkblue "Last 5 Records";
proc print data=sh.loan_data(obs=4269 firstobs = 4265);run;

/*Identify data types: Check and note the data types for each variable.*/
title color= darkblue "Variable Data Types";
proc contents data = sh.loan_data varnum; run;
title;

/*Rename Feature names*/
data sh.loan_data;
set sh.loan_data;
rename 
_education = education
_self_employed = self_employed
_loan_status = loan_status
_no_of_dependents = no_of_dependents
_income_annum = income_annum
_loan_amount = loan_amount
_loan_term = loan_term
_residential_assets = residential_assets
_commercial_assets = commercial_assets
_luxury_assets = luxury_assets
_bank_assets = bank_assets
;
run;

proc contents data=sh.loan_data varnum;run;

/*Convert Numeric Variables to Character*/

/*no_of_dependents as categorical*/
data sh.loan_data1;
set sh.loan_data;
no_of_dependents_char = put(no_of_dependents, 8.);
drop loan_id no_of_dependents; *loan_id is not necessary for my analysis;
rename no_of_dependents_char = no_of_dependents;
run;

/*change the loan_term to categorical (<=5 short_term, <= 15 Medium_Term, else long_term*/
data sh.loan_data2;
set sh.loan_data1;
length loan_term_category $11;
if loan_term <= 5 then loan_term_category = "short_term";
else if loan_term <= 15 then loan_term_category = "medium_term";
else loan_term_category = "long_term";
drop loan_term; 
rename loan_term_category = loan_term;
run;

/*check new dataset*/
proc print data=sh.loan_data2(obs=5); run;

proc freq data=sh.loan_data2;
tables loan_term no_of_dependents;run;

proc contents data = sh.loan_data2 varnum; run;

*FIVE NUMBER SUMMARY AND MISSING VALUES - NUMERICAL VARIABLES;
proc means data=sh.loan_data2 
N NMISS MIN Q1 MEDIAN Q3 MAX MAXDEC=2;
run;

/*Missing Value Analysis - Character Variables*/
title color= darkblue "Missing Entries per Categorical Variable";
proc freq data=sh.loan_data2;
tables _character_/missing;run;
title;

/*show Missing Entries of Vategorical variables*/
title color= darkblue "Missing Entries per Categorical Variable";
proc sql;
select count(*) as total,
sum(case when education = '' then 1 else 0 end) as education,
sum(case when self_employed = '' then 1 else 0 end) as self_employed,
sum(case when loan_status = '' then 1 else 0 end) as loan_status,
sum(case when no_of_dependents = '' then 1 else 0 end) as no_of_dependents,
sum(case when loan_term = '' then 1 else 0 end) as loan_term
from sh.loan_data2;
quit;
title;

/*Missing Value Analysis - Numeric Variables*/
title color= darkblue "Missing Entries for Numerical Variables";
proc means data=sh.loan_data2 nmiss;run;

/*Remove Duplicates*/
proc sort data = sh.loan_data2 nodupkey
out = sh.loan_sorted;
by _all_;run;/*check log for result*/

/*Univariate analysis: Conduct this analysis on all variables, 
creating appropriate visualizations.*/

/*Univariate analysis: For all numerical variables*/
title color= darkblue "Univatiate Analysis for Continuous Variables";
proc univariate data = sh.loan_data2 plot normal;
var _numeric_;run;title;

/*FOR PPT*/
Title  "UNIVARIATE ANALYSIS - LOAN_AMOUNT";
proc univariate data=sh.loan_data2 normal plot;
var Loan_amount;
run;
Title;

/*HISTOGRAM*/
Title  'LOAN_AMOUNT - HISTOGRAM AND DENSITY CURVE';
proc sgplot data=sh.loan_data2;
Histogram Loan_amount/ fillattrs=(color=BIGB)filltype = gradient;
Density Loan_amount;
run;Title;
 
/*BOX PLOT*/
Title  'LOAN_AMOUNT - BOX PLOT';
proc sgplot data=sh.loan_data2;
VBOX Loan_amount/ fillattrs=(color=lightgreen);
run;Title;

/*Q-Q PLOT*/
title  'LOAN_AMOUNT - Q-Q PLOT';
proc univariate data=sh.loan_data2;
var Loan_amount;
qqplot Loan_amount /normal;
run;title;

/*UNIVATIATE FOR ALL CATEGORICAL VARIABLES*/
title color= darkblue "Univariate Analysis for Categorical Variables";
proc freq data=sh.loan_data2;
tables
education self_employed loan_status
no_of_dependents loan_term / plots=freqplot ;
run;title;	

/*FOR PPT*/
/*FREQUENCY TABLE*/
Title  "UNIVARIATE DESCRIPTIVE ANALYSIS - EDUCATION";
proc freq data=sh.loan_data2;
tables education;
run;Title;

/*BAR CHART*/
Title  "VERTICAL BAR GRAPH OF EDUCATION";
proc sgplot data=sh.loan_data2;
styleattrs datacolors=(lightgreen lightorange skyblue);
vbar education / datalabel group=education Filltype=gradient;
yaxis grid;
run;Title;

/*PIE CHART*/
Title  "PIE CHART SHOWING CLASSIFICATION OF GENDER";
proc gchart data=sh.loan_data2; 
pie education/value=inside percent=outside;
pattern1 color=lightgreen;
pattern2 color=lightorange;
pattern3 color=skyblue;
run;Title;

/* Outlier Detection using Tukey Method */
%macro outlier_Analysis(data,var1);
proc univariate data=&data noprint;
var &var1;
output out=boxStats
Qrange=iqr
p75=Q3
p25=Q1;
run;
data _null_;
set boxStats;
LIF = Q1 - 1.5 * iqr;
UIF = Q3 + 1.5 * iqr;
/* Set global macro variables with dynamic names */
call symputx("LIF_&var1", LIF, 'G');
call symputx("UIF_&var1", UIF, 'G');
run;
title color= darkblue "Outlier detection for &var1";
data detected_outliers;
set &data;
if &var1 < &&LIF_&var1 or &var1 > &&UIF_&var1;
run;
proc print data=detected_outliers; run;
%mend outlier_Analysis;

/*OUTLIERS SHOWN IN THE BOX PLOTS*/
OPTIONS MPRINT;
title color= darkblue"Outlier detection for Bank_Assets";
%outlier_Analysis(sh.loan_data2,bank_assets);
title color= darkblue"Outlier detection for Commercial_Assets";
%outlier_Analysis(sh.loan_data2,commercial_assets);
title color= darkblue"Outlier detection for Residential_Assets";
%outlier_Analysis(sh.loan_data2,residential_assets);
title;

/*Drop Outliers*/
proc sql;
create table sh.data as
select * 
from sh.loan_data2
where 
bank_assets between &LIF_bank_assets and &UIF_bank_assets and
commercial_assets between &LIF_commercial_assets and &UIF_commercial_assets and
residential_assets between &LIF_residential_assets and &UIF_residential_assets;
quit;

/*Check the new dataset*/
proc contents data =sh.data varnum; run;
proc print data = sh.data (obs=5);run;

/*Bivariate analysis: 
Perform at least one analysis for each of the following hypothesis tests:*/
/*1	Correlation analysis to examine relationships between two numeric variables.*/
/*2	Chi-square test to assess independence between two categorical variables.*/
/*3	T-test or similar test to compare means/median between two groups.*/
/*4	Analysis of Variance (ANOVA) or similar test to compare means/median across multiple groups.*/

/*Correlation*/
/*
Assumptions
Assumptions for Correlation:
1.Level of measurement – Interval or ratio level
2.Variables should have a linear relationship 
3.Normallity 
4.Should have Paired values (x,y) 
5.No Outliers

TEST HYPOTHESIS
(H0): R=0 :There is no correlation between Income vs Loan Amount . 
	 	   The correlation coefficient is zero.
(H1): R<>0:There is a correlation between Income vs Loan Amount. 
	 	   The correlation coefficient is not zero.
*/

/*Linearity Check:*/
title "SCATTER PLOT FOR INCOME - LOAN_AMOUNT";
proc sgplot data = sh.data; 
scatter x=income_annum y=loan_amount ;
run;
/*It is observed that the fetures have have a linear relationship*/

/*Normality Check:Assumed met, based on CLT*/

*SUMMERIZATION;
title color= darkblue 'Summerization:INCOME - LOAN_AMOUNT';
proc means data=sh.data n nmiss min Q1 median Q3 max mean std cv maxdec=2;
var income_annum loan_amount;run;

*CORRELATION TEST;
title color= darkblue1 "Correlation Matrix of 2 Continuous Variables" ;
title color= darkblue2 " INCOME - LOAN_AMOUNT";
proc corr data =  sh.data PEARSON SPEARMAN KENDALL plots(maxpoints=none)=matrix(nvar=all histogram);
var income_annum loan_amount;run;

/*
P-value: < 0.05 indicates the correlation is statistically significant, meaning 
there is a relationship between income_annum and loan_amount.

Correlation Coefficient: 0.92809 shows a very strong positive relationship between 
income and loan amount. This means individuals with higher annual income are likely 
to take larger loans.
*/

********CATEGORICAL VS CATEGORICAL************;
/*2	Chi-square test to assess independence between two categorical variables.*/
/*
Assumptions for Chi-square test:
1.Both variables are categorical.
2.All observations are independent
3.Levels in categorical variables should be mutually exclusive.
4.The total No of abservations should be 50 (or at least 30)
3.Expected value in each categoty should be at least 5

TEST HYPOTHESIS
(H0): There is no association between self_employed & loan_status;
	  They are independent.
(H1): There is an association between self_employed & loan_status;
	  They are not independent.
/*
/*CHI-SQUARE TEST OF INDEPENDENCE*/
title color= darkblue  ' CONTINGENCY TABLE AND CHI-SQAURE TEST OF INDEPENDENCE';
title2 color= darkblue2  'SELF_EMPLOYED - LOAN_STATUS';
proc freq data=sh.data;
table self_employed * loan_status/ CHISQ ;
run;
title;

/*
Interpretation: 
Since p value is > 0.05 in all tests,we fail to reject the null hypothesis. 
Which means that there is no significant association between self_employed nature and loan_status. 
Hence, it is evident that the self_employed nature of the customer does not impact loan_status.

STACKED BAR CHART*/
title color= darkblue  "STACKED BAR CHART";
title color= darkblue2  "COMPARISON BETWEEN SELF_EMPLOYED - LOAN_STATUS"; 
proc sgplot data=sh.data;
VBAR  self_employed / datalabel GROUP = loan_status;* GROUPDISPLAY=CLUSTER FILLTYPE = GRADIENT;
styleattrs datacolors=(VLIYG pink);
RUN;
title;

/*GROUPED BAR CHART*/
title color= darkblue  "STACKED BAR CHART";
title color= darkblue2  "COMPARISON BETWEEN SELF_EMPLOYED - LOAN_STATUS"; 
proc sgplot data=sh.data;
VBAR self_employed / datalabel GROUP =  loan_status groupdisplay=cluster;* GROUPDISPLAY=CLUSTER FILLTYPE = GRADIENT;
styleattrs datacolors=(VLIYG PINK);
RUN;
title color= darkblue;

********CONTINUOUS  VS CATEGORICAL(2-LEVES)************;
/*
T-test or similar test to compare means/median between two groups.

Test Assumptions for T-test:
1.Independency 
2.Normally distributed
3.Group Variances should be equal
4.Sampling method - random sampling

First, select a categorical variable with 2 levels to perform T-test*/
proc freq data= sh.data nlevels;
tables 
education /*3 levels*/
loan_status /*2 levels*/
self_employed /*2 levels*/
no_of_dependents /*6 levels*/
loan_term /*3 levels*/
;
run;
/*I chose loan_status and self_employed as categoricalfeatures with 2 levels for t-test*/

/*Normality Check for Numerical feature:*/
*Based on CLT, I consider sample data is normlay distributed;

/*
Levene's Test for Equality of Variances 
(H0): The population variances are equal across the groups being compared.
(H1): At least one group's population variance differs from the others
*/
title color= darkblue "Equality of Variance Check: Loan Status Groups";
proc glm data=sh.data;
class loan_status;
model income_annum = loan_status;
means loan_status / hovtest=levene;
run;

/*
Interpretation of Results
- Since p > 0.05, we fail to reject the null hypothesis of equal variances.
- This means that the assumption of homogeneity of variances holds, and I 
  can proceed with a standard t-test instead of Welch’s t-test.

Running T-test
(HO): The mean of income_annum is equal between people with different loan_status.
(H1): The mean of income_annum is not equal between people with different loan_status.
*/
title color= darkblue "T-Test for Income based Loan_Status";
proc ttest data=sh.data;
class loan_status;
var income_annum;
run;

/*
Since the p-values are greater than 0.05, we fail to reject the null hypothesis. 
Therefore, we conclude that there is no statistically significant difference in 
income levels across different loan statuses.

visualization*/
title color= darkblue1 'GROUPED BOX PLOT';
title color= darkblue2 'INCOME VS LOAN_STATUS';
PROC SGPLOT DATA = sh.data;
styleattrs datacolors=(PINK LIGHTGREEN);
VBOX income_annum/ GROUP = loan_status;
RUN;


/*Analysis of Variance (ANOVA) or similar test to compare means/median across multiple groups.
I chose income_annum and education with 3 levels for ANOVA test

Anova test assumptions
1.Residuals (errors) should be normally distributed.
2.Variances across all groups should be equal.
3.Observations must be independent.
*/

/*Normality is met based on CLT

/*equal variance check
(H0): Variances of income across education groups are equal.
(H1): Variances differ across at least one education group.
*/
title color= darkblue "Equality of Variance Check: Education Groups";
proc glm data=sh.data;
class education;
model income_annum = education;
means education / hovtest=levene;

run;

/*There is no statistically significant difference in the variances of 
income_annum among different education groups. The variances are considered equal.*/

/* ANOVA: income_annum by Education level */

title color= darkblue "ANOVA Test for Income Across Education Levels";
proc anova data=sh.data;
    class education;
    model income_annum = education;   
run;
title;
/*
Interpretation of test results
- The null hypothesis states that the mean income_annum is the same across different education levels.
- Since p = 0.1395, which is greater than 0.05, we fail to reject the null hypothesis.
- The ANOVA test results indicate no statistically significant difference in mean income across 
  education levels.
*/
/*visualization*/
title 'GROUPED BOX PLOT';
title2 'INCOME VS EDUCATION';
PROC SGPLOT DATA = sh.data;
styleattrs datacolors=(PINK LIGHTGREEN LIGHTBLUE);
VBOX income_annum/ GROUP = education;
RUN;

/*
Select one continuous variable as the target. Perform Linear Regression to predict the target variable 
and evaluate the model's performance, providing a detailed explanation of the results.*/

/*Assumptions
1. Linearity:The relationship between the dependent variable and independent variable(s) should be linear.
2. Independence:Observations should be independent of each other.
3. Normality:The residuals (errors) should be normally distributed.
4. Equal Variance (Homoscedasticity):The variance of residuals should be consistent across all levels of the independent variable(s).


(H0):R=0 : The slope of the regression line is equal to zero, 
           meaning there is no significant linear relationship between income_annum and loan_amount.
(H1):R<>0: The slope of the regression line is not equal to zero, 
           meaning there is a significant linear relationship between income_annum and loan_amount.

/*Run Simple Linear Regression */
title "Simple Linear Regression: loan_amount ~ income_annum";
proc reg data=sh.data;
model loan_amount = income_annum;
output out=reg_out
predicted=pred
residual=resid;
run;
title;

/*
Regression Model
R-squared ˜= 0.8613, About 86% of variation in loan_amount is explained by income_annum.

Coefficient for income_annum is positive (around 3.00262). As income_annum increases, loan_amount tends to increase.
P-value for income_annum < 0.0001. It is statistically significant.

Model:
loan_amount= 3.00262*Income_annum - 2.9874

*/

/*Assumptions Checking */

/*Check Linearity: Actual vs Predicted */
title "Actual vs Predicted Values (Linearity Check)";
proc sgplot data=reg_out;
    scatter x=pred y=loan_amount;
    lineparm x=0 y=0 slope=1 / lineattrs=(color=red);
run;

/*
Actual vs Predicted scatter plot shows points closely around a straight line.
*/

/*Check Independence: It is Assumed */

/*Check Normality of Residuals:*/
/*sample size is large (n > 4000), the Central Limit Theorem applies — normality is acceptable.*/
title "Histogram of Residuals";
proc univariate data=reg_out normal;
var resid;
histogram resid / normal(color=red);
probplot resid / normal(color=blue);
run;


/*Homoscedasticity: Residuals vs Fitted */
proc sgplot data=reg_out;
    scatter x=pred y=resid;
    refline 0 / axis=y lineattrs=(color=red pattern=dash);
    title "Residuals vs Fitted Values (Homoscedasticity Check)";
run;

/*
Residuals vs Predicted plot looks like a random scatter with no clear pattern.
*/

Title Color=darkblue "INCOME BY LOAN AMOUNT(GROPED BY LOAN STATUS)";
proc sgplot data = sh.data; 
scatter y=Loan_amount x=income_annum / group=loan_status markerattrs=(symbol=circlefilled);
run;
