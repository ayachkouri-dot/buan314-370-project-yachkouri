# Musical Characteristics and Spotify Popularity of Hip-Hop Tracks

**Adam Yachkouri** · BUAN 314-370 · University of San Diego · December 2026

| Deliverable | Link |
|---|---|
| Interactive report (GitHub Pages) | https://ayachkouri-dot.github.io/buan314-370-project-yachkouri/ |
| Static report (PDF, compiled in Overleaf) | [report/report.pdf](report/report.pdf) · LaTeX source: [report/static/](report/static/) |
| Postmortem | [documentation/postmortem.md](documentation/postmortem.md) |
| Recorded presentation | Not required: the instructor waived the presentation for this course section. |
| Prompt log | [documentation/prompt_log.md](documentation/prompt_log.md) |

## Problem statements

**Descriptive.** Artists and A&Rs want to understand which musical characteristics are associated with hip-hop song popularity by examining Spotify popularity score (0–100) within the Spotify Tracks Dataset to inform artistic production decisions.

**Predictive.** On the day of recording, an artist or A&R wants two estimates from musical characteristics known or planned at that moment: the track's Spotify popularity score (0–100 points; regression problem) and whether it will reach a score of at least 58, the hip-hop median (yes or no; classification problem).

**Prescriptive.** Given a predetermined instrumental, a recording artist or A&R needs to determine which controllable musical characteristics to emphasize or de-emphasize to maximize predicted Spotify popularity score.

Proposal and viability scorecard: [documentation/proposal.md](documentation/proposal.md).

## Data

- **Source:** Spotify Tracks Dataset by Maharshi Pandya on Hugging Face, collected with the Spotify Web API. https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset (revision `635b034f69257814eff850a5c2b3346fe458134f`).
- **License:** labeled BSD by the publisher; full terms unverified, so the raw file is **not** stored in this repository. `scripts/scripts:01_download.R` downloads the exact file from the pinned revision and stops unless its SHA-256 is `b202fa49909b2d5cef71a04b1d21243cfeb36414535f2ca9272aa646721177bd`.
- **Unit of observation:** one unique track labeled hip-hop (991 tracks, 22 variables after cleaning).
- Full record: [documentation/data_provenance.md](documentation/data_provenance.md).

## Software

R 4.6.1 with ggplot2 4.0.3, plotly 4.12.1, htmlwidgets 1.6.4, colorspace 2.1.4, jsonlite 2.0.0 and renv 1.3.1 (also checked: tidyverse 2.0.0, janitor 2.2.1). Exact versions: [renv.lock](renv.lock) and [documentation/software_versions.txt](documentation/software_versions.txt). Scripts 01 and 04 verify the checksum with the `shasum` command (macOS/Linux); on Windows script 01 falls back to the MD5 checksum. An internet connection is needed once, to download the data.

## How to reproduce everything (five steps)

1. Install R (4.6.1 or later) and RStudio.
2. Download this repository (green **Code** button → **Download ZIP**, then unzip) or clone it.
3. Open `buan314-370-project-yachkouri.Rproj` in RStudio.
4. In the Console run `install.packages("renv")` and then `renv::restore()` to install the recorded package versions.
5. Run `source("scripts/run_all.R")`. It downloads the raw data, runs every numbered script in a fresh R session, and rebuilds all processed data, tables, figures, the LaTeX numbers and the data inside `docs/index.html`. Expected run time: under one minute after the download (about 15 seconds on the author's laptop).

## Folder map

```
data/raw/            raw file and data dictionary (downloaded by script; not in Git)
data/processed/      hiphop_clean.csv (written by script 03)
documentation/       proposal, provenance, audit, codebook, wrangling log, EDA plan,
                     model plan, interactive plan, prompt log, postmortem, versions
scripts/             numbered scripts + run_all.R (master script)
output/tables/       every summary table and model result
output/figures/      every figure (PNG and PDF)
report/static/       LaTeX source for Overleaf (main.tex, sections/, tables/, figures/)
report/report.pdf    compiled static report
docs/index.html      interactive report (one hand-written HTML file; GitHub Pages)
presentation/        not required (presentation waived by the instructor)
CLAUDE.md            standing rules for AI assistants in this project
scratch/             quick trials (not in Git)
```

## Script table

| Order | Script | What it does | Reads | Writes | Packages |
|---|---|---|---|---|---|
| 0 | `scripts/00_setup.R` | Checks R, Git and packages (installs only missing ones); creates folders; sets Git ignore rules | – | project folders, `.gitignore` | base |
| 1 | `scripts/scripts:01_download.R` | Downloads the raw CSV from the pinned revision if absent; verifies size, rows, checksum | Hugging Face | `data/raw/dataset.csv` | tools |
| 2 | `scripts/scripts:02_inspect.R` | Read-only inspection, preliminary correlation screen, raw data audit | `data/raw/dataset.csv` | `documentation/data_audit.md` | base |
| 3 | `scripts/scripts:03_clean.R` | Applies the approved cleaning steps with row accounting | raw CSV | `data/processed/hiphop_clean.csv`, `documentation/wrangling_log.md/.csv` | tools |
| 4 | `scripts/scripts:04_documentation.R` | Codebook, range audit, time-signature decision, provenance record, data dictionary download | processed CSV, raw CSV | `documentation/codebook.*`, `codebook_range_audit.csv`, `data_provenance.md`, `data/raw/README.md` | tools |
| 5 | `scripts/scripts:05_validate.R` | 22 independent validation tests (changes nothing) | raw and processed CSV, codebook, wrangling log | `output/tables/validation_results.csv` | tools |
| 6 | `scripts/scripts:06_eda.R` | Exploration plan with student expectations and findings; 12 sub-question tables; correlation matrix and heat map | processed CSV | `documentation/eda_plan.*`, `output/tables/eda_q*.csv`, `output/figures/eda_q12_correlation_heatmap.png` | ggplot2 |
| 7 | `scripts/scripts:07_figure_style.R` | Shared theme and fixed color for every category; palette preview with color-vision simulation | – | `docs/figure_palette.csv`, `output/figures/palette_preview.png` | ggplot2, colorspace |
| 8 | `scripts/scripts:08_figures.R` | Six report figures (histogram, box plot, scatter, faceted scatter, grouped bars, heat map); scratch trials | processed CSV, style script | `output/figures/figure_q*.png/.pdf`, `output/tables/figure_q*.csv`, `documentation/interactive_plan.md` | ggplot2, plotly, htmlwidgets |
| 9 | `scripts/09_models.R` | Fits the two OLS models; estimates, equations, fit, classification table, hand checks, scenarios, 3 diagnostic figures | processed CSV, style script | `output/tables/model*.csv/.txt`, `output/figures/figure_m*.png/.pdf` | ggplot2 |
| 10 | `scripts/10_report_tables.R` | Writes every number and table the LaTeX report uses; inserts student interpretations; copies figures | `output/tables`, `documentation` | `report/static/numbers.tex`, `report/static/tables/*.tex`, `report/static/figures/*.pdf`, `output/tables/report_numbers.csv` | base |
| 11 | `scripts/11_export_html_data.R` | Writes the page data block into the interactive report and checks it against the tables | processed CSV, `output/tables`, `documentation` | `docs/index.html` (data block), `output/tables/html_data_check.csv` | jsonlite |
| 12 | `scripts/12_software_versions.R` | Records R and package versions | – | `renv.lock`, `documentation/software_versions.txt` | renv |
| – | `scripts/run_all.R` | Master script: runs 00–12 in order, each in a clean session, and logs timing | – | `output/run_logs/` | base |

Some script names begin with `scripts:` because that is how they were saved; the master script uses the exact names.

## Updating the student-written text

Interpretations, recommendations and limitations are written by the student in [documentation/student_interpretations.md](documentation/student_interpretations.md). Rerunning `scripts/run_all.R` places that text in both the LaTeX report and the interactive report.

## AI-use statement

This project used ChatGPT (problem framing, data inspection, and the R scripts for cleaning, documentation, exploration and figures, 16–18 December 2026) and Claude Code (Claude Opus 5.5: modeling script, replication package, LaTeX report and interactive HTML report, 18 December 2026). The student chose the question, data, scope, every cleaning decision, the model predictors and their expected directions, and wrote all interpretations. AI output was checked by running every script and comparing numbers with console output, by independent COUNTIFS spreadsheet checks ([spreadsheet_verification.xlsx](spreadsheet_verification.xlsx)), by a validation script, and by hand-verifying model predictions from the fitted equations. Every prompt is recorded in [documentation/prompt_log.md](documentation/prompt_log.md).
