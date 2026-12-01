install.packages(c("dplyr", "readr", "broom", "sandwich"))
# ============================================================
# Core regression analysis
# Outcome: dental visit during the previous two years
# Exposure: cognitive score, measured in 5-point increments
# ============================================================

library(dplyr)
library(readr)
library(broom)
library(sandwich)

# 1. Read analysis sample ------------------------------------

dat <- readRDS("data/analysis_sample.rds")

stopifnot(nrow(dat) == 15486)

# Convert categorical covariates to factors
dat <- dat %>%
  mutate(
    race = factor(race),
    marital_status = factor(marital_status),
    self_rated_health = factor(self_rated_health)
  )

# 2. Linear probability models -------------------------------

# Model 1: unadjusted
lpm_1 <- lm(
  dental_visit ~ cognition_per5,
  data = dat,
  weights = weight
)

# Model 2: adjust for demographic characteristics
lpm_2 <- lm(
  dental_visit ~ cognition_per5 +
    age + I(age^2) +
    female + race + hispanic,
  data = dat,
  weights = weight
)

# Model 3: fully adjusted
lpm_3 <- lm(
  dental_visit ~ cognition_per5 +
    age + I(age^2) +
    female + race + hispanic +
    education_years +
    marital_status +
    self_rated_health +
    medicare + medicaid,
  data = dat,
  weights = weight
)

# 3. Function to extract robust LPM result --------------------

extract_lpm <- function(fitted_model, model_name) {
  
  # HC1 robust variance-covariance matrix
  robust_vcov <- vcovHC(fitted_model, type = "HC1")
  
  # Coefficient and robust standard error
  beta <- coef(fitted_model)["cognition_per5"]
  robust_se <- sqrt(
    diag(robust_vcov)
  )["cognition_per5"]
  
  # Confidence interval and p-value
  degrees_freedom <- df.residual(fitted_model)
  critical_value <- qt(0.975, df = degrees_freedom)
  
  conf_low_value <- beta - critical_value * robust_se
  conf_high_value <- beta + critical_value * robust_se
  
  test_statistic <- beta / robust_se
  p_value_result <- 2 * pt(
    abs(test_statistic),
    df = degrees_freedom,
    lower.tail = FALSE
  )
  
  tibble(
    model = model_name,
    estimate_type = "Percentage-point difference",
    estimate = as.numeric(beta) * 100,
    standard_error = as.numeric(robust_se) * 100,
    conf_low = as.numeric(conf_low_value) * 100,
    conf_high = as.numeric(conf_high_value) * 100,
    p_value = as.numeric(p_value_result),
    n = nobs(fitted_model)
  )
}

lpm_results <- bind_rows(
  extract_lpm(lpm_1, "Model 1: Unadjusted"),
  extract_lpm(lpm_2, "Model 2: Demographic adjustment"),
  extract_lpm(lpm_3, "Model 3: Fully adjusted")
)

# 4. Logistic regression robustness analysis -----------------

# Normalize survey weights to avoid numerical convergence problems
dat <- dat %>%
  mutate(
    weight_normalized = weight / mean(weight, na.rm = TRUE)
  )

logit_model <- glm(
  dental_visit ~ cognition_per5 +
    age + I(age^2) +
    female + race + hispanic +
    education_years +
    marital_status +
    self_rated_health +
    medicare + medicaid,
  data = dat,
  weights = weight_normalized,
  family = quasibinomial(link = "logit")
)

# HC1 robust standard error
logit_vcov <- vcovHC(logit_model, type = "HC1")

logit_beta <- coef(logit_model)["cognition_per5"]

logit_se <- sqrt(
  diag(logit_vcov)
)["cognition_per5"]

logit_z <- logit_beta / logit_se

logit_p <- 2 * pnorm(
  abs(logit_z),
  lower.tail = FALSE
)

logit_result <- tibble(
  model = "Logistic regression: Fully adjusted",
  estimate_type = "Odds ratio",
  estimate = exp(logit_beta),
  standard_error = logit_se,
  conf_low = exp(logit_beta - 1.96 * logit_se),
  conf_high = exp(logit_beta + 1.96 * logit_se),
  p_value = logit_p,
  n = nobs(logit_model)
)

# 5. Combine and save results ---------------------------------

regression_results <- bind_rows(
  lpm_results,
  logit_result
) %>%
  mutate(
    across(
      c(estimate, standard_error, conf_low, conf_high),
      ~ round(.x, 3)
    ),
    p_value = case_when(
      p_value < 0.001 ~ "<0.001",
      TRUE ~ format(round(p_value, 3), nsmall = 3)
    )
  )

print(regression_results)

write_csv(
  regression_results,
  "output/regression_results.csv"
)

cat("\nRegression analysis completed successfully.\n")
cat("Results saved to output/regression_results.csv\n")