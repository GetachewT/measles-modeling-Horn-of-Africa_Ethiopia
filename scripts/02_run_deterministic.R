# Step 2: deterministic SEIR model

source(here::here("scripts", "_setup.R"))

params <- seir_params(cfg)
init   <- seir_init(cfg)
sol    <- run_seir(params, init, cfg$simulation$days)
res    <- summarise_seir(sol, init)

hit <- herd_immunity_threshold(cfg$disease$R0, cfg$vaccination$efficacy)
message(sprintf("R0 = %.1f | herd immunity threshold = %.1f%% vaccination coverage",
                cfg$disease$R0, 100 * hit))
print(res)

saveRDS(sol, here("results", "model_outputs", "seir_deterministic.rds"))
utils::write.csv(res, here("results", "tables", "seir_deterministic_summary.csv"),
                 row.names = FALSE)
save_plot(plot_seir(sol), "seir_deterministic.png")
