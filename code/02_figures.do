*==============================================================================
* 02_figures.do
* Produces Figures 1 and 2 of the report:
*   Figure 1 (report) = AJRY Figure 1: democracy and income in the 1990s
*   Figure 2 (report) = AJRY Figure 6: change in democracy and change in
*                       income, 1500-2000, conditional on historical factors
*
* Input:  data/Income-and-Democracy-Data-AER-adjustment-data.xlsx
* Output: output/figures/ajry_figure1.pdf/.png, ajry_figure6.pdf/.png
* Run from the repository's main folder (main.do does this).
*==============================================================================

local datafile "data/Income-and-Democracy-Data-AER-adjustment-data.xlsx"

*==============================================================================
* AJRY Figure 1 - Democracy and income in the 1990s
* Freedom House democracy vs log GDP per capita, country averages 1990-1999,
* with fitted OLS line
*==============================================================================
clear
import excel "`datafile'", sheet("F1") firstrow clear

label var fhpolrigaug "Freedom House measure of democracy (1990s average)"
label var lrgdpch     "Log GDP per capita, PPP (1990s average)"

*--- Fitted line reported in the figure notes ---------------------------------
reg fhpolrigaug lrgdpch, vce(robust)
local b  : display %5.3f _b[lrgdpch]
local se : display %5.3f _se[lrgdpch]
local r2 : display %4.2f e(r2)
local n  = e(N)

*--- Figure -------------------------------------------------------------------
twoway (scatter fhpolrigaug lrgdpch, msymbol(none) mlabel(code) ///
            mlabsize(tiny) mlabposition(0) mlabcolor(black))     ///
       (lfit fhpolrigaug lrgdpch, lcolor(black)),                ///
    ytitle("Freedom House measure of democracy")                 ///
    xtitle("Log GDP per capita, PPP")                            ///
    xscale(range(6 10.6)) xlabel(6(1)10)                         ///
    ylabel(0(0.25)1, angle(horizontal) format(%3.2f))            ///
    note("Fitted line: slope = `b' (robust SE = `se'), N = `n', R{superscript:2} = `r2'") ///
    legend(off) graphregion(color(white)) plotregion(color(white))

graph export "output/figures/ajry_figure1.pdf", replace
graph export "output/figures/ajry_figure1.png", replace width(2000)


*==============================================================================
* AJRY Figure 6 - Change in democracy and change in income, 1500-2000,
* conditional on historical factors (residual plot of AJRY Table 8A, col 4)
*==============================================================================
clear
import excel "`datafile'", sheet("500 Year Panel") firstrow clear

local hist consfirstaug indcent rel_muslim80 rel_protmg80 rel_catho80

*--- Step 1: full regression (AJRY Table 8A, col 4) ----------------------------
reg democ growth `hist' if world==1, vce(cluster madid)
gen byte fig6 = e(sample)
local b  : display %5.3f _b[growth]
local se : display %5.3f _se[growth]
local r2 : display %4.2f e(r2)
local n  = e(N)

*--- Step 2: purge democracy of the historical factors ------------------------
reg democ `hist' if fig6==1
predict democresid if fig6==1, residuals

*--- Step 3: purge income of the historical factors ---------------------------
reg growth `hist' if fig6==1
predict growthresid if fig6==1, residuals

* Check: slope of the residual regression equals the Step 1 coefficient
reg democresid growthresid if fig6==1

label var democresid  "Change in democracy, independent of historical factors"
label var growthresid "Change in log GDP per capita, independent of historical factors"

*--- Figure -------------------------------------------------------------------
twoway (scatter democresid growthresid if fig6==1, msymbol(none) mlabel(code) ///
            mlabsize(tiny) mlabposition(0) mlabcolor(black))                 ///
       (lfit democresid growthresid if fig6==1, lcolor(black)),              ///
    ytitle("Change in democracy" "independent of historical factors")        ///
    xtitle("Change in log GDP per capita" "independent of historical factors") ///
    note("Fitted line: slope = `b' (clustered SE = `se'), N = `n', R{superscript:2} = `r2'") ///
    legend(off) graphregion(color(white)) plotregion(color(white))

graph export "output/figures/ajry_figure6.pdf", replace
graph export "output/figures/ajry_figure6.png", replace width(2000)

display "Figures saved to: `c(pwd)'/output/figures"
