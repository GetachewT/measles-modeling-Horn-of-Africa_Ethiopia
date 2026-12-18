# Assumptions and limitations

- **Closed population**: no births, deaths or migration. Suitable for single outbreaks lasting about a year or less; add demography for long-term dynamics.
- **Homogeneous mixing** in the deterministic, stochastic and fitting models; only the age-structured model has mixing structure.
- **Vaccination acts at time zero** as a reduction in susceptibles (coverage x efficacy). No ongoing vaccination, no waning, no outbreak-response campaigns during the run.
- **Lifelong immunity** after infection or effective vaccination.
- **Fixed R0**: no seasonality, school terms or behaviour change.
- **Illustrative contact matrix**: replace it with data for your setting.
- **Fitting**: reporting is a constant fraction of cases, observation noise is negative binomial with fixed dispersion, and cases are counted when people become infectious (no delay to reporting).
- **Stochastic model** uses a smaller population for speed; compare outbreak probabilities, not absolute counts, with the deterministic model.

Document each parameter value with its source in `config/parameters.yml`.
