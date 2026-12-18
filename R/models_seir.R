# Deterministic SEIR model ----------------------------------------------------
#
# Compartments: S susceptible, E exposed (latent), I infectious, R immune/recovered.
# C is a bookkeeping compartment: cumulative number of people who became infectious
# (used for incidence and for fitting to case data).
# Closed population (no births, deaths or migration), which is reasonable for a single
# outbreak lasting a year or less. Add demography if you model longer periods.

#' Convert epidemiological parameters into model rates
seir_params <- function(cfg) {
  gamma <- 1 / cfg$disease$infectious_period_days
  sigma <- 1 / cfg$disease$latent_period_days
  beta  <- cfg$disease$R0 * gamma
  c(beta = beta, sigma = sigma, gamma = gamma)
}

#' Initial state. Vaccinated people (coverage x efficacy) start in R.
seir_init <- function(cfg,
                      population = cfg$population,
                      coverage   = cfg$vaccination$coverage,
                      I0         = cfg$initial$infectious,
                      E0         = cfg$initial$exposed) {
  immune <- population * coverage * cfg$vaccination$efficacy
  S <- population - immune - I0 - E0
  stopifnot(S > 0)
  c(S = S, E = E0, I = I0, R = immune, C = 0)
}

#' ODE system for deSolve
seir_ode <- function(t, state, parms) {
  with(as.list(c(state, parms)), {
    N   <- S + E + I + R
    foi <- beta * I / N          # force of infection
    dS  <- -foi * S
    dE  <- foi * S - sigma * E
    dI  <- sigma * E - gamma * I
    dR  <- gamma * I
    dC  <- sigma * E
    list(c(dS, dE, dI, dR, dC))
  })
}

#' Solve the model; returns a data frame with one row per time step
run_seir <- function(params, init, days, step = 1) {
  times <- seq(0, days, by = step)
  out <- deSolve::ode(y = init, times = times, func = seir_ode,
                      parms = params, method = "lsoda")
  as.data.frame(out)
}

#' Headline numbers from a deterministic run
summarise_seir <- function(sol, init) {
  N <- init[["S"]] + init[["E"]] + init[["I"]] + init[["R"]]
  total_cases <- utils::tail(sol$C, 1)
  data.frame(
    peak_infectious = max(sol$I),
    peak_day        = sol$time[which.max(sol$I)],
    total_cases     = total_cases,
    attack_rate     = total_cases / N
  )
}
