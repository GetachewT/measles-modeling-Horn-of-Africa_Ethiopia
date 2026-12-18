# Shared setup: loads all functions in R/, reads the config and sets the seed.
# Every script starts with:  source(here::here("scripts", "_setup.R"))

suppressPackageStartupMessages(library(here))

for (f in list.files(here("R"), pattern = "\\.R$", full.names = TRUE)) source(f)

cfg <- load_config()
scn <- load_scenarios()
set_project_seed(cfg)

for (d in c("data/interim", "data/processed", "results/figures",
            "results/tables", "results/model_outputs")) {
  ensure_dir(here(d))
}
