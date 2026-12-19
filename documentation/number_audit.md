# Number audit of the static and interactive reports (Prompts 10.2 and 11.5)

Audited 2026-12-18 by Claude Code; rerun after the student adds text.

## Method

- Every number in the LaTeX section files is a macro from report/static/numbers.tex or a cell of report/static/tables/*.tex, both written by scripts/10_report_tables.R from output/tables/*.csv, documentation/wrangling_log.csv, documentation/codebook.csv and documentation/data_provenance.md. Source of each macro: see the line in scripts/10_report_tables.R that creates it.
- A search of report/static/sections/*.tex for digits typed directly found only: scale bounds (0–100 points, 0–1 indexes), sub-question labels (Q1–Q12), the 0.5 classification cutoff, the band limits 10 and 54 used to define \NMidScores, figure widths, and the dataset publication year in the citation. None is a result.
- The student's EDA findings are quoted verbatim; each number in them was checked against output/tables (38.08, 58, −0.188, 51.3% = 508/991, IQRs 0.145/0.228/0.334, tempo 63–214 BPM, 31.7%, 90 of 508, 52.1%, 297 of 508, 23.63 vs 44.79, −0.276, +0.277, +0.109, +0.070/−0.094/+0.070, 61.7% vs 28.7%, 57.6% vs 44.4%, −0.251 vs −0.170, 21.16 → 4.87, five changes ≥ 0.10, −0.303). All match after rounding.
- The interactive report fills every number from the same table (output/tables/report_numbers.csv) through the data block; scripts/11_export_html_data.R checks six page values against output/tables (output/tables/html_data_check.csv: all match).

## Results

- Numbers that do not match their source: none.
- Numbers with no source: none.
- Addresses the interactive page loads from the internet: none (no `src=`/`href=` to external scripts, styles, fonts or images; the only external addresses are ordinary links to the repository and PDF).

Not yet audited: text the student has still to write in documentation/student_interpretations.md.
