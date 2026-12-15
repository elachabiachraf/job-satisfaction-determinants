*==============================================================================
* Determinants of job satisfaction - multiple linear regression (OLS)
*
* Steps:
*   1. univariate analysis and recoding of sparse categories
*   2. bivariate analysis (mean job satisfaction by category)
*   3. three nested OLS models
*   4. diagnostics: VIF, omitted-variable check, Breusch-Pagan and White tests
*   5. heteroskedasticity-robust estimation
*
* Run from the repository root:  do stata/analysis.do
*==============================================================================

clear all
set more off

use "data/base_satisfaction.dta", clear

*------------------------------------------------------------------------------
* 1. Univariate analysis
*------------------------------------------------------------------------------
* Outcome: job satisfaction, 0-10, treated as continuous
summarize travsatisf, detail
histogram travsatisf, discrete percent

* A log transformation moves the distribution further from normality
* (skewness -2.5 vs -1.1), so the outcome is kept in levels
gen ln_travsatisf = ln(travsatisf)
summarize ln_travsatisf, detail

summarize loissatisf, detail
tab pression
tab promo, missing

* Health: very few "poor" and "very poor" answers -> merged
tab saneta
recode saneta (5 = 4), gen(saneta_bis)
label define lbl_sante 1 "Very good" 2 "Good" 3 "Fair" 4 "Poor or very poor", replace
label values saneta_bis lbl_sante

* Satisfaction with friends and with life: values 0-4 are rare -> merged
* into one "low satisfaction" category
recode relsatisfa (0/4 = 4), gen(rela)
recode viesatisf  (0/4 = 4), gen(viesat)
label variable rela   "Satisfaction with friends (0-4 merged)"
label variable viesat "Life satisfaction (0-4 merged)"

*------------------------------------------------------------------------------
* 2. Bivariate analysis: mean job satisfaction by category
*------------------------------------------------------------------------------
foreach v in pression promo saneta_bis loissatisf rela viesat {
    graph bar (mean) travsatisf, over(`v') ytitle("Mean job satisfaction") ///
        title("Job satisfaction by `v'") name(g_`v', replace)
}

*------------------------------------------------------------------------------
* 3. OLS models
*------------------------------------------------------------------------------
* (1) Variable of interest alone
regress travsatisf loissatisf
estimates store m1

* (2) Satisfaction variables
regress travsatisf loissatisf rela viesat
estimates store m2

* (3) Full model
regress travsatisf loissatisf pression promo saneta_bis rela viesat
estimates store m3

estimates table m1 m2 m3, b(%9.3f) se stats(N r2)

*------------------------------------------------------------------------------
* 4. Diagnostics
*------------------------------------------------------------------------------
estimates restore m3

* Multicollinearity
estat vif

* Why the leisure coefficient falls from model 1 to model 3:
* leisure satisfaction is correlated with the other satisfaction variables
regress loissatisf viesat rela

* Heteroskedasticity
estimates restore m3
estat hettest, rhs           // Breusch-Pagan
estat imtest, white          // White

*------------------------------------------------------------------------------
* 5. Robust standard errors (both tests reject homoskedasticity)
*------------------------------------------------------------------------------
regress travsatisf loissatisf pression promo saneta_bis rela viesat, vce(robust)
estimates store m3_robust

estimates table m3 m3_robust, b(%9.3f) se stats(N r2)
