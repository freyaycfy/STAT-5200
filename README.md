# STAT 5200 Research Project
# Cognitive Function and Dental-Care Utilization Among Older Adults

## Project overview

This repository contains the code and nonconfidential outputs for a STAT 5200 final project examining the association between cognitive function and dental-care utilization among U.S. adults aged 50 years and older.

The primary research question is:

> Is cognitive function associated with dental-care utilization among adults aged 50 years and older?

The study uses the 2018 wave of the RAND Health and Retirement Study (RAND HRS 1992–2022, Version 1).

## Data

The analysis uses respondent-level data from the RAND Health and Retirement Study. The original data file is:

```text
randhrs1992_2022v1.dta
```

The RAND HRS data are not included in this GitHub repository because users must obtain the data directly from the authorized data provider and comply with the applicable data-use conditions.

Information about obtaining RAND HRS data is available from the Health and Retirement Study website:

https://hrs.isr.umich.edu/data-products/rand

The primary analysis uses the following 2018 variables:

- Cognitive function: `r14cog27`
- Dental-care utilization: `r14dentst`
- Respondent weight: `r14wtresp`
- Age: `r14agey_e`
- Sex: `ragender`
- Race: `raracem`
- Hispanic ethnicity: `rahispan`
- Education: `raedyrs`
- Marital status: `r14mstat`
- Self-rated health: `r14shlt`
- Medicare coverage: `r14govmr`
- Medicaid coverage: `r14govmd`

The final primary analysis sample contains 15,486 respondents. The fully adjusted complete-case model contains 15,121 respondents.

## Data-path setup

Before running the analysis, set the `HRS_DATA_PATH` environment variable to the local location of the RAND HRS `.dta` file.

For example, on macOS:

```r
Sys.setenv(
  HRS_DATA_PATH = "/local/path/to/randhrs1992_2022v1.dta"
)
```

Replace the example path with the actual location of the data file on the local computer.

The original data and locally generated analysis data are excluded from GitHub through `.gitignore`.

## Required R packages

The analysis uses the following R packages:

- `haven`
- `dplyr`
- `readr`
- `broom`
- `sandwich`
- `ggplot2`
- `scales`

If necessary, install them once before running the analysis:

```r
install.packages(
  c(
    "haven",
    "dplyr",
    "readr",
    "broom",
    "sandwich",
    "ggplot2",
    "scales"
  )
)
```

Package installation commands are not included in the analysis scripts.

## Repository structure

```text
STAT-5200/
├── README.md
├── .gitignore
├── hrs_project/
│   ├── analysis.R
│   ├── 02_descriptive_analysis.R
│   ├── 03_regression_analysis.R
│   ├── 04_figure.R
│   ├── 05_robustness.R
│   └── 06_final_table2.R
├── data/
│   └── analysis_sample.rds
└── output/
    ├── sample_flow.csv
    ├── table1_descriptive.csv
    ├── regression_results.csv
    ├── table2_regression_results.csv
    ├── figure_adjusted_probability.png
    ├── figure_adjusted_probability_data.csv
    └── robustness_results.csv
```

The `data/` directory is stored locally and is not tracked by GitHub.

## Reproduction instructions

Open the RStudio project from the root of the repository. After setting `HRS_DATA_PATH`, run the scripts in the following order:

```text
1. hrs_project/analysis.R
2. hrs_project/02_descriptive_analysis.R
3. hrs_project/03_regression_analysis.R
4. hrs_project/04_figure.R
5. hrs_project/05_robustness.R
6. hrs_project/06_final_table2.R
```

The first script constructs the analytic sample. The remaining scripts reproduce the descriptive statistics, regression models, figure, robustness analysis, and formatted regression table.

## Statistical analysis

The primary outcome is whether a respondent reported any dental-care utilization during the previous two years.

The principal exposure is the 27-point cognitive function score. Regression coefficients are scaled to represent a five-point difference in cognitive score.

The analysis includes:

1. Weighted descriptive statistics;
2. An unadjusted weighted linear probability model;
3. A demographic-adjusted weighted linear probability model;
4. A fully adjusted weighted linear probability model;
5. A fully adjusted logistic regression as a robustness analysis; and
6. A quadratic cognitive-score specification to assess potential nonlinearity.

HC1 heteroskedasticity-robust standard errors are used for the linear probability models.

## Main results

In the unadjusted linear probability model, each five-point higher cognitive score was associated with an 11.98-percentage-point higher probability of dental-care utilization.

After adjustment for age, age squared, sex, race, Hispanic ethnicity, education, marital status, self-rated health, Medicare, and Medicaid, each five-point higher cognitive score was associated with a 4.13-percentage-point higher probability of dental-care utilization (95% CI: 2.89, 5.36; p < 0.001).

The fully adjusted logistic regression produced a consistent result (OR = 1.24; 95% CI: 1.17, 1.33). The quadratic cognitive-score term was not statistically significant (p = 0.886), providing no evidence of substantial nonlinearity.

Because this is a cross-sectional observational analysis, the estimates should be interpreted as associations rather than causal effects.

## Reproducibility and confidentiality

Only analysis code and nonconfidential aggregate outputs are stored in this repository. Respondent-level HRS data and the locally created `analysis_sample.rds` file are not uploaded.

## Author

Chengfengyi (Freya) Yang
