cas mysession; 


/*Elapsed Time 17.28 seconds*/

/****************************************************************************** 
 FedSQL Left Join
******************************************************************************/
/****************************************************************************** 
 Preliminaries: Clear out the WORK library
******************************************************************************/


%let StartTime=%qsysfunc(time());
proc casutil ; 
droptable casdata="FedSQL_final_compressed" incaslib="casuser" quiet; 
quit; 
/****************************************************************************** 
 Look up Country (17 rows)
******************************************************************************/
proc FedSQL _method sessref=mysession;
create table casuser.FedSQL_final_compressed {options compress=true replication=0 replace=true} as
select o.OrderID,o.OrderDate,o.CustomerID,o.Country,o.ProductID,o.Quantity,
             c.Country_Name,p.Item,p.Manufacturer,u.CustomerName
             /*o.*
		,Country_Name
		,trim(Item)||' by '||trim(Manufacturer) as Product
 		,trim(FirstName)||' '||MI||'. '||trim(LastName) as Name*/
	from 
	   casuser.orders_compressed as o
	      left join
		casuser.countrycodes_var as c
	on o.country=c.country
	      left join
		casuser.products_var as p
	on o.ProductID=p.ProductID
		   left join
		casuser.Customers_compressed as u
	on o.CustomerID=u.CustomerID
;
quit;

proc casutil ; 
promote casdata="FedSQL_final_compressed" incaslib="casuser" casout="FedSQL_final_compressed" outcaslib="casuser"  ;
*save casdata="FedSQL_final_compressed" incaslib="casuser" outcaslib="casuser" casout="FedSQL_final_compressed.sashdat" replace ; 
contents casdata="FedSQL_final_compressed" incaslib="casuser"; 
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
	  and memname ='FEDSQL_FINAL_COMPRESSED'
	;
quit;
title;
