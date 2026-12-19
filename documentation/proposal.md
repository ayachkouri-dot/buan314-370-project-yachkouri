# Project Proposal: Musical Characteristics and Spotify Popularity of Hip-Hop Tracks

Student: Adam Yachkouri · BUAN 314-370

## Three business problem statements (student-authored)

The statements below come from the student's own drafts recorded in documentation/prompt_log.md (2026-12-16), with "rap" replaced by "hip-hop" after the student approved that scope change. Wording edits the student has not yet confirmed are marked.

**Descriptive.** Artists and A&Rs want to understand which musical characteristics are associated with hip-hop song popularity by examining Spotify popularity score (0–100) within the Spotify Tracks Dataset to inform artistic production decisions.

**Predictive.** On the day of recording, an artist or A&R wants two estimates from musical characteristics known or planned at that moment: the track's Spotify popularity score (0–100 points; regression problem) and whether it will reach a score of at least 58, the hip-hop median (yes or no; classification problem). <!-- [STUDENT: confirm this is your final wording; built from your 2026-12-16 draft plus the approved median target.] -->

**Prescriptive.** Given a predetermined instrumental, a recording artist or A&R needs to determine which controllable musical characteristics to emphasize or de-emphasize to maximize predicted Spotify popularity score.

| Part | Descriptive | Predictive | Prescriptive |
|---|---|---|---|
| Decision-maker | Artists and A&Rs | Artist or A&R | Recording artist or A&R |
| Decision or need | Inform artistic production decisions | Estimate popularity on recording day | Which controllable characteristics to emphasize or de-emphasize |
| Outcome measure | Spotify popularity score (0–100) | Popularity score (points); popularity ≥ 58 (yes/no) | Predicted popularity score (objective: maximize) |
| Scope | One unique hip-hop track in the Spotify Tracks Dataset (991 tracks) | Same | Same; constraint: the instrumental is fixed |
| Value | Know which characteristics go with higher popularity | Set expectations before release | Choose vocal/arrangement emphasis under a fixed beat |

## Data source

Spotify Tracks Dataset, published by maharshipandya on Hugging Face (revision 635b034f69257814eff850a5c2b3346fe458134f), collected with the Spotify Web API. Full record: documentation/data_provenance.md.

## Viability scorecard (final, cleaned data)

The provisional scorecard from 2026-12-16 is kept in documentation/viability_screen.md. Each concern there was resolved as follows.

| Criterion | Status | Evidence or resolution |
|---|---|---|
| Access | Pass | Downloaded by the student with scripts/01_download.R; SHA-256 matches the publisher's file. |
| License | Pass (concern noted) | Publisher label: BSD. Full terms UNVERIFIED, so the raw file is kept out of the repository and a download script is shipped instead (course rule: this is a pass). |
| Relevance | Pass | Contains the outcome (popularity), both targets (popularity; popularity ≥ 58) and plausible drivers (explicit status, acousticness, danceability and others). |
| Granularity | Pass | After removing 9 redundant IDs, one row = one unique hip-hop track. |
| Size | Pass | 991 tracks (≥ 500). |
| Variable mix | Pass | 13 numeric musical variables; categorical explicit status and mode, both two-category. |
| Correlation | Pass | Popularity: explicit −0.303, acousticness +0.277, danceability −0.276. High popularity (≥ 58): explicit −0.308, danceability −0.263, acousticness +0.229. Source: output/tables/eda_q12_popularity_correlations.csv. |
| Documentation | Pass | Publisher data dictionary saved as data/raw/README.md; codebook in documentation/codebook.md. |
| Provenance | Pass (concern noted) | Publisher and API named; collection period and sampling procedure not published (recorded as limitations). |
| Privacy and ethics | Pass | Public artist and track metadata only; no personal contact details. |
| Room to grow | Concern | Controllable characteristics exist, but measures describe finished tracks and cannot separate beat from vocals; isolated stems or session data would be needed for the prescriptive problem. |

Decision: go (student approved hip-hop scope, median target and cleaning plan; see documentation/prompt_log.md).
