# MBIE Data Analysis

<!-- One or two sentences: what question does this analysis answer, and for whom? -->
_To fill in: what this analysis shows and why._

Built in **R**, with the report written in **Quarto**.

## Data sources

The analysis combines several datasets:

| Dataset | Published by | Link | Period covered | Notes |
|---|---|---|---|---|
| _Dataset name_ | MBIE | _URL_ | _e.g. 2015–2025_ | _e.g. quarterly, by region_ |
| _Dataset name_ | _Publisher_ | _URL_ | | |

## How the datasets are combined

<!-- The joins, keys and any cleaning that a reader needs to trust the numbers. -->
_To fill in: which fields link the datasets (for example region and year), and any filtering, recoding or aggregation._

## Project structure

```
data/raw/        ← original downloads (not on GitHub; see Data sources)
data/processed/  ← cleaned, combined data the report reads
R/               ← scripts: import, clean, combine
report.qmd       ← the Quarto report
```

_Adjust this to match the project's actual folders._

## How to run it

1. Download each dataset in **Data sources** into `data/raw/`.
2. Open the project in RStudio.
3. Install the packages it uses: _list them here_ (or run `renv::restore()` if the project uses renv).
4. Run the scripts in `R/` in order, or render the report directly:

   ```
   quarto render report.qmd
   ```

## Output

_To fill in: what the rendered report contains, and where to find it (for example `report.html`)._
