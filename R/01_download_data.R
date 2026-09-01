# 01_download_data.R
# Download the Electric Vehicle Population Data (Washington State DOL)
# Source: https://catalog.data.gov/dataset/electric-vehicle-population-data
#
# The dataset is a snapshot of battery electric (BEV) and plug-in hybrid
# (PHEV) vehicles currently registered with the WA Department of Licensing.

url <- "https://data.wa.gov/api/views/f6w7-q2d2/rows.csv?accessType=DOWNLOAD"
dest <- file.path("data", "electric_vehicle_population.csv")

dir.create("data", showWarnings = FALSE)

if (!file.exists(dest)) {
  message("Downloading EV population data (~70 MB)...")
  download.file(url, dest, mode = "wb")
} else {
  message("Data already downloaded: ", dest)
}
