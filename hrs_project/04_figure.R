install.packages("ggplot2")
# ============================================================
# Figure: adjusted probability of dental-care utilization
# ============================================================

library(dplyr)
library(readr)
library(ggplot2)
library(sandwich)

# 1. Read data ------------------------------------------------

dat <- readRDS("data/analysis_sample.rds") %>%
  mutate(
    race = factor(race),
    marital_status = factor(marital_status),
    self_rated_health = factor(self_rated_health)
  )

# 2. Define the fully adjusted model --------------------------

model_formula <- dental_visit ~ cognition_per5 +
  age + I(age^2) +
  female + race + hispanic +
  education_years +
  marital_status +
  self_rated_health +
  medicare + medicaid

# Keep the same complete-case sample used in Model 3
required_variables <- c(
  all.vars(model_formula),
  "weight"
)

complete_dat <- dat %>%
  filter(
    complete.cases(
      across(all_of(required_variables))
    )
  )

stopifnot(nrow(complete_dat) == 15121)

# Re-estimate fully adjusted LPM
lpm_full <- lm(
  model_formula,
  data = complete_dat,
  weights = weight
)

robust_vcov <- vcovHC(
  lpm_full,
  type = "HC1"
)

# 3. Calculate adjusted predictions ---------------------------

cognition_values <- seq(
  from = 0,
  to = 27,
  by = 1
)

prediction_list <- lapply(
  cognition_values,
  function(score) {
    
    prediction_dat <- complete_dat
    prediction_dat$cognition_per5 <- score / 5
    
    design_matrix <- model.matrix(
      delete.response(terms(lpm_full)),
      data = prediction_dat
    )
    
    # Survey-weighted average covariate pattern
    average_design <- colSums(
      design_matrix * prediction_dat$weight
    ) / sum(prediction_dat$weight)
    
    predicted_probability <- sum(
      average_design * coef(lpm_full)
    )
    
    predicted_se <- sqrt(
      drop(
        t(average_design) %*%
          robust_vcov %*%
          average_design
      )
    )
    
    tibble(
      cognition_score = score,
      predicted_probability = predicted_probability,
      conf_low = predicted_probability - 1.96 * predicted_se,
      conf_high = predicted_probability + 1.96 * predicted_se
    )
  }
)

figure_data <- bind_rows(prediction_list) %>%
  mutate(
    conf_low = pmax(conf_low, 0),
    conf_high = pmin(conf_high, 1)
  )

print(figure_data)

# Save the numerical data underlying the figure
write_csv(
  figure_data,
  "output/figure_adjusted_probability_data.csv"
)

# 4. Create figure --------------------------------------------

main_figure <- ggplot(
  figure_data,
  aes(
    x = cognition_score,
    y = predicted_probability
  )
) +
  geom_ribbon(
    aes(
      ymin = conf_low,
      ymax = conf_high
    ),
    fill = "#4C78A8",
    alpha = 0.20
  ) +
  geom_line(
    color = "#1F4E79",
    linewidth = 1.2
  ) +
  geom_point(
    color = "#1F4E79",
    size = 1.8
  ) +
  scale_x_continuous(
    breaks = seq(0, 27, by = 3),
    limits = c(0, 27)
  ) +
  scale_y_continuous(
    labels = scales::label_percent(accuracy = 1),
    limits = c(0, 1)
  ) +
  labs(
    title = "Adjusted Probability of Dental-Care Utilization",
    subtitle = "RAND HRS 2018 respondents aged 50 years and older",
    x = "Cognitive function score (0–27)",
    y = "Adjusted probability of dental visit",
    caption = paste(
      "Predictions from the fully adjusted weighted linear",
      "probability model; shaded area represents 95% confidence intervals."
    )
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold"),
    panel.grid.minor = element_blank(),
    plot.caption = element_text(
      size = 9,
      hjust = 0
    )
  )

print(main_figure)

# 5. Save figure ----------------------------------------------

ggsave(
  filename = "output/figure_adjusted_probability.png",
  plot = main_figure,
  width = 8,
  height = 5.5,
  dpi = 300
)

cat("\nFigure created successfully.\n")
cat("Analysis sample:", nrow(complete_dat), "\n")
cat("Figure saved to output/figure_adjusted_probability.png\n")