# Step 4: age-structured SEIR model

source(here::here("scripts", "_setup.R"))

p    <- age_params(cfg)
init <- age_init(cfg, p)
sol  <- run_seir_age(p, init, cfg$simulation$days)
fs   <- age_final_size(p, init, sol$wide)

message(sprintf("Contact scaling factor q = %.4f (calibrated so that R0 = %.1f)",
                p$q, cfg$disease$R0))
print(fs)

saveRDS(sol, here("results", "model_outputs", "seir_age_structured.rds"))
utils::write.csv(fs, here("results", "tables", "seir_age_final_size.csv"), row.names = FALSE)
save_plot(plot_age(sol$long, "I"), "seir_age_infectious.png")
