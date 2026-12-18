# Step 1: prepare weekly case data for model fitting.
# If the real data file does not exist, synthetic data are generated so the pipeline
# still runs (demo mode). Replace with real data as soon as you have it.

source(here::here("scripts", "_setup.R"))

raw_path <- here(cfg$fitting$data_file)

if (file.exists(raw_path)) {
  message("Reading real case data: ", raw_path)
  weekly <- to_weekly(read_case_data(raw_path))
  weekly$synthetic <- FALSE
} else {
  message("No real data found at ", cfg$fitting$data_file,
          " -> generating SYNTHETIC demo data.")
  sim <- simulate_case_data(cfg)
  weekly <- data.frame(week = sim$week, week_start = NA, cases = sim$cases,
                       synthetic = TRUE)
}

utils::write.csv(weekly, here("data", "processed", "weekly_cases.csv"), row.names = FALSE)
message("Saved data/processed/weekly_cases.csv (", nrow(weekly), " weeks, ",
        sum(weekly$cases), " cases).")
