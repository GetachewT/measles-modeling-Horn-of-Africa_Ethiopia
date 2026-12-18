test_that("deterministic SEIR conserves the population", {
  cfg <- test_cfg()
  init <- seir_init(cfg)
  sol <- run_seir(seir_params(cfg), init, 200)
  total <- sol$S + sol$E + sol$I + sol$R
  expect_equal(total, rep(sum(init[c("S", "E", "I", "R")]), nrow(sol)), tolerance = 1e-6)
})

test_that("beta equals R0 times gamma", {
  cfg <- test_cfg()
  p <- seir_params(cfg)
  expect_equal(p[["beta"]] / p[["gamma"]], cfg$disease$R0)
})

test_that("final size matches the classical final-size equation", {
  cfg <- test_cfg()
  cfg$disease$R0 <- 2
  cfg$population <- 1e6
  init <- seir_init(cfg, coverage = 0, I0 = 100)
  sol <- run_seir(seir_params(cfg), init, 1500)
  # z solves z = 1 - exp(-R0 * z); for R0 = 2, z is about 0.797
  z <- uniroot(function(z) z - (1 - exp(-2 * z)), c(0.1, 1))$root
  expect_equal(tail(sol$C, 1) / 1e6, z, tolerance = 0.01)
})

test_that("no outbreak when immunity is above the herd immunity threshold", {
  cfg <- test_cfg()
  hit <- herd_immunity_threshold(cfg$disease$R0, cfg$vaccination$efficacy)
  init <- seir_init(cfg, coverage = min(hit + 0.02, 1))
  sol <- run_seir(seir_params(cfg), init, 365)
  expect_lt(tail(sol$C, 1) / cfg$population, 0.001)
})

test_that("herd immunity threshold is correct", {
  expect_equal(herd_immunity_threshold(15), 14 / 15)
  expect_equal(herd_immunity_threshold(15, 0.97), (14 / 15) / 0.97)
})

test_that("stochastic model is reproducible and conserves the population", {
  cfg <- test_cfg()
  p <- seir_params(cfg)
  init <- seir_init(cfg, population = 20000)
  a <- run_seir_stochastic(p, init, 100, seed = 42)
  b <- run_seir_stochastic(p, init, 100, seed = 42)
  expect_identical(a, b)
  total <- a$S + a$E + a$I + a$R
  expect_true(all(total == total[1]))
  expect_true(all(a[, c("S", "E", "I", "R")] >= 0))
})

test_that("stochastic ensemble returns one summary row per run", {
  cfg <- test_cfg()
  p <- seir_params(cfg)
  init <- seir_init(cfg, population = 5000)
  ens <- run_stochastic_ensemble(p, init, 60, n_runs = 5, seed = 1)
  expect_equal(nrow(ens$summary), 5)
  expect_true(all(c("final_size", "peak_I", "major") %in% names(ens$summary)))
})

test_that("age-structured R0 equals the configured R0", {
  cfg <- test_cfg()
  p <- age_params(cfg)
  ngm <- p$B * outer(p$N, 1 / p$N) / p$gamma
  expect_equal(max(Re(eigen(ngm, only.values = TRUE)$values)), cfg$disease$R0,
               tolerance = 1e-8)
})

test_that("age-structured model conserves the population", {
  cfg <- test_cfg()
  p <- age_params(cfg)
  init <- age_init(cfg, p)
  sol <- run_seir_age(p, init, 150)$wide
  total <- rowSums(sol[, -1])
  expect_equal(total, rep(sum(init), nrow(sol)), tolerance = 1e-6)
})

test_that("one-group age model matches the simple SEIR model", {
  cfg <- test_cfg()
  cfg$vaccination$coverage <- 0
  cfg$age_structured <- list(groups = "all", population_fraction = 1,
                             contact_matrix = list(10), coverage = 0, seed_group = 1)
  p <- age_params(cfg)
  init_age <- age_init(cfg, p)
  sol_age <- run_seir_age(p, init_age, 600)
  infected_age <- age_final_size(p, init_age, sol_age$wide)$infected

  init <- seir_init(cfg)
  sol <- run_seir(seir_params(cfg), init, 600)
  expect_equal(tail(sol$C, 1), infected_age, tolerance = 1e-3)
})
