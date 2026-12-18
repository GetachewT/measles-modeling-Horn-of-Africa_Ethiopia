# Loads project functions and a fresh config for every test file.

project_root <- normalizePath(testthat::test_path("..", ".."))

for (f in list.files(file.path(project_root, "R"), pattern = "\\.R$", full.names = TRUE)) {
  source(f)
}

test_cfg <- function() {
  load_config(file.path(project_root, "config", "parameters.yml"))
}

test_scn <- function() {
  load_scenarios(file.path(project_root, "config", "scenarios.yml"))
}
