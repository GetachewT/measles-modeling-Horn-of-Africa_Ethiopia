# Measles Modeling

R code for modeling measles transmission and vaccination scenarios. The project covers four approaches that share one set of parameters:

| Approach | Code | Purpose |
|---|---|---|
| Deterministic SEIR | `R/models_seir.R` | Expected epidemic curve, herd immunity threshold |
| Stochastic SEIR | `R/models_stochastic.R` | Chance of a major outbreak, variability in size |
| Age-structured SEIR | `R/models_age_structured.R` | Who gets infected, targeting vaccination by age |
| Fitting to case data | `R/calibration.R` | Estimate R0, reporting rate and initial infections |

> **Before you use the results:** the parameter values in `config/parameters.yml` (including the contact matrix) are typical illustrative values. Check each one against your own sources and add citations.

## Quick start

```r
# 1. Open measles-modeling.Rproj in RStudio, then install packages once
source("scripts/00_install_packages.R")

# 2. (recommended) record package versions
renv::init()
renv::snapshot()

# 3. Run everything
source("scripts/run_all.R")
```

Figures are saved to `results/figures/` and tables to `results/tables/`.

If `data/raw/measles_cases.csv` does not exist, step 1 generates **synthetic demo data** so the pipeline still runs. Put your own file there (columns `date`, `cases`) to fit real data.

Run the tests with:

```r
testthat::test_dir("tests/testthat")
```

## Folder structure

```
measles-modeling/
├── config/            parameters.yml, scenarios.yml (all inputs live here)
├── data/
│   ├── raw/           original data, never edited (git-ignored)
│   ├── interim/       partly cleaned data
│   └── processed/     analysis-ready data
├── R/                 reusable functions (models, calibration, plotting)
├── scripts/           numbered steps 01-06 and run_all.R
├── analysis/          Quarto notebooks for exploration and comparison
├── results/           figures, tables, model outputs
├── tests/testthat/    unit tests
├── docs/              model description and assumptions
├── reports/           manuscript, slides, briefs
└── .github/workflows/ automated tests on GitHub
```

## Pipeline

1. `01_prepare_data.R`: read, validate and aggregate case data to weeks
2. `02_run_deterministic.R`: deterministic SEIR
3. `03_run_stochastic.R`: stochastic ensemble
4. `04_run_age_structured.R`: age-structured model
5. `05_fit_model.R`: fit to weekly cases
6. `06_run_scenarios.R`: vaccination scenarios and coverage sweeps

## Data

See `data/README.md`. Do not commit case-level or sensitive surveillance data.

## Documentation

- `docs/model_description.md`: equations and structure
- `docs/assumptions.md`: assumptions and limitations

## How to cite

See `CITATION.cff`.

## License

MIT, see `LICENSE`.
