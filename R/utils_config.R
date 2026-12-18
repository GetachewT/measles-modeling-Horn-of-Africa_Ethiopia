# Helpers for configuration and housekeeping ---------------------------------

#' Read the main parameter file
load_config <- function(path = here::here("config", "parameters.yml")) {
  stopifnot(file.exists(path))
  yaml::read_yaml(path)
}

#' Read the scenario file
load_scenarios <- function(path = here::here("config", "scenarios.yml")) {
  stopifnot(file.exists(path))
  yaml::read_yaml(path)
}

#' Set the random seed stored in the config
set_project_seed <- function(cfg) {
  set.seed(cfg$seed)
  invisible(cfg$seed)
}

#' Create a directory if it does not exist
ensure_dir <- function(path) {
  if (!dir.exists(path)) dir.create(path, recursive = TRUE)
  invisible(path)
}
