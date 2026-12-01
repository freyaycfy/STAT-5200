# ============================================================
# Table 1: Weighted descriptive statistics
# ============================================================

library(dplyr)
library(readr)

# 1. Read processed analysis sample ---------------------------------------

analysis_sample <- readRDS(
  "data/analysis_sample.rds"
)

# 2. Construct descriptive variables -------------------------------------

analysis_sample <- analysis_sample %>%
  mutate(
    married_partnered = case_when(
      marital_status %in% c(1, 2, 3) ~ 1,
      marital_status %in% c(4, 5, 6, 7, 8) ~ 0,
      TRUE ~ NA_real_
    ),
    
    fair_poor_health = case_when(
      self_rated_health %in% c(4, 5) ~ 1,
      self_rated_health %in% c(1, 2, 3) ~ 0,
      TRUE ~ NA_real_
    ),
    
    white = case_when(
      race == 1 ~ 1,
      race %in% c(2, 3) ~ 0,
      TRUE ~ NA_real_
    ),
    
    black = case_when(
      race == 2 ~ 1,
      race %in% c(1, 3) ~ 0,
      TRUE ~ NA_real_
    ),
    
    other_race = case_when(
      race == 3 ~ 1,
      race %in% c(1, 2) ~ 0,
      TRUE ~ NA_real_
    )
  )

# 3. Weighted summary functions -------------------------------------------

weighted_mean_safe <- function(x, w) {
  
  valid <- !is.na(x) & !is.na(w) & w > 0
  
  if (sum(valid) == 0) {
    return(NA_real_)
  }
  
  weighted.mean(
    x[valid],
    w[valid]
  )
}

weighted_sd_safe <- function(x, w) {
  
  valid <- !is.na(x) & !is.na(w) & w > 0
  
  if (sum(valid) <= 1) {
    return(NA_real_)
  }
  
  x_valid <- x[valid]
  w_valid <- w[valid]
  
  weighted_mean <- weighted.mean(
    x_valid,
    w_valid
  )
  
  sqrt(
    sum(
      w_valid * (x_valid - weighted_mean)^2
    ) /
      sum(w_valid)
  )
}

format_continuous <- function(x, w) {
  
  mean_value <- weighted_mean_safe(x, w)
  sd_value <- weighted_sd_safe(x, w)
  
  sprintf(
    "%.1f (%.1f)",
    mean_value,
    sd_value
  )
}

format_percentage <- function(x, w) {
  
  proportion <- weighted_mean_safe(x, w)
  
  sprintf(
    "%.1f%%",
    proportion * 100
  )
}

# 4. Function to create one table column ----------------------------------

create_table_column <- function(data, column_name) {
  
  tibble(
    characteristic = c(
      "Unweighted N",
      "Age, mean (SD)",
      "Cognitive score, mean (SD)",
      "Education years, mean (SD)",
      "Female",
      "White",
      "Black",
      "Other race",
      "Hispanic",
      "Married or partnered",
      "Fair or poor self-rated health",
      "Medicare",
      "Medicaid"
    ),
    
    value = c(
      format(nrow(data), big.mark = ","),
      
      format_continuous(
        data$age,
        data$weight
      ),
      
      format_continuous(
        data$cognition_score,
        data$weight
      ),
      
      format_continuous(
        data$education_years,
        data$weight
      ),
      
      format_percentage(
        data$female,
        data$weight
      ),
      
      format_percentage(
        data$white,
        data$weight
      ),
      
      format_percentage(
        data$black,
        data$weight
      ),
      
      format_percentage(
        data$other_race,
        data$weight
      ),
      
      format_percentage(
        data$hispanic,
        data$weight
      ),
      
      format_percentage(
        data$married_partnered,
        data$weight
      ),
      
      format_percentage(
        data$fair_poor_health,
        data$weight
      ),
      
      format_percentage(
        data$medicare,
        data$weight
      ),
      
      format_percentage(
        data$medicaid,
        data$weight
      )
    )
  ) %>%
    rename(
      !!column_name := value
    )
}

# 5. Create Table 1 --------------------------------------------------------

table1_total <- create_table_column(
  analysis_sample,
  "Total"
)

table1_no_dental <- create_table_column(
  analysis_sample %>%
    filter(dental_visit == 0),
  "No dental visit"
)

table1_dental <- create_table_column(
  analysis_sample %>%
    filter(dental_visit == 1),
  "Dental visit"
)

table1 <- table1_total %>%
  left_join(
    table1_no_dental,
    by = "characteristic"
  ) %>%
  left_join(
    table1_dental,
    by = "characteristic"
  )

# 6. Display and export ----------------------------------------------------

print(
  table1,
  n = Inf
)

write_csv(
  table1,
  "output/table1_descriptive.csv"
)

cat(
  "\nTable 1 saved to output/table1_descriptive.csv\n"
)