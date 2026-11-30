*==============================================================================
* PS3 Replication - Acemoglu, Johnson, Robinson and Yared (2008),
* "Income and Democracy", American Economic Review 98(3): 808-842
*
* MASTER FILE: runs the whole replication.
*
* How to run:
*   1. Set the path below to the folder where you saved this repository
*      (not needed if you open main.do by double-clicking it: Stata then
*      starts in this folder).
*   2. Run this file. All outputs are written to output/.
*==============================================================================

clear all
set more off

* 1. Path to the repository folder - adjust if needed
* cd "C:/Users/yourname/Documents/ajry2008-income-democracy-replication"

* 2. Required package (installed once if missing)
capture which estadd
if _rc ssc install estout, replace

* 3. Output folders (created if missing)
capture mkdir "output"
capture mkdir "output/tables"
capture mkdir "output/figures"

* 4. Run the replication
do "code/01_table_replication.do"   // Table 1 of the report
do "code/02_figures.do"             // Figures 1 and 2 of the report

display "Replication finished. Outputs are in: `c(pwd)'/output"
