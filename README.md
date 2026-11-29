# Hands Wanted

Ten years of New Zealand work visa decisions, told through the occupations behind them.

A data story built in **R** and published as a **Quarto** website. It has two pages:

- **The story** (`index.qmd`): decision volumes and decline rates, skill mix, occupations, nationality and world region, regions, job offers, labour market checks, and work vs residence decisions.
- **Data & methods** (`methods.qmd`): what the source files contain, their limits, and how each chart was built.

## Data

Occupation series published by Immigration New Zealand, part of the Ministry of Business, Innovation and Employment (MBIE):

| Files | What they contain |
|---|---|
| `W3_Work_Occupations_*.csv` (6 files) | Work visa decisions by occupation, each file cut a different way: nationality, occupation group, skill level, labour market check, region, job offer |
| `R4_Residence_Occupations_*.csv` (5 files) | Residence decisions by occupation, cut the same ways |
| `Reference_Nationality_World_Region.csv` | Maps each nationality to a world region |

Source: _add the MBIE / Immigration NZ download link here._

Three things to know before reading any number (details in `methods.qmd`):

1. **Counts are randomly rounded to base 3,** so each chart uses a single file, and totals differ slightly between files.
2. **Most work visa records don't name an occupation, region or labour market check,** because open work visas aren't tied to a job. Occupation, skill and region charts cover employer-linked visas only.
3. **These are decisions, not people in the country.**

## Project structure

```
_quarto.yml        ← website settings (pages, theme, output folder)
index.qmd          ← the story
methods.qmd        ← data & methods
styles.scss        ← custom styling
R/prep.R           ← builds the small derived tables from the raw CSVs
R/theme.R          ← shared ggplot2 theme, palette and helpers
data/              ← raw MBIE CSVs
data/derived/      ← small tables behind every chart (made by R/prep.R)
_freeze/           ← stored chart results, so the site renders without rerunning R
docs/              ← the rendered website (for GitHub Pages)
```

## Reproduce it

Install the R packages: ggplot2, ggiraph, dplyr, tidyr, readr, scales, forcats, stringr and knitr. Then, from the project folder:

```bash
Rscript R/prep.R     # rebuilds data/derived/ from the raw CSVs
quarto render        # rebuilds the site into docs/
```
