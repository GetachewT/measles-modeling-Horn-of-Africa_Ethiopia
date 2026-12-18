# Fitting the SEIR model to weekly case counts ----------------------------------
#
# Observation model: weekly reported cases ~ NegativeBinomial(mean = rho * model
# incidence, size = dispersion), where rho is the reporting probability.
# Estimated parameters: R0, number of infectious people at the start (I0) and rho.
# This is a simple maximum-likelihood fit with optim(). For uncertainty intervals or
# stochastic fitting, consider the pomp (likelihood) or rstan/brms (Bayesian) packages.

#' Config adjusted for the area the case data come from
fit_config <- function(cfg) {
  cfg$population <- cfg$fitting$population
  cfg$vaccination$coverage <- cfg$fitting$coverage
  cfg
}

#' Weekly new cases (people becoming infectious) from a deterministic solution
weekly_incidence_from_C <- function(sol) {
  idx <- seq(1, nrow(sol), by = 7)
  diff(sol$C[idx])
}

#' Expected weekly reported cases for a parameter vector on the optimizer's scale
#' par = c(log_R0, log_I0, logit_rho)
model_weekly_cases <- function(par, cfg, weeks) {
  cfg$disease$R0 <- exp(par[["log_R0"]])
  params <- seir_params(cfg)
  init   <- seir_init(cfg, I0 = exp(par[["log_I0"]]), E0 = 0)
  sol    <- run_seir(params, init, days = weeks * 7)
  stats::plogis(par[["logit_rho"]]) * weekly_incidence_from_C(sol)
}

#' Negative log-likelihood
nll_seir <- function(par, cases, cfg, bounds, dispersion) {
  names(par) <- c("log_R0", "log_I0", "logit_rho")
  if (any(par < bounds$lower) || any(par > bounds$upper)) return(1e10)
  mu <- pmax(model_weekly_cases(par, cfg, weeks = length(cases)), 1e-8)
  -sum(stats::dnbinom(cases, mu = mu, size = dispersion, log = TRUE))
}

#' Fit the model. `cases` is a numeric vector of weekly counts.
fit_seir <- function(cases, cfg, maxit = 2000) {
  f <- cfg$fitting
  cfg_fit <- fit_config(cfg)

  bounds <- list(
    lower = c(log(f$R0_bounds[[1]]), log(f$I0_bounds[[1]]), stats::qlogis(f$reporting_bounds[[1]])),
    upper = c(log(f$R0_bounds[[2]]), log(f$I0_bounds[[2]]), stats::qlogis(f$reporting_bounds[[2]]))
  )
  start <- c(log(f$start$R0), log(f$start$I0), stats::qlogis(f$start$reporting))
  names(start) <- c("log_R0", "log_I0", "logit_rho")

  opt <- stats::optim(start, nll_seir, cases = cases, cfg = cfg_fit,
                      bounds = bounds, dispersion = f$dispersion,
                      method = "Nelder-Mead",
                      control = list(maxit = maxit, reltol = 1e-10))

  par <- stats::setNames(opt$par, names(start))
  fitted <- model_weekly_cases(par, cfg_fit, weeks = length(cases))

  list(
    estimates = c(R0 = exp(par[["log_R0"]]),
                  I0 = exp(par[["log_I0"]]),
                  reporting = stats::plogis(par[["logit_rho"]])),
    par = par,
    nll = opt$value,
    nll_start = nll_seir(start, cases, cfg_fit, bounds, f$dispersion),
    convergence = opt$convergence,
    data = data.frame(week = seq_along(cases), observed = cases, fitted = fitted)
  )
}

#' Simulate weekly case data with known parameters (demo mode / testing)
simulate_case_data <- function(cfg, weeks = cfg$fitting$synthetic$weeks,
                               R0 = cfg$fitting$synthetic$R0,
                               I0 = cfg$fitting$synthetic$I0,
                               reporting = cfg$fitting$synthetic$reporting,
                               seed = cfg$fitting$synthetic$seed) {
  set.seed(seed)
  cfg_fit <- fit_config(cfg)
  par <- c(log_R0 = log(R0), log_I0 = log(I0), logit_rho = stats::qlogis(reporting))
  mu <- model_weekly_cases(par, cfg_fit, weeks)
  cases <- stats::rnbinom(weeks, mu = mu, size = cfg$fitting$dispersion)
  data.frame(week = seq_len(weeks), cases = cases)
}
