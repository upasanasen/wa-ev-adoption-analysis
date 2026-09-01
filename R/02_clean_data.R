# 02_clean_data.R
# Clean and prepare the EV population data for analysis.
#
# Cleaning decisions (documented for reproducibility):
#   1. Keep only vehicles registered in Washington State (a small number of
#      records belong to other states, e.g. military/out-of-state addresses).
#   2. Electric Range of 0 means "not yet researched" by DOL, NOT a true
#      zero-mile range. We recode 0 to NA so range statistics are honest.
#   3. Shorten the long CAFV eligibility labels for readable plots.
#   4. Standardize column names to snake_case.

library(readr)
library(dplyr)
library(tidyr)

raw <- read_csv(file.path("data", "electric_vehicle_population.csv"),
                show_col_types = FALSE)

ev <- raw |>
  rename(
    vin_prefix       = `VIN (1-10)`,
    county           = County,
    city             = City,
    state            = State,
    postal_code      = `Postal Code`,
    model_year       = `Model Year`,
    make             = Make,
    model            = Model,
    ev_type          = `Electric Vehicle Type`,
    cafv_eligibility = `Clean Alternative Fuel Vehicle (CAFV) Eligibility`,
    electric_range   = `Electric Range`,
    legislative_district = `Legislative District`,
    dol_vehicle_id   = `DOL Vehicle ID`,
    vehicle_location = `Vehicle Location`,
    electric_utility = `Electric Utility`,
    geoid_2020       = `2020 GEOID`
  ) |>
  filter(state == "WA") |>
  mutate(
    # 0 = range not researched by DOL -> treat as missing
    electric_range = na_if(electric_range, 0),
    ev_type_short = case_when(
      grepl("BEV",  ev_type) ~ "BEV",
      grepl("PHEV", ev_type) ~ "PHEV"
    ),
    cafv_short = case_when(
      grepl("Eligible",       cafv_eligibility) ~ "CAFV eligible",
      grepl("not been researched", cafv_eligibility) ~ "Not yet researched",
      grepl("low battery",    cafv_eligibility) ~ "Not eligible (low range)",
      TRUE ~ "Other"
    )
  )

dir.create("data", showWarnings = FALSE)
write_csv(ev, file.path("data", "ev_clean.csv"))

message("Cleaned dataset: ", nrow(ev), " WA registrations (",
        nrow(raw) - nrow(ev), " out-of-state rows removed)")
