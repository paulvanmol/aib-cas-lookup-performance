/* Verify the four Base SAS inputs, then load them as session tables. */
%macro assert_source(member);
  %if not %sysfunc(exist(lookup.&member)) %then %do;
    %put ERROR: Required source table LOOKUP.&member was not found in &ACTIVE_DATA_DIR.;
    %abort cancel;
  %end;
%mend;
%assert_source(orders)
%assert_source(countrycodes)
%assert_source(products)
%assert_source(customers)

%let StartTime=%qsysfunc(time());
proc casutil;
  load data=lookup.orders       casout="orders_raw"       outcaslib="&CASLIB" replace;
  load data=lookup.countrycodes casout="countrycodes_raw" outcaslib="&CASLIB" replace;
  load data=lookup.products     casout="products_raw"     outcaslib="&CASLIB" replace;
  load data=lookup.customers    casout="customers_raw"    outcaslib="&CASLIB" replace;
quit;
%let EndTime=%qsysfunc(time());
%let ElapsedTime=%qsysfunc(putn(%sysevalf(%superq(EndTime)-%superq(StartTime)),e8601tm.));
%put NOTE: &=ElapsedTime;

/*server side load of lookup tables with varcharconversion*/
%let StartTime=%qsysfunc(time());
/*caslib lookcas clear;*/

proc cas ;
   /* Drop the caslib LOOKCAS if it exists */
       table.dropCaslib / caslib='LOOKCAS', quiet=TRUE;
quit;
caslib lookcas datasource=(srctype="path") 
	path="&PROJECT_ROOT./data/generated" ;
proc casutil; 
droptable casdata="orders_var" incaslib="casuser" quiet; 
droptable casdata="customers_var" incaslib="casuser" quiet; 
droptable casdata="countrycodes_var" incaslib="casuser" quiet; 
droptable casdata="products_var" incaslib="casuser" quiet; 
load casdata="orders.sas7bdat" incaslib="lookcas" casout="orders_var" outcaslib="casuser" promote importoptions=(filetype="basesas" varcharconversion=16); 
load casdata="products.sas7bdat" incaslib="lookcas" casout="products_var" outcaslib="casuser" promote importoptions=(filetype="basesas" varcharconversion=16); 
load casdata="customers.sas7bdat" incaslib="lookcas" casout="customers_var" outcaslib="casuser" promote importoptions=(filetype="basesas" varcharconversion=16); 
load casdata="countrycodes.sas7bdat" incaslib="lookcas" casout="countrycodes_var" outcaslib="casuser" promote importoptions=(filetype="basesas" varcharconversion=16); 
quit; 
%let EndTime=%qsysfunc(time());
%let ElapsedTime=%qsysfunc(putn(%sysevalf(%superq(EndTime)-%superq(StartTime)),e8601tm.));
%put NOTE: &=ElapsedTime;


%table_details(orders_raw)
%table_details(countrycodes_raw)
%table_details(products_raw)
%table_details(customers_raw)

proc casutil; 
list tables incaslib="casuser"; 
contents casdata="customers_raw" incaslib="casuser" ;
contents casdata="orders_raw" incaslib="casuser"; 
contents casdata="products_raw" incaslib="casuser"; 
contents casdata="countrycodes_raw" incaslib="casuser";  
quit; 

%table_details(orders_var)
%table_details(countrycodes_var)
%table_details(products_var)
%table_details(customers_var)

proc casutil; 
list tables incaslib="casuser"; 
contents casdata="customers_var" incaslib="casuser" ;
contents casdata="orders_var" incaslib="casuser"; 
contents casdata="products_var" incaslib="casuser"; 
contents casdata="countrycodes_var" incaslib="casuser";  
quit; 