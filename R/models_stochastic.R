# Stochastic SEIR model (discrete-time chain binomial) -------------------------
#
# Each day, individuals move between compartments with binomial draws. This captures
# chance extinction and variability in outbreak size, which the deterministic model
# cannot. Uses the same parameters as the deterministic model (see seir_params()).

#' One stochastic realisation. Returns a data frame with time, S, E, I, R, new_cases.
run_seir_stochastic <- function(params, init, days, seed = NULL) {
  if (!is.null(seed)) set.seed(seed)

  S <- round(init[["S"]])
  E <- round(init[["E"]])
  I <- round(init[["I"]])
  R <- round(init[["R"]])
  N <- S + E + I + R

  p_prog <- 1 - exp(-params[["sigma"]])   # E -> I probability per day
  p_rec  <- 1 - exp(-params[["gamma"]])   # I -> R probability per day

  out <- matrix(NA_real_, nrow = days + 1, ncol = 6,
                dimnames = list(NULL, c("time", "S", "E", "I", "R", "new_cases")))
  out[1, ] <- c(0, S, E, I, R, 0)

  for (t in seq_len(days)) {
    p_inf <- 1 - exp(-params[["beta"]] * I / N)
    new_E <- stats::rbinom(1, S, p_inf)
    new_I <- stats::rbinom(1, E, p_prog)
    new_R <- stats::rbinom(1, I, p_rec)
    S <- S - new_E
    E <- E + new_E - new_I
    I <- I + new_I - new_R
    R <- R + new_R
    out[t + 1, ] <- c(t, S, E, I, R, new_I)
  }
  as.data.frame(out)
}

#' Many realisations. Returns list(sims = all trajectories, summary = one row per run).
run_stochastic_ensemble <- function(params, init, days, n_runs,
                                    seed = 1, major_threshold = 50) {
  runs <- lapply(seq_len(n_runs), function(i) {
    sim <- run_seir_stochastic(params, init, days, seed = seed + i)
    sim$run <- i
    sim
  })
  sims <- do.call(rbind, runs)

  run_summary <- do.call(rbind, lapply(runs, function(sim) {
    data.frame(
      run        = sim$run[1],
      final_size = sum(sim$new_cases),
      peak_I     = max(sim$I),
      peak_day   = sim$time[which.max(sim$I)]
    )
  }))
  run_summary$major <- run_summary$final_size >= major_threshold

  list(sims = sims, summary = run_summary)
}
