# TESLA — Transport Electrification, Share, Load & Adoption Analysis

An exploratory analysis of Washington State's electric vehicle fleet, built in **R** with the tidyverse, using the [Electric Vehicle Population Data](https://catalog.data.gov/dataset/electric-vehicle-population-data) published by the WA Department of Licensing (DOL).

The analysis looks at EV adoption through an **energy and transportation policy** lens: how fast the fleet is growing, whether the market is shifting from plug-in hybrids to fully electric vehicles, how battery technology has improved, where adoption is concentrated geographically, and which electric utilities will carry the resulting grid load.

## Key findings

*Snapshot of ~293,000 EVs registered in Washington State.*

- **Adoption is growing exponentially.** Registrations by model year roughly doubled every two years through the early 2020s, with model year 2023 alone accounting for over 60,000 vehicles still on the road.
- **The market has decisively chosen full electrification.** Battery electric vehicles (BEVs) make up 81% of the fleet, and their share of recent model-year registrations has held near 80–88%, squeezing out plug-in hybrids.
- **Battery ranges roughly tripled in a decade.** Median verified BEV range rose from ~75 miles (MY2011) to well over 200 miles (MY2017 onward).
- **Adoption is heavily concentrated.** King County alone holds 48% of the state's EVs; the top four counties (King, Snohomish, Pierce, Clark) hold roughly three quarters.
- **Grid impact falls on a few utilities.** Puget Sound Energy, Tacoma Power, Bonneville Power Administration, and Seattle City Light territories cover the large majority of registered EVs — a concrete input for load forecasting and charging-infrastructure planning.
- **Incentive data lags the fleet.** 65% of vehicles are marked "eligibility not researched" for Clean Alternative Fuel Vehicle (CAFV) status because DOL stopped verifying battery ranges for most post-2020 models — a meaningful gap for anyone using this field for policy evaluation.

## Sample visualizations

![Adoption by model year](figures/01_adoption_by_model_year.png)

![BEV range trend](figures/06_bev_range_trend.png)

![Top counties](figures/04_top_counties.png)

## Repository structure

```
├── R/
│   ├── 01_download_data.R       # download raw data from data.wa.gov
│   ├── 02_clean_data.R          # cleaning + documented data-quality decisions
│   └── 03_eda_visualizations.R  # 8 figures + summary statistics
├── figures/                     # generated charts (PNG) + summary_stats.csv
├── data/                        # raw + cleaned data (gitignored, ~70 MB)
└── README.md
```

## Reproducing the analysis

Requires R (≥ 4.0) with `ggplot2`, `dplyr`, `readr`, `tidyr`, `forcats`, and `scales`:

```r
install.packages(c("ggplot2", "dplyr", "readr", "tidyr", "forcats", "scales"))
```

Then, from the repository root:

```r
source("R/01_download_data.R")
source("R/02_clean_data.R")
source("R/03_eda_visualizations.R")
```

## Data notes & cleaning decisions

- The dataset is a **snapshot of currently registered vehicles**, not a sales history. Counts by model year reflect vehicles still on the road today, and the newest model years are incomplete (registrations are still arriving).
- An `Electric Range` of **0 means "not yet researched"** by DOL, not a true zero — these are recoded to `NA` so range statistics stay honest. Range trend charts are limited to model years with at least 100 verified ranges.
- A small number of records (~760) registered outside Washington are excluded.
- Vehicles located in overlapping utility territories are listed under multiple utilities (pipe-separated); the utility analysis counts them for each utility, which is stated on the chart.

## Source

Washington State Department of Licensing, *Electric Vehicle Population Data*, via [data.wa.gov](https://data.wa.gov/Transportation/Electric-Vehicle-Population-Data/f6w7-q2d2) / [data.gov](https://catalog.data.gov/dataset/electric-vehicle-population-data). Public domain.
