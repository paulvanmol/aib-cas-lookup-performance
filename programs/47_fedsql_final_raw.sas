cas mysession; 
caslib _all_ assign; 

/*Client side load of lookup tables*/
/*
proc casutil; 
droptable casdata="orders" incaslib="casuser" quiet; 
droptable casdata="customers" incaslib="casuser" quiet; 
droptable casdata="countrycodes" incaslib="casuser" quiet; 
droptable casdata="products" incaslib="casuser" quiet; 
load data=lookup.orders casout="orders" outcaslib="casuser" promote; 
load data=lookup.products casout="products" outcaslib="casuser" promote; 
load data=lookup.customers casout="customers" outcaslib="casuser" promote; 
load data=lookup.countrycodes casout="countrycodes" outcaslib="casuser" promote; 
quit; */
/*Elapsed time 6.58 seconds*/
/*
proc casutil; 
list tables incaslib="casuser"; 
contents casdata="customers" incaslib="casuser" ;
contents casdata="orders" incaslib="casuser"; 
contents casdata="products" incaslib="casuser"; 
contents casdata="countrycodes" incaslib="casuser";  
quit; 
*/
/*server side load of lookup tables with varcharconversion*/
/*caslib lookcas datasource=(srctype="path") 
	path='/workshop/data_manipulation_in_base_sas/data/lookup' ;
proc casutil; 
droptable casdata="orders" incaslib="casuser" quiet; 
droptable casdata="customers" incaslib="casuser" quiet; 
droptable casdata="countrycodes" incaslib="casuser" quiet; 
droptable casdata="products" incaslib="casuser" quiet; 
load casdata="orders.sas7bdat" incaslib="lookcas" casout="orders" outcaslib="casuser" promote importoptions=(filetype="basesas" varcharconversion=16); 
load casdata="products.sas7bdat" incaslib="lookcas" casout="products" outcaslib="casuser" promote importoptions=(filetype="basesas" varcharconversion=16); 
load casdata="customers.sas7bdat" incaslib="lookcas" casout="customers" outcaslib="casuser" promote importoptions=(filetype="basesas" varcharconversion=16); 
load casdata="countrycodes.sas7bdat" incaslib="lookcas" casout="countrycodes" outcaslib="casuser" promote importoptions=(filetype="basesas" varcharconversion=16); 
quit; 

proc casutil; 
list tables incaslib="casuser"; 
contents casdata="customers" incaslib="casuser" ;
contents casdata="orders" incaslib="casuser"; 
contents casdata="products" incaslib="casuser"; 
contents casdata="countrycodes" incaslib="casuser";  
quit; 
*/

/*Elapsed Time 17.28 seconds*/

/****************************************************************************** 
 FedSQL Left Join
******************************************************************************/
/****************************************************************************** 
 Preliminaries: Clear out the WORK library
******************************************************************************/


%let StartTime=%qsysfunc(time());
proc casutil ; 
droptable casdata="FedSQL_final" incaslib="casuser" quiet; 
quit; 
/****************************************************************************** 
 Look up Country (17 rows)
******************************************************************************/
proc FedSQL _method sessref=mysession;
create table casuser.FedSQL_final as
select o.OrderID,o.OrderDate,o.CustomerID,o.Country,o.ProductID,o.Quantity,
             c.Country_Name,p.Item,p.Manufacturer,u.CustomerName
    /*o.*
		,Country_Name
		,trim(Item)||' by '||trim(Manufacturer) as Product
 		,trim(FirstName)||' '||MI||'. '||trim(LastName) as Name*/
	from 
	   casuser.orders_raw as o
	      left join
		casuser.countrycodes_raw as c
	on o.country=c.country
	      left join
		casuser.products_raw as p
	on o.ProductID=p.ProductID
		   left join
		casuser.Customers_prep as u
	on o.CustomerID=u.CustomerID
;
quit;

proc casutil ; 
promote casdata="FedSQL_final" incaslib="casuser" casout="FedSQL_final" outcaslib="casuser"  ;
*save casdata="FedSQL_final" incaslib="casuser" outcaslib="casuser" casout="FedSQL_final.sashdat" replace ; 
contents casdata="FedSQL_final" incaslib="casuser"; 
quit; 


%let EndTime=%qsysfunc(time());
%let ElapsedTime=%qsysfunc(putn(%sysevalf(%superq(EndTime)-%superq(StartTime)),e8601tm.));
%put NOTE: &=ElapsedTime;
/****************************************************************************** 
 Total Elapsed Time: 00:24
****************************************************************************** /

/****************************************************************************** 
 Data validation
******************************************************************************/
title "FedSQL Left Join Results";
proc sql;
select memname, nlobs format=comma12., nvar 
	from dictionary.tables
	where libname='CASUSER'
	  and memname ='FEDSQL_FINAL'
	;
quit;
title;
