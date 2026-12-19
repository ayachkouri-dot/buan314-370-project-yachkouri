# Interactive Report Plan

Decision-makers: Recording artists and A&Rs.

| Figure | EDA question | Format | Interaction and purpose | Data required |
|---|---|---|---|---|
| Popularity histogram | Q1 | Interactive | Hover to see exact popularity frequencies | Popularity frequency table |
| Explicit status box plot | Q4 | Static | Compare distributions and group means | Explicit status and popularity |
| Acousticness scatter plot | Q6 | Interactive | Hover to identify tracks and toggle explicit-status groups | Track name, artist, acousticness, popularity, explicit status |
| Faceted danceability scatter plot | Q10 | Static | Compare relationships using identical axes | Danceability, popularity, explicit status |
| Sensitivity bar chart | Q11 | Static | Compare means with and without zero scores | Sensitivity summary table |
| Correlation heat map | Q12 | Interactive | Hover to inspect exact pairwise correlations | Correlation matrix |
| Model 1 predicted vs actual | Models | Interactive | Hover to see each track's actual score, prediction and error; toggle explicit-status groups to see that explicit tracks are predicted low | Fitted values, track name, artist |
| Model 1 prediction errors | Models | Static | Show the two bands of errors; no interaction needed | Fitted values |
| Model 2 predicted probability by actual class | Models | Static | Compare the two histograms against the 0.5 cutoff | Predicted probabilities, actual class |
| Musical characteristics explorer | Q5-Q12 | Interactive | Select a musical characteristic and explicit-status group; update scatter plot, correlation, average popularity and track count | Cleaned hip-hop dataset |

## Explorer controls

- Control 1: Musical characteristic. Default: acousticness.
- Control 2: Explicit-status group. Default: all tracks.
- Optional third control: minimum popularity slider. Default: 0 (setting it to 1 repeats the zero-score sensitivity check of Q11).
- Updated information: Scatter plot, Pearson correlation, mean popularity, mean of the characteristic and sample size.
- If a selection leaves fewer than 3 tracks, a message replaces the chart.

## Reason for each interaction

- Histogram: exact counts at single scores (for example the 283 zeros) are hard to read off bar heights.
- Acousticness scatter: 991 overlapping points; hover names the track and toggling shows each group's pattern (Q6).
- Heat map: 169 small cells; hover gives the exact pair and value without squinting at labels.
- Model 1 predicted vs actual: hover shows which tracks the model misses most; toggling isolates explicit tracks.
- The box plot, faceted scatter, sensitivity bars, error plot and probability histograms are static because their comparison is already direct on screen.

## Data limits

Track-level views contain no more than 991 observations.
The correlation matrix contains 169 cells.
All six EDA figures and the three model figures are included (nine figures).
No sampling is necessary.

The final HTML report will recreate the visualizations
using CSS and JavaScript rather than embedding static PNG files.
