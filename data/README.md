# Data

| Folder | Contents | Committed to Git? |
|---|---|---|
| `raw/` | Original files exactly as received. Never edit by hand. | No (git-ignored) |
| `interim/` | Partly cleaned data | No |
| `processed/` | Analysis-ready data produced by `scripts/01_prepare_data.R` | Yes if small and not sensitive |

## Expected case file

`data/raw/measles_cases.csv` with two columns:

| Column | Format | Example |
|---|---|---|
| `date` | YYYY-MM-DD (onset or report date) | 2026-03-02 |
| `cases` | Non-negative integer | 7 |

Daily or weekly rows both work; they are aggregated to weeks starting on Monday.

## Sources

Fill in for your project: where the data come from, who owns them, the date you accessed them, the licence or data-sharing agreement, and how others can request access.

## Privacy

Never commit case-level data that could identify a person. Share only aggregated counts, and describe here how collaborators can obtain the raw data.
