# Data Provenance Record

## Source Information
- Dataset: Spotify Tracks Dataset
- Publisher: maharshipandya on Hugging Face
- Original measurements: Spotify Web API
- Collection and cleaning tools: Spotify Web API and Python
- Dataset page: https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset
- Download address: https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset/resolve/main/dataset.csv
- Versioned download address: https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset/resolve/635b034f69257814eff850a5c2b3346fe458134f/dataset.csv
- Repository revision: 635b034f69257814eff850a5c2b3346fe458134f
- Repository revision date: December 1, 2023
- Publisher license label: BSD

## Data Acquisition
- Downloaded during project session: December 16, 2026
- Exact original download time: not recorded separately; the local file modification time below is the time the file was written by the download script.
- Download script: scripts/01_download.R
- Local file modification time: 2026-12-16 19:44:42.93946

## Original File Verification
- File name: dataset.csv
- File size in bytes: 20118244
- MD5 checksum: e50a70711e823b75c8ebe231468f5faf
- SHA-256 checksum: b202fa49909b2d5cef71a04b1d21243cfeb36414535f2ca9272aa646721177bd
- SHA-256 matches the publisher's file.
- Original rows: 114000
- Original columns: 21
- Observed genres: 114

## Unit of Observation and Scope
- Raw dataset: One track-genre record per row.
- Cleaned dataset: One unique hip-hop track per row.
- Original hip-hop records: 1000
- Redundant hip-hop track records removed: 9
- Final hip-hop observations: 991
- Final variables: 22
- Numeric prediction target: Spotify popularity score.
- Binary prediction target: Popularity of at least 58.

## Known Limitations
- The dataset is not a census of all Spotify tracks.
- Collection method stated by the publisher: Spotify Web API and Python (dataset card, revision 635b034).
- Sampling procedure: not stated by the publisher (dataset card checked at revision 635b034).
- Data collection period: not stated by the publisher.
- Geographic coverage (Spotify market): not stated by the publisher.
- The publisher describes 125 genres, but the file contains 114.
- Popularity scores can change over time.
- Popularity is influenced by factors beyond musical characteristics.
- Eleven hip-hop tracks contain an unusual time signature code.
- The original values were retained but excluded as predictors.
- Explicit status False may also include unknown status.
- License: the dataset card gives only the label "bsd"; the BSD variant and full license text are not stated by the publisher.
- Observed associations do not establish causality.

## Supporting Documentation
- Data dictionary: https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset/resolve/635b034f69257814eff850a5c2b3346fe458134f/README.md
- Data dictionary MD5: 95f06c311ae74efacc813f72b2323e21
- Local data dictionary: data/raw/README.md
- Codebook: documentation/codebook.md
- Wrangling log: documentation/wrangling_log.md
- Validation results: output/tables/validation_results.csv

## Suggested Citation
maharshipandya. (n.d.). Spotify Tracks Dataset [Data set]. Hugging Face. https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset
