# Age-structured deterministic SEIR model --------------------------------------
#
# K age groups mixing through a contact matrix C (C[i, j] = contacts of a person in
# group i with people in group j). Force of infection in group i:
#
#     lambda_i = sum_j B[i, j] * I_j / N_j,   B = q * C
#
# The scaling factor q is chosen so that the model's R0 (the dominant eigenvalue of the
# next-generation matrix) equals the R0 in the config.

#' Build age-structured parameters from the config
age_params <- function(cfg) {
  a <- cfg$age_structured
  groups <- as.character(unlist(a$groups))
  K      <- length(groups)
  frac   <- as.numeric(unlist(a$population_fraction))
  stopifnot(length(frac) == K, abs(sum(frac) - 1) < 1e-8)

  C <- do.call(rbind, lapply(a$contact_matrix, function(r) as.numeric(unlist(r))))
  stopifnot(nrow(C) == K, ncol(C) == K)

  gamma <- 1 / cfg$disease$infectious_period_days
  sigma <- 1 / cfg$disease$latent_period_days
  N     <- cfg$population * frac

  # Next-generation matrix without the scaling factor: M[i, j] = C[i, j] * N[i] / N[j] / gamma
  M   <- C * outer(N, 1 / N) / gamma
  rho <- max(Re(eigen(M, only.values = TRUE)$values))
  q   <- cfg$disease$R0 / rho

  list(K = K, groups = groups, N = N, B = q * C,
       sigma = sigma, gamma = gamma, q = q)
}

#' Initial state vector (S, E, I, R for every group)
age_init <- function(cfg, p,
                     coverage   = unlist(cfg$age_structured$coverage),
                     seed_group = cfg$age_structured$seed_group,
                     I0         = cfg$initial$infectious) {
  K <- p$K
  coverage <- rep_len(as.numeric(coverage), K)

  R <- p$N * coverage * cfg$vaccination$efficacy
  E <- rep(0, K)
  I <- rep(0, K)
  I[seed_group] <- I0
  S <- p$N - R - E - I
  stopifnot(all(S > 0))

  state <- c(S, E, I, R)
  names(state) <- c(paste0("S_", seq_len(K)), paste0("E_", seq_len(K)),
                    paste0("I_", seq_len(K)), paste0("R_", seq_len(K)))
  state
}

#' ODE system for deSolve
seir_age_ode <- function(t, state, parms) {
  K <- parms$K
  S <- state[1:K]
  E <- state[(K + 1):(2 * K)]
  I <- state[(2 * K + 1):(3 * K)]
  R <- state[(3 * K + 1):(4 * K)]
  N <- S + E + I + R

  lambda <- as.vector(parms$B %*% (I / N))
  dS <- -lambda * S
  dE <- lambda * S - parms$sigma * E
  dI <- parms$sigma * E - parms$gamma * I
  dR <- parms$gamma * I
  list(c(dS, dE, dI, dR))
}

#' Solve the model. Returns list(wide = deSolve output, long = tidy data frame).
run_seir_age <- function(p, init, days) {
  times <- seq(0, days, by = 1)
  out <- as.data.frame(deSolve::ode(y = init, times = times, func = seir_age_ode,
                                    parms = p, method = "lsoda"))
  comps <- c("S", "E", "I", "R")
  long <- do.call(rbind, lapply(seq_len(p$K), function(k) {
    do.call(rbind, lapply(comps, function(cmp) {
      data.frame(time = out$time, age_group = p$groups[k],
                 compartment = cmp, value = out[[paste0(cmp, "_", k)]])
    }))
  }))
  long$age_group <- factor(long$age_group, levels = p$groups)
  list(wide = out, long = long)
}

#' Number infected and attack rate by age group (infected = S at start - S at end)
age_final_size <- function(p, init, wide) {
  K <- p$K
  S0   <- init[paste0("S_", seq_len(K))]
  Send <- as.numeric(wide[nrow(wide), paste0("S_", seq_len(K))])
  infected <- as.numeric(S0) - Send
  data.frame(age_group = factor(p$groups, levels = p$groups),
             infected = infected,
             attack_rate = infected / p$N)
}
