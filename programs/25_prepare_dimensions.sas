/* Compute reusable attributes once and prune dimensions before joins. */
data &caslib..customers_prep;
  length CustomerName $100;
  set &caslib..customers_raw;
  CustomerName=catx(' ',FirstName,MI,LastName);
run;

data &caslib..customers_prep_var;
  length CustomerName varchar(100);
  set &caslib..customers_var;
  CustomerName=catx(' ',FirstName,MI,LastName);
run;

data &caslib..countrys_thin;
  set &caslib..countrycodes_raw(keep=Country Country_Name);
run;

data &caslib..products_thin;
  set &caslib..products_raw(keep=ProductID Item Manufacturer);
run;

data &caslib..customers_thin;
  set &caslib..customers_prep(keep=CustomerID CustomerName);
run;
data &caslib..customers_thin_var;
  set &caslib..customers_prep_var(keep=CustomerID CustomerName);
run;

%table_details(countrys_thin)
%table_details(products_thin)
%table_details(customers_thin)
%table_details(customers_prep_var)
%table_details(customers_thin_var)
