# 03_eda_visualizations.R
# Exploratory analysis of Washington State's EV fleet, framed around
# energy & transportation policy questions:
#   - How fast is EV adoption growing, and is it shifting from PHEV to BEV?
#   - Are batteries getting better (electric range by model year)?
#   - Which counties and which electric utilities carry the load?
#   - How much of the fleet qualifies for Clean Alternative Fuel Vehicle
#     (CAFV) incentives?

library(readr)
library(dplyr)
library(tidyr)
library(forcats)
library(ggplot2)
library(scales)

ev <- read_csv(file.path("data", "ev_clean.csv"), show_col_types = FALSE)

dir.create("figures", showWarnings = FALSE)

# Model years at the edge of the snapshot are incomplete (registrations for
# the newest model years are still arriving). Flag them rather than drop them.
max_complete_year <- max(ev$model_year) - 2

# Shared look ---------------------------------------------------------------
theme_ev <- theme_minimal(base_size = 13) +
  theme(
    plot.title = element_text(face = "bold", size = 15),
    plot.subtitle = element_text(color = "grey35"),
    plot.caption = element_text(color = "grey50", size = 9),
    legend.position = "top",
    panel.grid.minor = element_blank()
  )

pal_type <- c(BEV = "#1b7837", PHEV = "#7fbf7b")
src <- "Source: WA Dept. of Licensing, Electric Vehicle Population Data (data.wa.gov)"

save_fig <- function(name, plot, w = 9, h = 5.5) {
  ggsave(file.path("figures", name), plot, width = w, height = h, dpi = 150)
}

# 1. Adoption curve: registrations by model year, BEV vs PHEV ---------------
p1 <- ev |>
  filter(model_year >= 2011) |>
  count(model_year, ev_type_short) |>
  ggplot(aes(model_year, n, fill = ev_type_short)) +
  geom_col() +
  geom_vline(xintercept = max_complete_year + 0.5, linetype = "dashed",
             color = "grey40") +
  annotate("text", x = max_complete_year + 0.6, y = Inf, hjust = 0, vjust = 1.5,
           label = "partial\nmodel years", size = 3, color = "grey40") +
  scale_fill_manual(values = pal_type, name = NULL) +
  scale_y_continuous(labels = label_comma()) +
  scale_x_continuous(breaks = seq(2011, max(ev$model_year), 2)) +
  labs(
    title = "Washington's EV fleet has grown exponentially",
    subtitle = "Registered vehicles by model year and type",
    x = "Model year", y = "Registered vehicles", caption = src
  ) +
  theme_ev
save_fig("01_adoption_by_model_year.png", p1)

# 2. BEV share of registrations by model year -------------------------------
p2 <- ev |>
  filter(model_year >= 2011, model_year <= max_complete_year) |>
  count(model_year, ev_type_short) |>
  group_by(model_year) |>
  mutate(share = n / sum(n)) |>
  filter(ev_type_short == "BEV") |>
  ggplot(aes(model_year, share)) +
  geom_line(color = "#1b7837", linewidth = 1.2) +
  geom_point(color = "#1b7837", size = 2.5) +
  scale_y_continuous(labels = label_percent(), limits = c(0, 1)) +
  scale_x_continuous(breaks = seq(2011, max_complete_year, 2)) +
  labs(
    title = "Fully electric vehicles are winning out over plug-in hybrids",
    subtitle = paste0("BEV share of EV registrations by model year (complete years only, through ",
                      max_complete_year, ")"),
    x = "Model year", y = "BEV share of registrations", caption = src
  ) +
  theme_ev
save_fig("02_bev_share_trend.png", p2)

# 3. Top manufacturers ------------------------------------------------------
p3 <- ev |>
  count(make, ev_type_short) |>
  group_by(make) |>
  mutate(total = sum(n)) |>
  ungroup() |>
  filter(total >= sort(unique(total), decreasing = TRUE)[10]) |>
  ggplot(aes(n, fct_reorder(make, total), fill = ev_type_short)) +
  geom_col() +
  scale_fill_manual(values = pal_type, name = NULL) +
  scale_x_continuous(labels = label_comma()) +
  labs(
    title = "Tesla dominates Washington's EV fleet",
    subtitle = "Top 10 manufacturers by registered vehicles",
    x = "Registered vehicles", y = NULL, caption = src
  ) +
  theme_ev
save_fig("03_top_manufacturers.png", p3)

# 4. Geographic concentration: top counties ---------------------------------
p4 <- ev |>
  count(county) |>
  slice_max(n, n = 10) |>
  mutate(share = n / nrow(ev)) |>
  ggplot(aes(n, fct_reorder(county, n))) +
  geom_col(fill = "#2166ac") +
  geom_text(aes(label = label_percent(accuracy = 0.1)(share)),
            hjust = -0.1, size = 3.2, color = "grey30") +
  scale_x_continuous(labels = label_comma(),
                     expand = expansion(mult = c(0, 0.12))) +
  labs(
    title = "EV adoption is heavily concentrated in the Puget Sound region",
    subtitle = "Top 10 counties by registered EVs (labels = share of state fleet)",
    x = "Registered vehicles", y = NULL, caption = src
  ) +
  theme_ev
save_fig("04_top_counties.png", p4)

# 5. CAFV incentive eligibility ---------------------------------------------
p5 <- ev |>
  count(cafv_short) |>
  mutate(share = n / sum(n)) |>
  ggplot(aes(n, fct_reorder(cafv_short, n), fill = cafv_short)) +
  geom_col(show.legend = FALSE) +
  geom_text(aes(label = label_percent(accuracy = 1)(share)),
            hjust = -0.1, size = 3.5, color = "grey30") +
  scale_fill_manual(values = c("CAFV eligible" = "#1b7837",
                               "Not yet researched" = "grey60",
                               "Not eligible (low range)" = "#b2182b")) +
  scale_x_continuous(labels = label_comma(),
                     expand = expansion(mult = c(0, 0.12))) +
  labs(
    title = "Most of the fleet hasn't been assessed for clean-fuel incentives",
    subtitle = "Clean Alternative Fuel Vehicle (CAFV) eligibility status",
    x = "Registered vehicles", y = NULL,
    caption = paste0(src,
      "\n'Not yet researched' = DOL has not verified the battery range for these models.")
  ) +
  theme_ev
save_fig("05_cafv_eligibility.png", p5)

# 6. Battery improvement: median BEV range by model year --------------------
p6 <- ev |>
  filter(ev_type_short == "BEV", !is.na(electric_range),
         model_year >= 2011, model_year <= 2021) |>
  group_by(model_year) |>
  summarise(median_range = median(electric_range), n = n(), .groups = "drop") |>
  # DOL stopped researching ranges for most vehicles after ~2020, so recent
  # model years have tiny, unrepresentative samples -- require n >= 100
  filter(n >= 100) |>
  ggplot(aes(model_year, median_range)) +
  geom_line(color = "#1b7837", linewidth = 1.2) +
  geom_point(aes(size = n), color = "#1b7837", alpha = 0.7) +
  scale_size_continuous(labels = label_comma(), name = "Vehicles with\nverified range") +
  scale_x_continuous(breaks = seq(2011, 2021, 2)) +
  labs(
    title = "BEV ranges roughly tripled in a decade",
    subtitle = "Median EPA electric range of BEVs, model years 2011–2021 (≥100 verified ranges per year)",
    x = "Model year", y = "Median electric range (miles)",
    caption = paste0(src, "\nDOL stopped verifying ranges for most post-2020 vehicles,",
                     " so recent model years are excluded.")
  ) +
  theme_ev
save_fig("06_bev_range_trend.png", p6)

# 7. Range distribution: BEV vs PHEV ----------------------------------------
p7 <- ev |>
  filter(!is.na(electric_range)) |>
  ggplot(aes(electric_range, fill = ev_type_short)) +
  geom_histogram(binwidth = 15, boundary = 0, alpha = 0.85, position = "identity") +
  scale_fill_manual(values = pal_type, name = NULL) +
  scale_y_continuous(labels = label_comma()) +
  labs(
    title = "PHEVs cluster under 50 miles; BEVs spread far beyond 200",
    subtitle = "Distribution of verified electric range by vehicle type",
    x = "Electric range (miles)", y = "Vehicles", caption = src
  ) +
  theme_ev
save_fig("07_range_distribution.png", p7)

# 8. Grid impact: utilities serving the most EVs ----------------------------
p8 <- ev |>
  filter(!is.na(electric_utility)) |>
  # a vehicle can map to multiple utilities separated by "|"
  separate_rows(electric_utility, sep = "\\|") |>
  mutate(electric_utility = trimws(electric_utility)) |>
  filter(electric_utility != "") |>
  count(electric_utility) |>
  slice_max(n, n = 10) |>
  ggplot(aes(n, fct_reorder(electric_utility, n))) +
  geom_col(fill = "#762a83") +
  scale_x_continuous(labels = label_comma()) +
  labs(
    title = "A handful of utilities serve most of Washington's EV load",
    subtitle = "Top 10 electric utilities by EVs in their service territory",
    x = "Registered EVs in service territory", y = NULL,
    caption = paste0(src, "\nVehicles mapped to overlapping territories are counted for each utility.")
  ) +
  theme_ev
save_fig("08_top_utilities.png", p8, w = 10)

# Summary stats used in the README ------------------------------------------
summary_stats <- tibble(
  metric = c(
    "Total WA registrations",
    "BEV share of fleet",
    "Tesla share of fleet",
    "King County share",
    "CAFV eligible share",
    "Range not yet researched share",
    "Median verified BEV range (miles)",
    paste0("BEV share of MY", max_complete_year, " registrations")
  ),
  value = c(
    nrow(ev),
    round(mean(ev$ev_type_short == "BEV"), 3),
    round(mean(ev$make == "TESLA"), 3),
    round(mean(ev$county == "King"), 3),
    round(mean(ev$cafv_short == "CAFV eligible"), 3),
    round(mean(is.na(ev$electric_range)), 3),
    median(ev$electric_range[ev$ev_type_short == "BEV"], na.rm = TRUE),
    round(with(filter(ev, model_year == max_complete_year),
               mean(ev_type_short == "BEV")), 3)
  )
)
write_csv(summary_stats, file.path("figures", "summary_stats.csv"))
print(summary_stats, n = Inf)

message("All figures written to figures/")
