# Determinants of job satisfaction

*Déterminants de la satisfaction au travail*: what makes people satisfied with their job? A multiple linear regression on French survey data, in Stata.

**Stack:** Stata
**Methods:** descriptive and bivariate analysis, OLS, omitted-variable bias, VIF, Breusch-Pagan and White heteroskedasticity tests

## Question

To what extent are people who are satisfied with their leisure also satisfied with their job? Which kinds of workers are the most satisfied?

The answer matters for HR teams: satisfied employees are more engaged and stay longer.

## Data

- **Sample:** a survey extract of 5,013 individuals provided for the course.
- **Outcome:** 2,535 people answered the job-satisfaction question (people in work); 2,237 have no missing value in the final model.
- **Recoding:**
  - the rare "poor" and "very poor" health answers are merged;
  - satisfaction scores from 0 to 4 for friends and for life are merged into one "low satisfaction" category.

Job satisfaction is scored from 0 to 10. The mean is 7.2 and the median 8. The distribution is skewed to the left, but a log transformation makes it worse, so the variable is kept in levels.

## Model

```
travsatisf = β0 + β1·leisure satisfaction + β2·work pressure + β3·no promotion prospects
           + β4·health + β5·satisfaction with friends + β6·life satisfaction + ε
```

## Results (OLS, N = 2,237)

| Variable | Coefficient | t | p-value |
|---|---|---|---|
| Satisfaction with leisure (+1 point) | 0.052 | 2.82 | 0.005 |
| Less frequent pressure at work (+1 category) | **0.457** | 14.08 | < 0.001 |
| No promotion prospects | **−0.440** | −6.59 | < 0.001 |
| Worse health (+1 category) | −0.158 | −3.55 | < 0.001 |
| Satisfaction with friends (+1 point) | 0.108 | 4.34 | < 0.001 |
| Life satisfaction (+1 point) | **0.371** | 12.73 | < 0.001 |
| Constant | 2.887 | 9.67 | < 0.001 |

R² = 0.284 · F(6, 2230) = 147.4

**What drives job satisfaction:**
- **Work pressure:** each step down in how often people work under pressure adds almost half a point.
- **Promotion prospects:** having none costs 0.44 points.
- **Life satisfaction:** it is strongly linked to job satisfaction.
- **Health:** worse health lowers satisfaction.

**Leisure, the variable of interest:**
- **Alone:** it has a sizeable coefficient (0.272).
- **With controls:** the coefficient falls to 0.052.
- **Why:** leisure satisfaction is strongly correlated with life satisfaction and with satisfaction with friends. Without those controls, its coefficient picked up their effect. This is omitted-variable bias.

## Diagnostics

| Test | Result | Conclusion |
|---|---|---|
| VIF | all close to 1 | no multicollinearity |
| Breusch-Pagan | χ² = 172.89 | heteroskedasticity |
| White | χ²(26) = 264.69, p < 0.001 | heteroskedasticity confirmed |

- **Heteroskedasticity:** the standard errors above assume constant variance, which both tests reject. The do-file therefore re-estimates the model with robust standard errors. The coefficients do not change; only the standard errors and t-statistics do.
- **Endogeneity:** unobserved factors such as management quality probably affect both pressure and satisfaction, so the pressure coefficient should be read as an association, not a causal effect.

## Run it

```stata
* from the repository root, with the data in data/ (see data/README.md)
do stata/analysis.do
```

[`stata/analysis.do`](stata/analysis.do) runs the full workflow:
1. univariate and bivariate analysis;
2. recoding;
3. the three nested models;
4. VIF and the omitted-variable check;
5. the Breusch-Pagan and White tests;
6. the robust re-estimation.

The results above come from the original Stata output of the project.

---
Achraf El Achabi · Econometrics project, CY Cergy Paris Université · [LinkedIn](https://www.linkedin.com/in/achraf-el-achabi-a1bb6a311/)
