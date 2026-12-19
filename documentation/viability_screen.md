> **HISTORICAL DOCUMENT.** This preliminary screen was run on 2026-12-16 *before* formal cleaning, on 1,000 hip-hop rows with duplicates still present. It is kept as a record of the Part 2 viability gate. Final, cleaned-data figures are in documentation/proposal.md, documentation/eda_plan.md and output/tables/. Pending decisions listed at the end were all later resolved (see documentation/prompt_log.md).

# Preliminary dataset viability screen (read-only)
Date: 2026-12-16 (local user date). This is a preliminary screen, not an approved scorecard or cleaned dataset.

Source: Maharshi Pandya, Spotify Tracks Dataset, https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset
CSV: https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset/resolve/main/dataset.csv
Downloaded by assistant to scratch/dataset.csv; student still needs to download/verify personally.
Bytes: 20,118,244. SHA-256: b202fa49909b2d5cef71a04b1d21243cfeb36414535f2ca9272aa646721177bd.
Dataset card lists BSD and collection/cleaning using Spotify Web API and Python. Exact collection period, extraction parameters and downstream license scope not stated in inspected documentation. Dataset card states 125 genres, actual CSV contains 114.
Read-only inspection with pandas 2.2.3: 114,000 rows, 21 columns, 89,741 distinct track IDs. 24,259 rows beyond first occurrence of track ID globally. One missing value each in artist, album and track name; other columns have no NA. Raw file unchanged.

## Proposed scope (not yet approved)
Only rows with track_genre == hip-hop; no exact rap, trap or gangsta-rap label exists. Trip-hop is separate and is not proposed for inclusion. Hip-hop is a proxy, not proof of rap vocals; retain instrumentalness. 1,000 rows, 991 distinct track IDs, 18 rows in nine duplicate ID groups. All non-index columns agree within these groups. No missing values in this slice. No rows removed or processed file saved.

Popularity: mean 37.759, sample SD 32.551, median 58, Q1 0, Q3 63, range 0–99. 289 zeros (29%); zero is a documented valid score, not automatically missing. Need to explore why zeros are numerous; no unsupported recoding. Explicit true 319, false 681; false includes unknown per data dictionary. Mode: minor 521, major 479.

## Preliminary correlations (1,000 rows; duplicates not removed)
Pearson r with numeric popularity: explicit -0.304, acousticness +0.280, danceability -0.275 (binary explicit coded 1/0 in memory only).
Explicit false average score 44.539 (681 rows); true 23.285 (319 rows). Zero-share false 17.8%; true 52.7%. These differences do not establish causation.

Binary threshold screen:
| Threshold (inclusive) | Yes | No | Largest absolute r among screened audio predictors/binary categorical predictors |
|---|---:|---:|---|
| 70 | 134 | 866 | explicit +0.128 |
| 60 | 408 | 592 | explicit -0.206 |
| 58 (sample median) | 508 | 492 | explicit -0.309 |

At 58, danceability -0.262 and acousticness +0.232. Recommend a relative, median-based definition of higher popularity for balanced categories and clear interpretation, rather than searching cutoffs to maximize r. If student chooses a fixed 70 threshold, flag that current correlation screen does not meet course requirement. Final screen should be rerun after scope/duplicate decisions. Correlation does not prove causal effects. Predictor availability at recording day must be addressed, since measures describe finished tracks.

## Scorecard (provisional)
| Criterion | Status | Evidence or resolution |
|---|---|---|
| Access | Concern | Assistant downloaded public CSV; student must download and check. |
| License | Concern | Listed BSD; check license terms and upstream rights before redistribution. |
| Relevance | Concern | Song-level popularity and audio measures available; no isolated vocal/beat variables, no future outcome time. |
| Granularity | Concern | Track-genre rows; duplicate IDs in hip-hop slice require approved handling. |
| Size | Pass | 1,000 rows, 991 distinct track IDs. |
| Variable mix | Pass | Multiple numeric audio variables; explicit status and mode categorical. |
| Correlation | Concern | Numeric target passes preliminary ≥0.2 screen; proposed 70 binary cutoff does not. Median threshold is an alternative to be approved. |
| Documentation | Pass | Dataset card gives definitions; some collection metadata not provided. |
| Provenance | Concern | Publisher states Spotify API/Python; exact extraction date and method/query details not known. |
| Privacy and ethics | Concern | Public artist/track metadata, no direct contact details listed; exclude names from analytical exports as unnecessary and verify permission/terms. |
| Room to grow | Concern | Can propose recording choices under fixed instrumental, but finished-track measures cannot isolate beat and vocal contributions; further data needed. |

## Pending student decisions
1. Approve hip-hop as the dataset's observable proxy for rap.
2. Choose binary target definition (recommend sample median, subject to recomputation once cleaned).
3. Later approve duplicate handling and preserve zeros pending investigation.
4. Personally download and verify the raw CSV; review data source and documentation.
