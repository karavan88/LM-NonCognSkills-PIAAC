# Non-cognitive skills and the labour market in PIAAC Cycle 2

Research project on personality traits (Big Five, BFI-2-XS) and labour-market
outcomes in the OECD Survey of Adult Skills, second cycle (2022–23). The
project is organised so that several papers can share raw data and reusable
estimators, while each paper keeps its own sample definitions, scripts,
manuscript, cached results and rendered output.

## Layout

```
.
├── 01_data/                 raw PIAAC public-use files, PRGxxxP2.sav (not versioned)
│   └── label_data_PIAAC.rds OECD variable and value dictionary
├── 02_derived/              prepared analysis data, one .rds per country + countries.csv
│   └── untrimmed/           the same without the wage trimming (robustness)
├── R/                       shared code used by every paper
│   ├── piaac_prepare.R      who is in the sample, how variables are coded, wage rules
│   ├── piaac_estimators.R   estimators, replicate-weight x plausible-value uncertainty, pooling
│   ├── piaac_simulate.R     fake data generator for testing the code without PIAAC files
│   ├── piaac_legacy_models.R formulas from the first proposal (reference only)
│   └── 01_build_country_data.R  builds 02_derived/ from 01_data/
├── papers/
│   ├── _template/           starting point for a new paper (make new-paper NAME=...)
│   └── personality_wages/   "When Do Personality Traits Pay?"
│       ├── manuscript/      personality_wages_paper.qmd + _quarto.yml
│       ├── R/               functions used only by this paper
│       ├── proposal/        research proposals (v1, v2, v3); v3 (3 Oct 2026) is the current design
│       ├── results/         cached estimates (.rds), rebuilt when missing
│       └── output/          rendered paper (html)
├── tools/                   new_paper.R, check_environment.R
├── archive/                 superseded scripts and the OECD CSV importer
├── Makefile                 the workflow, see below
└── .here                    marks the project root (scripts anchor it with here::i_am())
```

## Workflow

| Command | What it does |
|:--------|:-------------|
| `make check` | Confirms R, Quarto and the R packages are installed |
| `make data` | Prepares every country that releases continuous hourly earnings into `02_derived/` |
| `make paper` | Renders the default paper (`PAPER=personality_wages`) on the real data |
| `make paper PAPER=x` | Renders `papers/x/manuscript` |
| `make demo` | Renders the paper on fake data to check that the code runs |
| `make refresh` | Deletes the paper's cached estimates and renders again |
| `make new-paper NAME=x` | Creates `papers/x/` from the template |
| `make skills-mismatch` | Audits raw files, estimates and validates the skills-mismatch report, then renders it |
| `make skills-mismatch-render` | Renders the skills-mismatch report from completed estimates |

`CORES=n` (default 6) estimates several countries at once, for example
`make paper CORES=8`. Quarto parameters can be passed with
`QUARTO_ARGS="-P n_pv:2"`.

## Principles

1. **Share definitions, not inappropriate sample restrictions.** Wage-sample
   rules live in `R/piaac_prepare.R` and `make data` builds `02_derived/` for
   wage papers. The skills-mismatch report imports raw files through its own
   audited scripts so employees without released earnings remain eligible.
   Each paper documents its population, missingness and variable definitions.
2. **Nothing is typed in.** Every number, table and figure in a manuscript is
   produced by code in the `.qmd` at render time. Estimates are cached in the
   paper's `results/` folder so that re-rendering the text is fast; `make
   refresh` recomputes them.
3. **One folder per paper.** Paper-specific functions go in `papers/<name>/R/`,
   the manuscript in `papers/<name>/manuscript/`. Shared improvements go in
   `R/` so every paper benefits.
4. **Uncertainty as the survey prescribes.** Every estimate is repeated over the
   replicate weights (Fay's BRR, or JK2 in France) and the ten plausible values.
   Read each country's declared replicate count: Chile has 28, Portugal 52,
   the United States 44, and other currently available files 80. The mismatch
   report independently validates its covariance calculations against `survey`.

## Skills-mismatch report

The current research focus is the **occupation-based education-mismatch report**
in `papers/education_occupation_mismatch/`. Run `make objective-mismatch CORES=4`
to reproduce it, or `make objective-mismatch-render` to render completed results.
It uses the supplied ILO ISCED-2011 × ISCO matrix and the published horizontal
field–occupation correspondence. It imports no self-assessed mismatch, job
requirements, wage or satisfaction variables. The folder contains its own
`PROTOCOL.md`, scripts, Quarto manuscript, results and HTML output. The earlier
skills-underuse report below is retained as a separate previous specification.

`papers/skills_mismatch/` contains a separate exploratory report on cognitive
proficiency, personality, reported skills underuse and job satisfaction. Its
`PROTOCOL.md` documents the research questions and prespecified analysis choices
(not a preregistration). Country-specific scripts live in `R/`, the editable
Quarto report in `manuscript/`, estimates and audit records in `results/`, and
the self-contained HTML in `output/`. Use the dedicated commands above; the
generic `make paper` workflow still invokes wage-data preparation.

## Data notes

- Continuous hourly earnings (`EARNHRBONUSC2`) are released for 13 countries:
  Chile, Croatia, Czechia, Estonia, France, Ireland, Israel, Italy, Latvia,
  Lithuania, New Zealand, Poland and Spain. The build script detects this
  automatically; other countries are skipped.
- Wage rules (see `wage_rules` in `R/piaac_prepare.R`): within each country
  the weighted bottom and top 1% of hourly wages are dropped (OECD convention),
  as are values below 1/20 or above 20 times the country median. The second
  rule removes unit errors that affect about 4% of Israeli employees.
- Two-digit occupation codes are public in 8 of the 13 countries; six-item
  personality scores in 7; the team question is missing in Ireland, Israel and
  Lithuania; job start year is missing in Estonia.

## Adding a country

Drop the new `PRGxxxP2.sav` into `01_data/` and run `make data`. If it releases
continuous earnings it is prepared and appears in the manifest; the paper picks
it up at the next render (the text uses the country count from the data).

## Requirements

R (tested with 4.4.1), Quarto (tested with 1.5.57) and the packages `haven`,
`here`, `ggplot2`, `knitr`, `rmarkdown`, `tidyselect`; `quantreg`, `AER` and
`mediation` for secondary checks. `make check` reports what is missing.
