# =====================================================
# 04_documentation.R
# PURPOSE: Document the dataset and its origins
# =====================================================


# =====================================================
# SECTION 1: IMPORT THE CLEANED DATASET
# =====================================================

# Import the dataset created during data cleaning

hiphop_clean <- read.csv("data/processed/hiphop_clean.csv")

# Confirm the dimensions of the cleaned dataset

print(dim(hiphop_clean))


# =====================================================
# SECTION 2: DEFINE EACH VARIABLE
# =====================================================

# Create a codebook containing variable names,
# descriptions, types, units and allowed values

codebook <- read.table(
  text = "
track_id|Unique Spotify track identifier|Identifier|None|Unique text
artists|Performing artists|Categorical|None|Text
album_name|Name of the album|Categorical|None|Text
track_name|Name of the track|Categorical|None|Text
popularity|Spotify popularity score|Numeric|Points|0 to 100
duration_ms|Track duration|Numeric|Milliseconds|Greater than 0
explicit|Whether the track contains explicit content|Binary|None|True or False
danceability|Suitability of the track for dancing|Numeric|Index|0 to 1
energy|Perceived intensity and activity|Numeric|Index|0 to 1
key|Estimated musical key|Categorical|Pitch class|-1 to 11
loudness|Overall track loudness|Numeric|Decibels|Typically -60 to 0
mode|Major or minor musical mode|Binary|None|0 or 1
speechiness|Presence of spoken words|Numeric|Index|0 to 1
acousticness|Confidence that a track is acoustic|Numeric|Index|0 to 1
instrumentalness|Likelihood of absence of vocals|Numeric|Index|0 to 1
liveness|Likelihood of a live audience|Numeric|Index|0 to 1
valence|Musical positivity|Numeric|Index|0 to 1
tempo|Estimated musical tempo|Numeric|Beats per minute|Greater than 0
time_signature|Estimated musical time signature|Categorical|Beats per measure|Documented range 3 to 7
track_genre|Genre assigned to the track|Categorical|None|hip-hop
duration_minutes|Track duration in minutes|Numeric|Minutes|Greater than 0
high_popularity|Median-based popularity classification|Binary|None|0 or 1
",
  sep = "|",
  header = FALSE,
  quote = "",
  stringsAsFactors = FALSE,
  col.names = c(
    "Variable",
    "Description",
    "Type",
    "Units",
    "Allowed_values"
  )
)


# =====================================================
# SECTION 3: CALCULATE MISSINGNESS
# =====================================================

# Calculate the percentage of missing observations
# for every variable in the cleaned dataset

codebook$Missing_percent <- sapply(
  codebook$Variable,
  function(variable) {
    mean(is.na(hiphop_clean[[variable]])) * 100
  }
)


# =====================================================
# SECTION 4: DOCUMENT VARIABLE ORIGINS
# =====================================================

# Most variables retain their original column names

codebook$Raw_column <- codebook$Variable

# Identify the original columns used to create
# our two additional variables

codebook$Raw_column[
  codebook$Variable == "duration_minutes"
] <- "duration_ms"

codebook$Raw_column[
  codebook$Variable == "high_popularity"
] <- "popularity"


# =====================================================
# SECTION 5: DOCUMENT TRANSFORMATIONS
# =====================================================

# By default, original variable values were unchanged

codebook$Transformation <- "None"

# Document the genre filter

codebook$Transformation[
  codebook$Variable == "track_genre"
] <- "Filtered to hip-hop"

# Document the duration conversion

codebook$Transformation[
  codebook$Variable == "duration_minutes"
] <- "duration_ms divided by 60000"

# Document the binary popularity target

codebook$Transformation[
  codebook$Variable == "high_popularity"
] <- "1 if popularity is at least 58; otherwise 0"


# =====================================================
# SECTION 6: ADD IMPORTANT VARIABLE NOTES
# =====================================================

codebook$Notes <- ""

codebook$Notes[
  codebook$Variable == "popularity"
] <- "Numeric prediction target; zero scores retained"

codebook$Notes[
  codebook$Variable == "high_popularity"
] <- "Binary prediction target"

codebook$Notes[
  codebook$Variable == "instrumentalness"
] <- "No instrumentalness cutoff applied"

codebook$Notes[
  codebook$Variable == "mode"
] <- "0 = minor; 1 = major"

codebook$Notes[
  codebook$Variable == "key"
] <- "Pitch class encoding; -1 indicates no detected key"

codebook$Notes[
  codebook$Variable == "time_signature"
] <- "Observed code 1 retained; outside documented range"


# =====================================================
# SECTION 7: VERIFY CODEBOOK COMPLETENESS
# =====================================================

# Confirm that every dataset column has a codebook entry

stopifnot(
  nrow(codebook) == ncol(hiphop_clean),
  !anyDuplicated(codebook$Variable),
  setequal(codebook$Variable, names(hiphop_clean))
)

# Display the number of documented variables

print(nrow(codebook))

# Open the completed codebook for review

if (interactive()) View(codebook)  # opens viewer only in RStudio, skipped by run_all.R


# =====================================================
# SECTION 8: SAVE THE CODEBOOK
# =====================================================

# Save a CSV version for future analysis

write.csv(
  codebook,
  "documentation/codebook.csv",
  row.names = FALSE
)

# Convert the codebook into a Markdown table
# for the professor's required documentation format

markdown_header <- paste(
  "|",
  paste(names(codebook), collapse = " | "),
  "|"
)

markdown_separator <- paste(
  "|",
  paste(rep("---", ncol(codebook)), collapse = " | "),
  "|"
)

markdown_rows <- apply(
  codebook,
  1,
  function(row) paste(
    "|",
    paste(row, collapse = " | "),
    "|"
  )
)

# Save the Markdown codebook

writeLines(
  c(
    "# Hip-Hop Dataset Codebook",
    "",
    markdown_header,
    markdown_separator,
    markdown_rows
  ),
  "documentation/codebook.md"
)

# Confirm that the Markdown file was created

file.exists("documentation/codebook.md")
# =====================================================
# SECTION 9: CHECK VARIABLE RANGES
# =====================================================

# Identify musical characteristics measured
# on a scale from 0 to 1

bounded_variables <- c(
  "danceability",
  "energy",
  "speechiness",
  "acousticness",
  "instrumentalness",
  "liveness",
  "valence"
)

# Count observations outside the allowed range
# for each musical characteristic

range_violations <- sapply(
  hiphop_clean[, bounded_variables],
  function(x) {
    sum(x < 0 | x > 1, na.rm = TRUE)
  }
)

# Check the remaining numeric and categorical variables

additional_checks <- c(
  popularity = sum(
    !(hiphop_clean$popularity %in% 0:100)
  ),
  
  duration_ms = sum(
    hiphop_clean$duration_ms <= 0
  ),
  
  duration_minutes = sum(
    hiphop_clean$duration_minutes <= 0
  ),
  
  tempo = sum(
    hiphop_clean$tempo <= 0
  ),
  
  loudness = sum(
    hiphop_clean$loudness < -60 |
      hiphop_clean$loudness > 0
  ),
  
  mode = sum(
    !(hiphop_clean$mode %in% c(0, 1))
  ),
  
  key = sum(
    !(hiphop_clean$key %in% -1:11)
  ),
  
  explicit = sum(
    !(hiphop_clean$explicit %in% c("True", "False"))
  ),
  
  time_signature = sum(
    !(hiphop_clean$time_signature %in% 3:7)
  ),
  
  high_popularity = sum(
    !(hiphop_clean$high_popularity %in% c(0, 1))
  ),
  
  track_genre = sum(
    hiphop_clean$track_genre != "hip-hop"
  )
)

# Combine all range check results

all_violations <- c(
  range_violations,
  additional_checks
)

# Display the number of flagged values per variable

print(all_violations)


# =====================================================
# SECTION 10: INVESTIGATE UNUSUAL VALUES
# =====================================================

# Display the frequency of each time signature

table(hiphop_clean$time_signature)

# Identify tracks outside the documented range
# without deleting or modifying them

unusual_tracks <- subset(
  hiphop_clean,
  !(time_signature %in% 3:7),
  select = c(
    track_id,
    artists,
    track_name,
    time_signature
  )
)

# Display the unusual tracks

if (interactive()) View(unusual_tracks)  # opens viewer only in RStudio, skipped by run_all.R


# =====================================================
# SECTION 11: SAVE THE RANGE AUDIT
# =====================================================

# Create a table recording the validation results

range_audit <- data.frame(
  Variable = names(all_violations),
  Flagged_values = as.integer(all_violations)
)

# Save the audit for documentation and reproducibility

write.csv(
  range_audit,
  "documentation/codebook_range_audit.csv",
  row.names = FALSE
)

# Verify that the audit was saved

file.exists("documentation/codebook_range_audit.csv")
# =====================================================
# SECTION 12: DOCUMENT APPROVED TIME SIGNATURE DECISION
# =====================================================

# Record the approved handling of unusual time signatures

codebook$Notes[
  codebook$Variable == "time_signature"
] <- paste(
  "11 tracks contain code 1, outside documented range.",
  "Meaning of code 1 is uncertain.",
  "Original values and all tracks retained.",
  "Excluded from regression models.",
  "Decision approved by student."
)


# =====================================================
# SECTION 13: DOCUMENT OBSERVED VARIABLE RANGES
# =====================================================

# Calculate the actual values or ranges observed
# in our cleaned dataset

codebook$Observed_values <- sapply(
  codebook$Variable,
  function(variable) {
    
    x <- hiphop_clean[[variable]]
    
    # Display the categories for categorical variables
    
    if (variable %in% c(
      "key",
      "mode",
      "time_signature",
      "explicit",
      "track_genre",
      "high_popularity"
    )) {
      
      paste(sort(unique(x)), collapse = ", ")
      
      # Display the minimum and maximum for numeric variables
      
    } else if (is.numeric(x)) {
      
      paste(
        round(min(x, na.rm = TRUE), 4),
        "to",
        round(max(x, na.rm = TRUE), 4)
      )
      
      # Count distinct values for text variables
      
    } else {
      
      paste(length(unique(x)), "unique values")
      
    }
  }
)


# =====================================================
# SECTION 14: DOCUMENT DEFINITION SOURCES
# =====================================================

# Original variables are defined using the publisher's
# data dictionary available on Hugging Face

codebook$Definition_source <- paste0(
  "https://huggingface.co/datasets/",
  "maharshipandya/spotify-tracks-dataset"
)

# Identify variables that we created ourselves

codebook$Definition_source[
  codebook$Variable %in% c(
    "duration_minutes",
    "high_popularity"
  )
] <- "Researcher-defined in scripts/03_clean.R"


# =====================================================
# SECTION 15: SAVE THE FINALIZED CODEBOOK
# =====================================================

# Save the updated CSV file

write.csv(
  codebook,
  "documentation/codebook.csv",
  row.names = FALSE
)

# Rebuild the Markdown table with the new information

markdown_header <- paste(
  "|",
  paste(names(codebook), collapse = " | "),
  "|"
)

markdown_separator <- paste(
  "|",
  paste(rep("---", ncol(codebook)), collapse = " | "),
  "|"
)

markdown_rows <- apply(
  codebook,
  1,
  function(row) paste(
    "|",
    paste(row, collapse = " | "),
    "|"
  )
)

# Save the updated Markdown documentation

writeLines(
  c(
    "# Hip-Hop Dataset Codebook",
    "",
    markdown_header,
    markdown_separator,
    markdown_rows
  ),
  "documentation/codebook.md"
)


# =====================================================
# SECTION 16: VERIFY FINALIZED CODEBOOK
# =====================================================

# Confirm that all 22 variables remain documented

print(nrow(codebook))

# Confirm that the dataset still contains 991 tracks

print(dim(hiphop_clean))

# Display the finalized codebook for manual review

if (interactive()) View(codebook)  # opens viewer only in RStudio, skipped by run_all.R
# =====================================================
# SECTION 17: DOCUMENT THE ORIGINAL DATA SOURCE
# =====================================================

# Record the publisher's dataset address

source_page <- paste0(
  "https://huggingface.co/datasets/",
  "maharshipandya/spotify-tracks-dataset"
)

# Record the download address

download_url <- paste0(
  source_page,
  "/resolve/main/dataset.csv"
)

# Record the published repository revision

source_revision <- "635b034f69257814eff850a5c2b3346fe458134f"

# Create a version-specific download address
# This allows future researchers to retrieve this version

versioned_url <- paste0(
  source_page,
  "/resolve/",
  source_revision,
  "/dataset.csv"
)


# =====================================================
# SECTION 18: VERIFY THE ORIGINAL FILE
# =====================================================

# Identify and import the original dataset

raw_path <- "data/raw/dataset.csv"

spotify_raw <- read.csv(raw_path)

# Calculate the original file size in bytes

raw_size <- file.info(raw_path)$size

# Calculate the MD5 fingerprint

raw_md5 <- unname(tools::md5sum(raw_path))

# Calculate the SHA-256 fingerprint using macOS

sha_output <- system2(
  "shasum",
  args = c("-a", "256", shQuote(raw_path)),
  stdout = TRUE
)

raw_sha256 <- strsplit(
  sha_output[1],
  "[[:space:]]+"
)[[1]][1]

# Compare against the publisher's SHA-256 fingerprint

publisher_sha256 <- paste0(
  "b202fa49909b2d5cef71a04b1d21243c",
  "feb36414535f2ca9272aa646721177bd"
)

stopifnot(raw_sha256 == publisher_sha256)

# Verify that the original row count matches the source

stopifnot(nrow(spotify_raw) == 114000)

# Display the original dataset dimensions

print(dim(spotify_raw))

# Count the number of genres actually present

genre_count <- length(unique(spotify_raw$track_genre))

print(genre_count)


# =====================================================
# SECTION 19: PRESERVE THE PUBLISHER'S DATA DICTIONARY
# =====================================================

# Construct the address of the original documentation

dictionary_url <- paste0(
  source_page,
  "/resolve/",
  source_revision,
  "/README.md"
)

# Download the documentation if it does not already exist

if (!file.exists("data/raw/README.md")) {
  
  download.file(
    dictionary_url,
    "data/raw/README.md",
    mode = "wb"
  )
}

# Calculate the documentation file's fingerprint

dictionary_md5 <- unname(
  tools::md5sum("data/raw/README.md")
)


# =====================================================
# SECTION 20: CREATE THE PROVENANCE RECORD
# =====================================================

# Record the history, source, limitations and file facts

provenance <- c(
  
  "# Data Provenance Record",
  
  "",
  "## Source Information",
  
  "- Dataset: Spotify Tracks Dataset",
  "- Publisher: maharshipandya on Hugging Face",
  "- Original measurements: Spotify Web API",
  "- Collection and cleaning tools: Spotify Web API and Python",
  paste("- Dataset page:", source_page),
  paste("- Download address:", download_url),
  paste("- Versioned download address:", versioned_url),
  paste("- Repository revision:", source_revision),
  "- Repository revision date: December 1, 2023",
  "- Publisher license label: BSD",
  
  "",
  "## Data Acquisition",
  
  "- Downloaded during project session: December 16, 2026",
  "- Exact original download time: not recorded separately; the local file modification time below is the time the file was written by the download script.",
  "- Download script: scripts/01_download.R",
  paste(
    "- Local file modification time:",
    file.info(raw_path)$mtime
  ),
  
  "",
  "## Original File Verification",
  
  paste("- File name:", basename(raw_path)),
  paste("- File size in bytes:", raw_size),
  paste("- MD5 checksum:", raw_md5),
  paste("- SHA-256 checksum:", raw_sha256),
  "- SHA-256 matches the publisher's file.",
  paste("- Original rows:", nrow(spotify_raw)),
  paste("- Original columns:", ncol(spotify_raw)),
  paste("- Observed genres:", genre_count),
  
  "",
  "## Unit of Observation and Scope",
  
  "- Raw dataset: One track-genre record per row.",
  "- Cleaned dataset: One unique hip-hop track per row.",
  "- Original hip-hop records: 1000",
  "- Redundant hip-hop track records removed: 9",
  "- Final hip-hop observations: 991",
  "- Final variables: 22",
  "- Numeric prediction target: Spotify popularity score.",
  "- Binary prediction target: Popularity of at least 58.",
  
  "",
  "## Known Limitations",
  
  "- The dataset is not a census of all Spotify tracks.",
  "- Collection method stated by the publisher: Spotify Web API and Python (dataset card, revision 635b034).",
  "- Sampling procedure: not stated by the publisher (dataset card checked at revision 635b034).",
  "- Data collection period: not stated by the publisher.",
  "- Geographic coverage (Spotify market): not stated by the publisher.",
  "- The publisher describes 125 genres, but the file contains 114.",
  "- Popularity scores can change over time.",
  "- Popularity is influenced by factors beyond musical characteristics.",
  "- Eleven hip-hop tracks contain an unusual time signature code.",
  "- The original values were retained but excluded as predictors.",
  "- Explicit status False may also include unknown status.",
  "- License: the dataset card gives only the label \"bsd\"; the BSD variant and full license text are not stated by the publisher.",
  "- Observed associations do not establish causality.",
  
  "",
  "## Supporting Documentation",
  
  paste("- Data dictionary:", dictionary_url),
  paste("- Data dictionary MD5:", dictionary_md5),
  "- Local data dictionary: data/raw/README.md",
  "- Codebook: documentation/codebook.md",
  "- Wrangling log: documentation/wrangling_log.md",
  "- Validation results: output/tables/validation_results.csv",
  
  "",
  "## Suggested Citation",
  
  paste(
    "maharshipandya. (n.d.).",
    "Spotify Tracks Dataset [Data set].",
    "Hugging Face.",
    source_page
  )
)


# =====================================================
# SECTION 21: SAVE AND VERIFY PROVENANCE
# =====================================================

# Save the completed provenance record

writeLines(
  provenance,
  "documentation/data_provenance.md"
)

# Confirm that the documentation exists

file.exists("documentation/data_provenance.md")

# Display the first five original observations

head(spotify_raw, 5)