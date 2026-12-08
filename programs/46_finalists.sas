/* Final head-to-head: no preparation versus reusable co-partitioned layout. */
%macro finalist(candidate=,orders=,customer=,out=);
  %do rep=0 %to &MEASURED_RUNS;
    %drop_cas(&out)
    %bench_start
    proc fedsql sessref=&CAS_SESSION %plan_opts(&rep);
      create table &caslib..&out {options replace=true replication=0} as
      select o.OrderID,o.OrderDate,o.CustomerID,o.Country,o.ProductID,o.Quantity,
             c.Country_Name,p.Item,p.Manufacturer,u.CustomerName
      from &caslib..&orders o
      left join &caslib..countrys_thin c on o.Country=c.Country
      left join &caslib..products_thin p on o.ProductID=p.ProductID
      left join &caslib..&customer u on o.CustomerID=u.CustomerID;
    quit;
    %bench_stop(experiment=Finalists,candidate=&candidate,rep=&rep,measured=%eval(&rep>0))
  %end;
%mend;
%finalist(candidate=FULL_DIRECT,orders=orders_raw,customer=customers_prep,out=finalist_full)
%finalist(candidate=LEAN_DIRECT,orders=orders_raw,customer=customers_thin,out=finalist_lean)
%finalist(candidate=PARTITIONED,orders=orders_by_customer,customer=customer_by_customer,out=finalist_partitioned)
%finalist(candidate=COMPRESSED,orders=orders_compressed,customer=customers_compressed,out=finalist_compressed )
%finalist(candidate=DVR,orders=orders_dvr,customer=customers_dvr,out=finalist_dvr)


%macro finalistds(candidate=,orders=,customer=,out=);
  %do rep=0 %to &MEASURED_RUNS;
    %drop_cas(&out)
    %bench_start
    data &caslib..&out;
    if _n_=1 then do;
	   if 0 then do;
		   /* Get the lookup table variables into the PDV */
		set &caslib..countrycodes_var;
	   	set &caslib..Products_thin(keep=ProductID Item Manufacturer);
    	end;
		/* Initialize the CountryCodes hash */
		declare hash codes(dataset:"&caslib..countrycodes_var");
			codes.definekey('Country');
			codes.definedata('Country_Name');
			codes.defineDone();
		/* Initialize the Products hash */
		declare hash hProd(dataset:"&caslib..Products_thin");
			hProd.definekey('ProductID');
			hProd.definedata('Item','Manufacturer');
			hProd.defineDone();
			end;
	merge &caslib..&orders (in=ordered)
		  &caslib..&customer (keep=CustomerID CustomerName) ;
	by CustomerID;
	rc=codes.find();
	rc=hProd.find();
	if ordered;
	drop rc  ;
    run;
    %bench_stop(experiment=Finalists,candidate=&candidate,rep=&rep,measured=%eval(&rep>0))
  %end;
%mend;
%finalistds(candidate=DSMERGE,orders=orders_var,customer=customers_thin_var,out=dsmerge_final)
