# Step 3: stochastic SEIR model (many runs)

source(here::here("scripts", "_setup.R"))

params <- seir_params(cfg)
init   <- seir_init(cfg, population = cfg$stochastic$population)

ens <- run_stochastic_ensemble(
  params, init,
  days = cfg$simulation$days,
  n_runs = cfg$stochastic$n_runs,
  seed = cfg$seed,
  major_threshold = cfg$stochastic$major_outbreak_threshold
)

message(sprintf("Probability of a major outbreak: %.2f",
                mean(ens$summary$major)))
message(sprintf("Median final size (major outbreaks only): %.0f",
                stats::median(ens$summary$final_size[ens$summary$major])))

# Deterministic curve for the same population, for comparison
det <- run_seir(params, init, cfg$simulation$days)

saveRDS(ens, here("results", "model_outputs", "seir_stochastic.rds"))
utils::write.csv(ens$summary, here("results", "tables", "seir_stochastic_runs.csv"),
                 row.names = FALSE)
save_plot(plot_stochastic(ens$sims, det_sol = det), "seir_stochastic.png")
save_plot(plot_final_sizes(ens$summary), "seir_stochastic_final_sizes.png")
