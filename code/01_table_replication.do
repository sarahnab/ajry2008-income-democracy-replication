*==============================================================================
* 01_table_replication.do
* Produces Table 1 of the report: income and democracy - pooled OLS,
* fixed effects, and 2SLS with checks of the exclusion restriction.
*
*   (1) Pooled OLS                          AJRY Table 2, col 1
*   (2) Fixed-effects OLS                   AJRY Table 2, col 2
*   (3) 2SLS, savings rate t-2              AJRY Table 5, col 5
*   (4) + labor share t-1                   AJRY Table 5, col 7
*   (5) + savings rate t-3 as 2nd IV        AJRY Table 5, col 9
*   (6) 2SLS, trade-weighted income t-1     AJRY Table 6, col 5
*   (7) + trade-weighted democracy          AJRY Table 6, col 7
*
* Input:  data/Income-and-Democracy-Data-AER-adjustment-data.xlsx
* Output: output/tables/ajry_iv_checks_table.tex
* Run from the repository's main folder (main.do does this).
*==============================================================================

clear all
set more off

local datafile "data/Income-and-Democracy-Data-AER-adjustment-data.xlsx"

import excel "`datafile'", sheet("5 Year Panel") firstrow clear

tsset code_numeric year_numeric      // panel: country x 5-year period
sort code_numeric year_numeric
tab year, gen(yr)                    // year dummies    (time effects)
tab code, gen(cd)                    // country dummies (fixed effects)

* Time-series operators (one lag = one 5-year period):
*   L.x = x in t-1,  L2.x = x in t-2,  L(2/3).x = x in t-2 and t-3

*--- (1) Pooled OLS ------------------------------------------------------------
reg fhpolrigaug L.fhpolrigaug L.lrgdpch yr* if sample==1, cluster(code_numeric)
estadd scalar r2ols = e(r2)
estimates store c1

*--- (2) Fixed-effects OLS ----------------------------------------------------
reg fhpolrigaug L.fhpolrigaug L.lrgdpch yr* cd* if sample==1, cluster(code_numeric)
estadd scalar r2ols = e(r2)
estimates store c2

*--- (3) 2SLS, savings rate t-2, baseline -------------------------------------
* -small- = same small-sample correction as the authors' ivreg
ivregress 2sls fhpolrigaug L.fhpolrigaug yr* cd* (L.lrgdpch = L2.nsave) ///
    if sample==1, vce(cluster code_numeric) small
estimates store c3

* First stage
reg L.lrgdpch L2.nsave L.fhpolrigaug yr* cd* if e(sample), cluster(code_numeric)
test L2.nsave                        // instrument strength (F = t^2)
estadd scalar fs_F  = r(F)
estadd scalar fs_r2 = e(r2)
estimates store f3

*--- (4) 2SLS, savings rate t-2, + labor share t-1 ----------------------------
ivregress 2sls fhpolrigaug L.laborshare yr* cd* (L.lrgdpch = L2.nsave) ///
    if sample==1, vce(cluster code_numeric) small
estimates store c4

* First stage
reg L.lrgdpch L2.nsave L.laborshare yr* cd* if e(sample), cluster(code_numeric)
test L2.nsave
estadd scalar fs_F  = r(F)
estadd scalar fs_r2 = e(r2)
estimates store f4

*--- (5) 2SLS, savings rate t-2 and t-3 (over-identified) ---------------------
ivregress 2sls fhpolrigaug yr* cd* (L.lrgdpch = L(2/3).nsave) ///
    if sample==1, vce(cluster code_numeric) small
estimates store c5

* First stage
reg L.lrgdpch L(2/3).nsave yr* cd* if e(sample), cluster(code_numeric)
test L2.nsave L3.nsave               // joint strength of both instruments
estadd scalar fs_F  = r(F)
estadd scalar fs_r2 = e(r2)
estimates store f5

*--- (6) 2SLS, trade-weighted world income t-1, baseline ----------------------
ivregress 2sls fhpolrigaug L.fhpolrigaug yr* cd* (L.lrgdpch = L.worldincome) ///
    if sample==1, vce(cluster code_numeric) small
estimates store c6

* First stage
reg L.lrgdpch L.worldincome L.fhpolrigaug yr* cd* if e(sample), cluster(code_numeric)
test L.worldincome
estadd scalar fs_F  = r(F)
estadd scalar fs_r2 = e(r2)
estimates store f6

*--- (7) 2SLS, trade-weighted world income t-1, + trade-weighted democracy ----
ivregress 2sls fhpolrigaug worlddemocracy yr* cd* (L.lrgdpch = L.worldincome) ///
    if sample==1, vce(cluster code_numeric) small
estimates store c7

* First stage
reg L.lrgdpch L.worldincome worlddemocracy yr* cd* if e(sample), cluster(code_numeric)
test L.worldincome
estadd scalar fs_F  = r(F)
estadd scalar fs_r2 = e(r2)
estimates store f7

*--- Empty placeholders: columns 1-2 have no first stage ----------------------
* (a constant-only regression; its _cons is not displayed)
quietly reg fhpolrigaug
estimates store blank1
estimates store blank2


*==============================================================================
* TABLE
*==============================================================================

* Row labels (coefficient names keep the time-series operators)
local labels L.fhpolrigaug   "Democracy t-1"              ///
             L.lrgdpch       "Log GDP per capita t-1"     ///
             L.laborshare    "Labor share t-1"            ///
             worlddemocracy  "Trade-weighted democracy"   ///
             L2.nsave        "Savings rate t-2"           ///
             L3.nsave        "Savings rate t-3"           ///
             L.worldincome   "Trade-weighted log GDP t-1"

local coefsA L.fhpolrigaug L.lrgdpch L.laborshare worlddemocracy
local coefsB L.fhpolrigaug L.laborshare worlddemocracy L2.nsave L3.nsave L.worldincome

*--- Screen version: two panels ------------------------------------------------
esttab c1 c2 c3 c4 c5 c6 c7, ///
    title("Panel A - second stage / OLS (dependent variable: democracy)") ///
    keep(`coefsA') order(`coefsA') coeflabels(`labels') ///
    b(3) se(3) nostar nogaps ///
    mtitles("Pooled" "FE" "Baseline" "+ Labor" "+ Sav t-3" "Baseline" "+ W.dem") ///
    stats(N N_clust r2ols, fmt(0 0 2) ///
          labels("Observations" "Countries" "R-squared"))

esttab blank1 blank2 f3 f4 f5 f6 f7, ///
    title("Panel B - first stage (dependent variable: log GDP per capita t-1)") ///
    keep(`coefsB') order(`coefsB') coeflabels(`labels') ///
    b(3) se(3) nostar nogaps nomtitles ///
    stats(fs_F fs_r2, fmt(2 2) ///
          labels("First-stage F-statistic" "R-squared in first stage"))

*--- LaTeX version: Panel A writes the file, Panel B is appended -------------
* Sized for 16 cm text width with \footnotesize and \tabcolsep = 3pt.
local texfile "output/tables/ajry_iv_checks_table.tex"
local colspec ">{\raggedright\arraybackslash}p{4.0cm}*{7}{>{\centering\arraybackslash}p{1.45cm}}"
local colhead "\multicolumn{1}{>{\centering\arraybackslash}p{1.45cm}}{"

* Panel A
esttab c1 c2 c3 c4 c5 c6 c7 using "`texfile'", replace ///
    keep(`coefsA') order(`coefsA') coeflabels(`labels') ///
    b(3) se(3) nostar nogaps booktabs ///
    prehead("\begin{tabular}{`colspec'}" "\toprule") ///
    mgroups("OLS" "2SLS: savings rate" "2SLS: world income", ///
            pattern(1 0 1 0 0 1 0) prefix(\multicolumn{@span}{c}{) suffix(}) ///
            span erepeat(\cmidrule(lr){@span})) ///
    mlabels("Pooled OLS" "FE OLS" "Baseline" "+ Labor share" "+ Savings rate t-3" ///
            "Baseline" "+ Trade-weighted democracy", prefix(`colhead') suffix(})) ///
    refcat(L.fhpolrigaug "\textit{Panel A -- second stage / OLS}", nolabel) ///
    stats(N N_clust r2ols, fmt(0 0 2) ///
          labels("Number of observations" ///
                 "Number of countries" "R-squared")) ///
    postfoot("\midrule")

* Panel B
esttab blank1 blank2 f3 f4 f5 f6 f7 using "`texfile'", append ///
    keep(`coefsB') order(`coefsB') coeflabels(`labels') ///
    b(3) se(3) nostar nogaps booktabs nomtitles nonumbers ///
    prehead("") posthead("") prefoot("") ///
    refcat(L.fhpolrigaug "\textit{Panel B -- first stage for log GDP per capita t-1}", nolabel) ///
    stats(fs_F fs_r2, fmt(2 2) ///
          labels("First-stage F-statistic" "R-squared in first stage")) ///
    postfoot("\bottomrule" "\end{tabular}")

display "Table saved to: `c(pwd)'/`texfile'"
