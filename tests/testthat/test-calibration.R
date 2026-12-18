test_that("synthetic case data have the requested length and no negatives", {
  cfg <- test_cfg()
  sim <- simulate_case_data(cfg, weeks = 20)
  expect_equal(nrow(sim), 20)
  expect_true(all(sim$cases >= 0))
  expect_gt(sum(sim$cases), 0)
})

test_that("fitting never makes the likelihood worse than the starting point", {
  cfg <- test_cfg()
  sim <- simulate_case_data(cfg, weeks = 20)
  fit <- fit_seir(sim$cases, cfg, maxit = 300)
  expect_lte(fit$nll, fit$nll_start + 1e-8)
  expect_equal(nrow(fit$data), 20)
  expect_true(all(is.finite(fit$estimates)))
})
