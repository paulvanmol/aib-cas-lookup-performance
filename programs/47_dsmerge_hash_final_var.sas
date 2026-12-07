
/****************************************************************************** 
 DATA step merge - Hash Hybrid Final
******************************************************************************/
/****************************************************************************** 
 Preliminaries: Clear out the WORK library
******************************************************************************/
proc datasets library=work kill nolist nodetails;
run; quit;

%let StartTime=%qsysfunc(time());

/*
proc sort data=lookup.orders out=orders;
	by CustomerID;
run;
*/
data casuser.dsmerge_final;
if _n_=1 then do;
	   if 0 then do;
		   /* Get the lookup table variables into the PDV */
		set casuser.countrycodes_var;
	   	set casuser.Products_thin(keep=ProductID Item Manufacturer);
    	end;
		/* Initialize the CountryCodes hash */
		declare hash codes(dataset:'casuser.countrycodes_var');
			codes.definekey('Country');
			codes.definedata('Country_Name');
			codes.defineDone();
		/* Initialize the Products hash */
		declare hash hProd(dataset:'casuser.Products_thin');
			hProd.definekey('ProductID');
			hProd.definedata('Item','Manufacturer');
			hProd.defineDone();
			end;
	merge casuser.orders_var (in=ordered)
		  casuser.Customers_thin (keep=CustomerID CustomerName) ;
	by CustomerID;
	rc=codes.find();
	rc=hProd.find();
	if ordered;
	drop rc  ;
run;

%let EndTime=%qsysfunc(time());
%let ElapsedTime=%qsysfunc(putn(%sysevalf(%superq(EndTime)-%superq(StartTime)),e8601tm.));
%put NOTE: &=ElapsedTime;
/****************************************************************************** 
Data validation
******************************************************************************/
title "DSMERGE_FINAL Info";
proc sql;
select memname, nlobs format=comma12., nvar 
	from dictionary.tables
	where libname='CASUSER'
	  and memname ='DSMERGE_FINAL'
	;
quit;
title;
	

