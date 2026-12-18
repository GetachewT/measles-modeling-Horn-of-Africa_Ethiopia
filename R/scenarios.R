# Vaccination scenarios -----------------------------------------------------------

#' Immune fraction needed to stop outbreaks: (1 - 1/R0) / vaccine efficacy.
#' A value above 1 means vaccination alone cannot reach the threshold.
herd_immunity_threshold <- function(R0, efficacy = 1) {
  (1 - 1 / R0) / efficacy
}

#' Deterministic runs for each named scenario in scenarios.yml
run_named_scenarios <- function(cfg, scn) {
  params <- seir_params(cfg)
  results <- lapply(names(scn$scenarios), function(nm) {
    sc   <- scn$scenarios[[nm]]
    init <- seir_init(cfg, coverage = sc$coverage)
    sol  <- run_seir(params, init, cfg$simulation$days)
    label <- if (!is.null(sc$label)) sc$label else nm
    list(
      trajectory = cbind(scenario = label, sol),
      summary    = cbind(scenario = label, coverage = sc$coverage, summarise_seir(sol, init))
    )
  })
  list(trajectories = do.call(rbind, lapply(results, `[[`, "trajectory")),
       summary      = do.call(rbind, lapply(results, `[[`, "summary")))
}

#' Deterministic sweep over vaccination coverage
run_coverage_sweep <- function(cfg, coverages) {
  params <- seir_params(cfg)
  do.call(rbind, lapply(coverages, function(cv) {
    init <- seir_init(cfg, coverage = cv)
    sol  <- run_seir(params, init, cfg$simulation$days)
    cbind(coverage = cv, summarise_seir(sol, init))
  }))
}

#' Stochastic sweep: probability of a major outbreak at each coverage level
run_stochastic_coverage_sweep <- function(cfg, coverages, n_runs = cfg$stochastic$n_runs) {
  params <- seir_params(cfg)
  do.call(rbind, lapply(coverages, function(cv) {
    init <- seir_init(cfg, population = cfg$stochastic$population, coverage = cv)
    ens <- run_stochastic_ensemble(params, init, cfg$simulation$days, n_runs,
                                   seed = cfg$seed,
                                   major_threshold = cfg$stochastic$major_outbreak_threshold)
    data.frame(coverage = cv,
               prob_major_outbreak = mean(ens$summary$major),
               mean_final_size = mean(ens$summary$final_size))
  }))
}

#' Age-structured scenarios (immune fraction by age group)
run_age_scenarios <- function(cfg, scn) {
  p <- age_params(cfg)
  do.call(rbind, lapply(names(scn$age_scenarios), function(nm) {
    cov  <- as.numeric(unlist(scn$age_scenarios[[nm]]))
    init <- age_init(cfg, p, coverage = cov)
    sol  <- run_seir_age(p, init, cfg$simulation$days)
    cbind(scenario = nm, age_final_size(p, init, sol$wide))
  }))
}
