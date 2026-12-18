# Step 5: fit the SEIR model to weekly case counts

source(here::here("scripts", "_setup.R"))

weekly <- utils::read.csv(here("data", "processed", "weekly_cases.csv"))
if (isTRUE(all(weekly$synthetic))) {
  message("NOTE: fitting SYNTHETIC demo data (no real data file was found).")
}

fit <- fit_seir(weekly$cases, cfg)

message("Estimates:")
print(round(fit$estimates, 3))
message("Optimizer convergence code (0 = converged): ", fit$convergence)

saveRDS(fit, here("results", "model_outputs", "seir_fit.rds"))
utils::write.csv(fit$data, here("results", "tables", "seir_fit_fitted_vs_observed.csv"),
                 row.names = FALSE)
save_plot(plot_fit(fit), "seir_fit.png")
