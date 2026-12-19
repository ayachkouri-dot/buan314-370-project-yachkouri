# Predictive Model Plan (Part 8)

Recorded 2026-12-18, **before any model was fitted**.

## Prediction moment and targets

- Moment of prediction: the day of recording.
- Regression problem: Spotify popularity score (0-100 points), `popularity`.
- Classification problem: `high_popularity`, coded 1 if popularity is at least the cleaned-data median of 58, otherwise 0 (linear probability model).
- Method: ordinary least squares on all 991 processed rows for both models; evaluated on the same rows. No split, no automatic selection, no transformation, no capping of predicted probabilities. Cutoff for classification: 0.5.

## Predictors approved by the student (same six in both models)

| Predictor | Type | Coding / reference category | Recording-day availability | Expected sign |
|---|---|---|---|---|
| explicit_binary | Categorical (0/1) | 1 = explicit; 0 = not explicit or unknown (reference) | Known: lyrics are written before recording | Negative |
| acousticness | Numeric, 0-1 index | - | Estimable from planned arrangement; measured on final track | Positive |
| danceability | Numeric, 0-1 index | - | Estimable from instrumental and delivery; measured on final track | Negative |
| duration_minutes | Numeric, minutes | - | Planned; final length set at mixing | Positive (slight) |
| mode | Categorical (0/1) | 1 = major; 0 = minor (reference) | Largely fixed by the chosen instrumental | Negative (minor expected higher) |
| energy | Numeric, 0-1 index | - | Estimable; measured on final track | Positive (weak) |

Leakage note: acousticness, danceability and energy are Spotify measurements of the *finished* track. On recording day they can only be planned or estimated, so predictions use intended values. time_signature is excluded (student decision, 2026-12-18). No pair of predictors is correlated above 0.8 in absolute value (largest: danceability and duration_minutes, -0.27; see output/tables/eda_q12_correlation_matrix.csv).

## Student's expected directions (verbatim, written before fitting)

1. Explicit status: I expect explicit tracks to have lower predicted popularity because non-explicit tracks may be able to reach a wider audience.
2. Acousticness: I expect more acoustic songs to have higher predicted popularity because acousticness had the strongest positive correlation with popularity in my EDA.
3. Danceability: I expect more danceable tracks to have lower predicted popularity because I believe music that emphasizes danceability is an oversaturated market, and my EDA showed a negative correlation.
4. Duration: I expect longer songs to have slightly higher predicted popularity because my EDA showed a weak positive correlation between song duration and popularity.
5. Musical mode: I expect minor-mode hip-hop songs to have higher predicted popularity because I believe minor mode aligns with the industry standard for hip-hop, and my EDA supported this expectation.
6. Energy: I expect higher-energy songs to have slightly higher predicted popularity, but I do not expect the relationship to be particularly strong because energy had a correlation of only +0.070 with popularity in my EDA.

## Scenario cases (approved by the student)

Values are computed from the processed data by scripts/09_models.R.

1. Typical explicit track: explicit = 1, minor mode, median acousticness, danceability, duration and energy.
2. Typical non-explicit track: same as case 1 but explicit = 0.
3. Acoustic-leaning non-explicit track: explicit = 0, minor mode, acousticness at the 75th percentile, danceability at the 25th percentile, median duration and energy.
