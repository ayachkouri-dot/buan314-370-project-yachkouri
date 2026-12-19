# Standing rules for AI assistants in this project

These are the rules every AI assistant session in this repository follows
(BUAN 314-370 course project, Part 3). They restate the rules the student set
for ChatGPT and for Claude Code; see documentation/prompt_log.md.

## Data
- Never change, rename or delete anything in data/raw. scripts/scripts:01_download.R
  downloads the file at a pinned revision and checks its SHA-256.
- Never drop rows or columns, impute, or recode without the student's approval.
  Every approved cleaning step goes in documentation/wrangling_log.md with a
  reason and a row count.
- Do not guess what a column means; record it in documentation/codebook.md only
  from the publisher's documentation or the data.

## Code
- R only. Numbered scripts in scripts/, run in order by scripts/run_all.R.
- Every script has commented section headers.
- Do not rename the scripts whose names begin with `scripts:` without approval.
- No number in a report is typed by hand: scripts write the tables, numbers.tex
  and the data block in docs/index.html.

## Models
- Ordinary least squares only (linear regression and the linear probability
  model), on all processed rows, with no train/test split, no automatic predictor
  selection and no clipping of probabilities; 0.5 classification cutoff.
- Predictors and their expected directions are approved by the student before fitting.

## Authorship
- Do not interpret findings or write conclusions for the student. The student
  writes the problem statements, expectations, interpretations, recommendations,
  limitations, AI-use statement and postmortem; the assistant preserves that
  wording exactly.
- Log every AI interaction in documentation/prompt_log.md.

## Safety
- Ask before installing software, deleting files or creating anything on GitHub.
- No passwords, keys, tokens or personal information in any file. Commits use the
  student's GitHub noreply address. Never rewrite Git history.
