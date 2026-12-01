# ============================================================
# STAT 5200 Final Project
# Cognitive function and dental-care utilization
# RAND HRS 2018, Wave 14
# ============================================================

# 1. Load packages ---------------------------------------------------------
install.packages(c("haven", "dplyr", "readr"))
library(haven)
library(dplyr)
library(readr)

# 2. File paths ------------------------------------------------------------

# Restricted HRS data are stored locally
# The original data are not uploaded to GitHub
hrs_file <- "/Users/yangchengfengyi/Desktop/HRS/randhrs1992_2022v1.dta"

# Create local folders
dir.create("data", showWarnings = FALSE)
dir.create("output", showWarnings = FALSE)

# Confirm that the HRS file exists
if (!file.exists(hrs_file)) {
  stop("HRS data file was not found. Check the hrs_file path.")
}

# 3. Select required variables --------------------------------------------

variables_needed <- c(
  "hhidpn",
  "r14iwstat",
  "r14agey_e",
  "r14cog27",
  "r14dentst",
  "r14wtresp",
  "ragender",
  "raracem",
  "rahispan",
  "raedyrs",
  "r14mstat",
  "r14shlt",
  "r14govmr",
  "r14govmd"
)

# Read only the variables required for this project
hrs_raw <- read_dta(
  hrs_file,
  col_select = all_of(variables_needed)
)

cat("RAND HRS full sample:", nrow(hrs_raw), "\n")

# 4. Record sample flow ----------------------------------------------------

sample_flow <- tibble(
  step = "RAND HRS full sample",
  n = nrow(hrs_raw)
)

# Keep respondents who completed a direct interview
analysis_sample <- hrs_raw %>%
  filter(as.numeric(r14iwstat) %in% c(1, 2))

sample_flow <- bind_rows(
  sample_flow,
  tibble(
    step = "Completed 2018 direct interview",
    n = nrow(analysis_sample)
  )
)

# Keep adults aged 50 or older
analysis_sample <- analysis_sample %>%
  filter(
    !is.na(r14agey_e),
    r14agey_e >= 50,
    r14agey_e <= 120
  )

sample_flow <- bind_rows(
  sample_flow,
  tibble(
    step = "Age 50 or older",
    n = nrow(analysis_sample)
  )
)

# Require a valid cognition score
analysis_sample <- analysis_sample %>%
  filter(!is.na(r14cog27))

sample_flow <- bind_rows(
  sample_flow,
  tibble(
    step = "Cognition score available",
    n = nrow(analysis_sample)
  )
)

# Require a valid dental-care outcome
analysis_sample <- analysis_sample %>%
  filter(!is.na(r14dentst))

sample_flow <- bind_rows(
  sample_flow,
  tibble(
    step = "Dental-care outcome available",
    n = nrow(analysis_sample)
  )
)

# Require a positive respondent weight
analysis_sample <- analysis_sample %>%
  filter(
    !is.na(r14wtresp),
    r14wtresp > 0
  )

sample_flow <- bind_rows(
  sample_flow,
  tibble(
    step = "Positive respondent weight",
    n = nrow(analysis_sample)
  )
)

# 5. Create analysis variables --------------------------------------------

analysis_sample <- analysis_sample %>%
  transmute(
    id = as.numeric(hhidpn),
    
    age = as.numeric(r14agey_e),
    
    cognition_score = as.numeric(r14cog27),
    
    # Coefficient will represent a five-point difference
    cognition_per5 = cognition_score / 5,
    
    dental_visit = as.numeric(r14dentst),
    
    female = case_when(
      as.numeric(ragender) == 1 ~ 0,
      as.numeric(ragender) == 2 ~ 1,
      TRUE ~ NA_real_
    ),
    
    race = as.numeric(raracem),
    hispanic = as.numeric(rahispan),
    education_years = as.numeric(raedyrs),
    marital_status = as.numeric(r14mstat),
    self_rated_health = as.numeric(r14shlt),
    medicare = as.numeric(r14govmr),
    medicaid = as.numeric(r14govmd),
    
    weight = as.numeric(r14wtresp)
  )

# 6. Data-quality checks ---------------------------------------------------

cat("\nSample flow:\n")
print(sample_flow)

cat("\nKey-variable summaries:\n")

print(
  summary(
    analysis_sample %>%
      select(
        age,
        cognition_score,
        cognition_per5,
        dental_visit,
        education_years,
        weight
      )
  )
)

cat("\nDental-visit frequency:\n")

print(
  table(
    analysis_sample$dental_visit,
    useNA = "ifany"
  )
)

unweighted_dental_rate <- mean(
  analysis_sample$dental_visit,
  na.rm = TRUE
)

weighted_dental_rate <- weighted.mean(
  analysis_sample$dental_visit,
  analysis_sample$weight,
  na.rm = TRUE
)

cat(
  "\nUnweighted dental-visit rate:",
  round(unweighted_dental_rate, 3),
  "\n"
)

cat(
  "Weighted dental-visit rate:",
  round(weighted_dental_rate, 3),
  "\n"
)

# Check expected ranges
stopifnot(
  all(
    analysis_sample$cognition_score >= 0 &
      analysis_sample$cognition_score <= 27
  )
)

stopifnot(
  all(
    analysis_sample$dental_visit %in% c(0, 1)
  )
)

# 7. Save local analysis data ---------------------------------------------

saveRDS(
  analysis_sample,
  "data/analysis_sample.rds"
)

# Nonconfidential sample-flow output
write_csv(
  sample_flow,
  "output/sample_flow.csv"
)

cat("\nAnalysis sample saved successfully.\n")
cat("Final sample size:", nrow(analysis_sample), "\n")