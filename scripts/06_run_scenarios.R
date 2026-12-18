# Step 6: vaccination scenarios (deterministic, stochastic and age-structured)

source(here::here("scripts", "_setup.R"))

# 6a. Named scenarios ----------------------------------------------------------
named <- run_named_scenarios(cfg, scn)
print(named$summary)
utils::write.csv(named$summary, here("results", "tables", "scenarios_summary.csv"),
                 row.names = FALSE)
save_plot(plot_scenarios(named$trajectories), "scenarios_infectious.png")

# 6b. Coverage sweeps ----------------------------------------------------------
cs   <- scn$coverage_sweep
det  <- run_coverage_sweep(cfg, seq(cs$from, cs$to, by = cs$by))
stoch <- run_stochastic_coverage_sweep(cfg, seq(cs$from, cs$to, by = cs$stochastic_by))
hit  <- herd_immunity_threshold(cfg$disease$R0, cfg$vaccination$efficacy)

utils::write.csv(det, here("results", "tables", "coverage_sweep_deterministic.csv"),
                 row.names = FALSE)
utils::write.csv(stoch, here("results", "tables", "coverage_sweep_stochastic.csv"),
                 row.names = FALSE)
save_plot(plot_coverage_sweep(det, stoch, hit), "coverage_sweep.png")

# 6c. Age-structured scenarios -------------------------------------------------
age <- run_age_scenarios(cfg, scn)
print(age)
utils::write.csv(age, here("results", "tables", "scenarios_age_structured.csv"),
                 row.names = FALSE)
save_plot(plot_age_scenarios(age), "scenarios_age_structured.png")
