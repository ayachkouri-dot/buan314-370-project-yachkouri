# Student interpretations (write in your own words)

Write under each heading. Leave the `## key` lines exactly as they are.
Text inside <!-- --> is a hint and is ignored. Blank line = new paragraph.
After editing, rerun `scripts/run_all.R` (or scripts 10 and 11): your text is
placed into BOTH the LaTeX report and docs/index.html. An empty section shows
a red [STUDENT TO WRITE] marker in both reports.

## summary
<!-- Executive summary, at most 250 words: the problem, the data (991 hip-hop tracks), your three main findings with numbers, what the models can and cannot predict (Model 1 R-squared 0.174, RMSE 29.54 points; Model 2 accuracy 66.7% vs 51.3% baseline), and what you recommend. Numbers: output/tables/model_summary.csv -->

## model1_slopes
<!-- One sentence per slope, in points of popularity, "holding the other predictors fixed". Estimates (output/tables/model1_popularity_estimates.csv): explicit -14.818 points; acousticness +34.144 per 1.0 (= +3.41 per 0.1); danceability -45.468 per 1.0 (= -4.55 per 0.1); duration +0.114 per minute; mode (major vs minor) -1.738; energy +13.245 per 1.0 (= +1.32 per 0.1). -->

## model2_slopes
<!-- One sentence per slope in PERCENTAGE POINTS of probability (0.03 = 3 percentage points), holding the others fixed. Estimates (output/tables/model2_high_popularity_estimates.csv): explicit -0.2462 (-24.6 pp); acousticness +0.3660 per 1.0 (+3.7 pp per 0.1); danceability -0.6496 per 1.0 (-6.5 pp per 0.1); duration +0.0166 per minute (+1.7 pp); mode -0.0657 (-6.6 pp); energy +0.1045 per 1.0 (+1.0 pp per 0.1). All six signs matched your pre-fit expectations (output/tables/model_expected_vs_observed.csv). -->

## model_reading
<!-- Your reading of the fit and the three scenarios (explicit 25.7 pts / 33.8%; non-explicit 40.6 pts / 58.4%; acoustic-leaning 49.7 pts / 69.5%): what an artist or A&R can and cannot take from them. Say fit was measured on the same rows used to fit; use association language. -->

## findings
<!-- Findings and recommendations: answer the descriptive statement (which characteristics go with higher popularity, with numbers), what the models add, and what an artist or A&R should do or look at next. No causal claims. -->

## limitations
<!-- Coverage (collection period/sampling unpublished; dataset's own hip-hop label); who/what is missing (marketing, artist following, release date, playlists); measurement (popularity changes over time; "not explicit" includes unknown; audio features describe the finished track, not beat vs vocals); the 283 zero scores and how they moved results (gap 21.16 -> 4.87); description cannot establish causation; models judged on the rows they were fitted to; 4 probabilities above 1. -->

## next_steps
<!-- How predictions could be tested and improved in BUAN 381 (e.g., holding out tracks, models designed for yes/no targets). -->

## prescriptive_data
<!-- What further data the prescriptive problem (fixed instrumental) would need, e.g., separate vocal and beat measurements, session-level data, marketing/release information. -->

## ai_statement
This project used ChatGPT (problem framing, data inspection, and the R scripts for cleaning, documentation, exploration and figures, 16 to 18 December 2026) and Claude Code (Claude Opus 5.5: the modeling script, replication package, LaTeX report and interactive HTML report, 18 December 2026). I chose the question, the data, the scope, every cleaning decision, the model predictors and their expected directions, and I wrote all interpretations. I checked the AI's work by running every script and comparing its numbers with the console output, by verifying two counts independently with COUNTIFS in a spreadsheet, with a validation script, and by checking model predictions by hand against the fitted equations. Every prompt is recorded in documentation/prompt_log.md.
<!-- DRAFT written by Claude for you to review: edit it into your own words. -->
