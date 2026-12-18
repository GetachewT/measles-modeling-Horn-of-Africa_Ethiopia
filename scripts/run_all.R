# Run the whole pipeline in order:  source("scripts/run_all.R")

steps <- c("01_prepare_data.R", "02_run_deterministic.R", "03_run_stochastic.R",
           "04_run_age_structured.R", "05_fit_model.R", "06_run_scenarios.R")

for (s in steps) {
  message("\n=== ", s, " ===")
  source(here::here("scripts", s))
}
message("\nDone. See results/figures and results/tables.")
