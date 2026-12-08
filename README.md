# Extreme heat and kidney-related emergency department visits among people with disabilities

Analysis code for:

> Kim Y, An S, et al. Extreme heat and kidney-related emergency visits among people with disabilities. *International Journal of Epidemiology* (under review).

The code reproduces the study population, matching, time-stratified case-crossover analysis, distributed lag non-linear models and the main tables and figures. **No individual-level data are included.**

## Data availability

The study used the National Health Insurance Service (NHIS) customised database of Korea (approval NHIS-2026-06-1065). These data cannot be shared publicly under Korean law. Researchers can apply for access through the NHIS Data Analysis Center (https://nhiss.nhis.or.kr), subject to institutional approval and a data use agreement. All data processing was done inside the NHIS remote analysis environment.

At data extraction, the NHIS provided registered people with disabilities and a random sample of individuals without registered disabilities (1:1.5, stratified by sex and birth year). This sampling step was performed by the NHIS and is not part of this code; the code starts from the extracted tables.

Exposure data:

- **Temperature**: hourly 2 m air temperature from ERA5-Land (≈0.1° grid), accessed through Google Earth Engine, converted to °C, averaged to daily means and then spatially averaged within each of 247 districts (Si/Gun/Gu).
- **PM2.5**: daily 24-hour mean from a 1 km × 1 km machine learning-based ensemble prediction model, averaged within each district.

## Requirements

| Step | Software |
|---|---|
| Data extraction, matching, case-crossover structure | SAS 9.4 (SAS/STAT 14.2 or later for `PROC PSMATCH`), SAS Enterprise Guide 7.1 |
| Statistical analysis | R 4.0.3; packages `dplyr`, `lubridate`, `dlnm`, `survival`, `forestploter` |

## Repository structure

```
sas/
  00_config.sas                       library paths and study settings
  01_extract_ed_visits.sas            ED visits, June–September 2015–2024, linked to eligibility/disability data
  02_case_selection_matching_cco.sas  outcomes, first visits, exclusions, 1:1 matching, case-crossover structure
r/
  01_prepare_exposure.R               district temperature percentiles, lags, PM2.5, Table S2
  02_dlnm_case_crossover.R            DLNM + conditional logistic regression, Wald tests, FDR
  03_forest_plot.R                    forest plots (Figures 3–5, Figure S2)
```

Run the files in the order above. Set the paths at the top of `sas/00_config.sas` and each R script.

## Definitions

**Emergency department visits.** Claims with an emergency medical management fee code in the treatment details table (T30): AC101, AC103, AC105; VA100, VA200, VA210, VA220, VA300, VA310, VA320, VA400, VA500, VA510, VA520, VA800, VA810, VA820; or any code beginning with V1–V9.

**Outcomes** (principal ICD-10 diagnosis; first observed ED visit per individual during the study period):

| Outcome | ICD-10 | Label in code |
|---|---|---|
| Any kidney and urinary tract disease | N00–N39 | `N39` |
| Acute kidney injury | N17 | `AKI` |
| Urinary tract infection | N10, N30, N39.0 (stored as `N390`) | `UTI` |
| Urolithiasis | N20, N21, N23 | `URO` |

**Disability types** (primary registered disability, `MAIN_DSB_TYPE`):

| Group in code | Registered type |
|---|---|
| `physical` | 01 physical disability |
| `brain` | 02 brain lesion disorder |
| `vision_hear` | 03 visual, 04 hearing disability |
| `intellectual` | 06 intellectual disability |
| `mental` | 08 mental disability |
| `main` | any of the five types above |

Excluded: 05 language disability, 07 autism, 09–15 internal organ and other disabilities. Comparators are people without any registered disability.

**Exclusions.** Residents of Jeju (district codes 50110, 50130) and Ulleung (47940), and visits without a residential district code.

**Matching.** For each disability group, ED visit cases were matched 1:1 without replacement to cases among people without any registered disability (`PROC PSMATCH`, greedy nearest neighbour on the logit propensity score, caliper 0.2 SD, exact matching on sex, 10-year age group and COVID-19 period [2020–2022 vs other years]).

**Case-crossover design.** Control days are all days in the same year and month with the same day of the week as the case day (3–4 control days per case).

**Model.** Conditional logistic regression with a cross-basis for the district-specific temperature percentile (natural cubic spline with 4 df for exposure; strata over lag 0–2 for the lag dimension), adjusted for the lag 0–2 moving average of PM2.5. Effects are cumulative odds ratios for the 99th vs the 75th percentile.

**Between-group comparisons.** Wald tests compare PwD with matched comparators and males with females. For any kidney and urinary tract disease, P values are adjusted with the Benjamini–Hochberg false discovery rate separately for the five PwD-vs-comparator and the five male-vs-female (PwD) comparisons.

## Outputs

| File | Used for |
|---|---|
| `TableS1_matching_summary.csv` | Supplementary Table S1 |
| `TableS2_temperature_distribution.csv` | Supplementary Table S2 |
| `results_lag02_p99vs75.csv` | Figures 3–5, Supplementary Figure S2 |
| `wald_lag02_p99vs75.csv` | P values in Figures 3–5, Supplementary Table S4 |
| `results_*` from other settings | Supplementary Table S3 |

## Sensitivity analyses

Change the settings at the top of `r/02_dlnm_case_crossover.R` and rerun:

| Analysis | Setting |
|---|---|
| Main | `LAG_MAX <- 2`, `REF_PCT <- 75` |
| Lag 0–1 / lag 0–3 | `LAG_MAX <- 1` / `LAG_MAX <- 3` |
| Reference 50th / 90th percentile | `REF_PCT <- 50` / `REF_PCT <- 90` |

## License

MIT
