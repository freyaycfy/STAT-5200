# ============================================================
# Robustness analysis: test nonlinear cognition association
# ============================================================

library(dplyr)
library(readr)
library(sandwich)

dat <- readRDS("data/analysis_sample.rds") %>%
  mutate(
    race = factor(race),
    marital_status = factor(marital_status),
    self_rated_health = factor(self_rated_health)
  )

quadratic_model <- lm(
  dental_visit ~ cognition_per5 +
    I(cognition_per5^2) +
    age + I(age^2) +
    female + race + hispanic +
    education_years +
    marital_status +
    self_rated_health +
    medicare + medicaid,
  data = dat,
  weights = weight
)

quadratic_vcov <- vcovHC(
  quadratic_model,
  type = "HC1"
)

term_name <- "I(cognition_per5^2)"

quadratic_beta <- coef(
  quadratic_model
)[term_name]

quadratic_se <- sqrt(
  diag(quadratic_vcov)
)[term_name]

quadratic_t <- quadratic_beta / quadratic_se

quadratic_p <- 2 * pt(
  abs(quadratic_t),
  df = df.residual(quadratic_model),
  lower.tail = FALSE
)

robustness_result <- tibble(
  analysis = "Quadratic cognition term",
  estimate = as.numeric(quadratic_beta),
  robust_standard_error = as.numeric(quadratic_se),
  p_value = as.numeric(quadratic_p),
  n = nobs(quadratic_model)
)

print(robustness_result)

write_csv(
  robustness_result,
  "output/robustness_results.csv"
)

cat("\nRobustness analysis completed successfully.\n")