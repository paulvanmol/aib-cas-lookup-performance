/* Copy to config/config.sas and edit for your environment. */
%let PROJECT_ROOT=/mnt/viya-share/data/aib-cas-lookup-performance;

/* CAS settings */
%let CAS_SESSION=mysession;
%let CASLIB=CASUSER;
%let CAS_TIMEOUT=1800;

/* SYNTHETIC or EXTERNAL */
%let DATA_MODE=SYNTHETIC;
%let SOURCE_DATA_DIR=&PROJECT_ROOT/data/source;

/* DEMO, WORKSHOP, SOURCE_SCALE, or CUSTOM */
%let DATA_PROFILE=SOURCE_SCALE;
%let CUSTOM_ORDER_ROWS=100000000;
%let CUSTOM_CUSTOMER_ROWS=10000000;
%let CUSTOM_PRODUCT_ROWS=7000;
%let RANDOM_SEED=271828;

/* Benchmark controls */
%let MEASURED_RUNS=1;
%let SELECTIVE_CUSTOMERS=100;
%let CAPTURE_SHOWSTAGES=Y;
%let KEEP_EXPERIMENT_TABLES=Y;
