# =====================================================
# 02_inspect.R
# PURPOSE: Inspect the original Spotify dataset
# =====================================================


# =====================================================
# SECTION 1: IMPORT ORIGINAL DATA
# =====================================================

# Import the original CSV without modifying it

spotify_raw <- read.csv("data/raw/dataset.csv")


# =====================================================
# SECTION 2: INSPECT DATA STRUCTURE
# =====================================================

# Display the number of rows and columns

dim(spotify_raw)

# Display column names

names(spotify_raw)

# Display variable types and overall structure

str(spotify_raw)

# Display summary statistics

summary(spotify_raw)


# =====================================================
# SECTION 3: INSPECT GENRES
# =====================================================

# Count the number of tracks in each genre

table(spotify_raw$track_genre)

# Count the number of different genres

length(unique(spotify_raw$track_genre))


# =====================================================
# SECTION 4: INSPECT HIP-HOP OBSERVATIONS
# =====================================================

# Create a temporary subset containing hip-hop tracks
# The original dataset remains unchanged

hiphop_preview <- subset(
  spotify_raw,
  track_genre == "hip-hop"
)

# Check the number of hip-hop observations

nrow(hiphop_preview)

# Check the number of unique Spotify track IDs

length(unique(hiphop_preview$track_id))


# =====================================================
# SECTION 5: CHECK DATA QUALITY
# =====================================================

# Count missing values in each variable

colSums(is.na(hiphop_preview))

# Count repeated track IDs

sum(duplicated(hiphop_preview$track_id))

# Count tracks with a popularity score of zero

sum(hiphop_preview$popularity == 0)


# =====================================================
# SECTION 6: INSPECT POPULARITY
# =====================================================

# Summarize popularity scores for hip-hop tracks

summary(hiphop_preview$popularity)

# Calculate the standard deviation of popularity

sd(hiphop_preview$popularity)
# =====================================================
# SECTION 7: PREPARE VARIABLES FOR CORRELATION
# =====================================================

# Select numeric musical characteristics and mode
# Exclude identifiers and unordered category codes

correlation_data <- hiphop_preview[, c(
  "popularity",
  "duration_ms",
  "danceability",
  "energy",
  "loudness",
  "mode",
  "speechiness",
  "acousticness",
  "instrumentalness",
  "liveness",
  "valence",
  "tempo"
)]


# Convert explicit status from character text to 0 and 1
# 1 = marked explicit
# 0 = not marked explicit

correlation_data$explicit <- as.integer(
  hiphop_preview$explicit == "True"
)


# =====================================================
# SECTION 8: CORRELATION MATRIX
# =====================================================

# Calculate Pearson correlations between variables

correlation_matrix <- cor(
  correlation_data,
  use = "complete.obs"
)

# Display the correlation matrix rounded to two decimals

round(correlation_matrix, 2)


# =====================================================
# SECTION 9: CORRELATIONS WITH POPULARITY
# =====================================================

# Extract correlations with the popularity score

popularity_correlations <- correlation_matrix[, "popularity"]

# Exclude popularity's correlation with itself

popularity_correlations <- popularity_correlations[
  names(popularity_correlations) != "popularity"
]

# Sort correlations from strongest to weakest
# Use absolute values to measure relationship strength

popularity_correlations <- popularity_correlations[
  order(abs(popularity_correlations), decreasing = TRUE)
]

# Display the results

round(popularity_correlations, 3)
# =====================================================
# SECTION 10: DEFINE A PRELIMINARY BINARY TARGET
# =====================================================

# Calculate the median popularity score for hip-hop

popularity_threshold <- median(hiphop_preview$popularity)

# Display the threshold

popularity_threshold


# Create a temporary copy for classification analysis

binary_data <- correlation_data

# Classify tracks based on their popularity
# 1 = at or above the median
# 0 = below the median

binary_data$high_popularity <- as.integer(
  binary_data$popularity >= popularity_threshold
)


# Display the number of tracks in each category

table(binary_data$high_popularity)


# Remove the original numeric popularity score
# from this temporary correlation dataset
# Otherwise, the prediction would use the answer itself

binary_data$popularity <- NULL


# =====================================================
# SECTION 11: BINARY TARGET CORRELATIONS
# =====================================================

# Calculate correlations with the binary target

binary_correlations <- cor(
  binary_data,
  use = "complete.obs"
)[, "high_popularity"]


# Exclude the target's correlation with itself

binary_correlations <- binary_correlations[
  names(binary_correlations) != "high_popularity"
]


# Sort from strongest to weakest relationship

binary_correlations <- binary_correlations[
  order(abs(binary_correlations), decreasing = TRUE)
]

# Display the results

round(binary_correlations, 3)

# =====================================================
# SECTION 12: SAVE THE RAW DATA AUDIT (Prompt 5.1)
# =====================================================

# Profile every raw column and save it as documentation/data_audit.md
# Report only: nothing is fixed, dropped or saved as data here

audit_rows <- lapply(names(spotify_raw), function(col) {
  v <- spotify_raw[[col]]
  missing_share <- mean(is.na(v) | (is.character(v) & trimws(v) == ""))
  if (is.numeric(v)) {
    stats <- sprintf("min %s; median %s; mean %s; max %s",
                     signif(min(v, na.rm = TRUE), 4), signif(median(v, na.rm = TRUE), 4),
                     signif(mean(v, na.rm = TRUE), 4), signif(max(v, na.rm = TRUE), 4))
  } else {
    top <- sort(table(v), decreasing = TRUE)[1:3]
    stats <- paste0("most common: ", paste0(names(top), " (", top, ")", collapse = "; "))
  }
  data.frame(Column = col, Type = class(v)[1],
             Missing_percent = round(100 * missing_share, 3),
             Distinct_values = length(unique(v)), Summary = stats)
})
audit_table <- do.call(rbind, audit_rows)

hiphop_ids <- spotify_raw$track_id[spotify_raw$track_genre == "hip-hop"]

audit_problems <- c(
  paste0("- Track IDs repeated across the full file (rows beyond first occurrence): ",
         sum(duplicated(spotify_raw$track_id)), " (one track can carry several genre labels)."),
  paste0("- Track IDs repeated within hip-hop: ", sum(duplicated(hiphop_ids)),
         " redundant rows (all columns identical apart from the index; removed in step 2 of the wrangling log)."),
  paste0("- Missing text values in the full file: artists ", sum(is.na(spotify_raw$artists) | spotify_raw$artists == ""),
         ", album_name ", sum(is.na(spotify_raw$album_name) | spotify_raw$album_name == ""),
         ", track_name ", sum(is.na(spotify_raw$track_name) | spotify_raw$track_name == ""), " (none are hip-hop tracks)."),
  paste0("- Popularity scores of zero in hip-hop: ", sum(spotify_raw$popularity[spotify_raw$track_genre == "hip-hop"] == 0),
         " rows (valid documented score; retained)."),
  paste0("- time_signature values outside the documented 3-7 range in the full file: ",
         sum(!spotify_raw$time_signature %in% 3:7), " rows (codes 0 and 1)."),
  "- `explicit` is stored as text (True/False); False also covers unknown status per the data dictionary.",
  "- `X` (unnamed first column) is the original row index and is not described in the data dictionary.",
  paste0("- Genres described by the publisher: 125; genres observed in the file: ",
         length(unique(spotify_raw$track_genre)), ".")
)

audit_md <- c(
  "# Raw Data Audit",
  "",
  "Generated by scripts/02_inspect.R from data/raw/dataset.csv (read only; nothing changed).",
  "",
  paste0("Rows: ", nrow(spotify_raw), ". Columns: ", ncol(spotify_raw), "."),
  "",
  "## Column profile",
  "",
  "| Column | Type | Missing % | Distinct values | Summary |",
  "|---|---|---|---|---|",
  paste0("| ", audit_table$Column, " | ", audit_table$Type, " | ", audit_table$Missing_percent,
         " | ", audit_table$Distinct_values, " | ", audit_table$Summary, " |"),
  "",
  "## Problems found (with counts)",
  "",
  audit_problems,
  "",
  "How each problem was handled is recorded in documentation/wrangling_log.md and documentation/codebook.md."
)

writeLines(audit_md, "documentation/data_audit.md")
file.exists("documentation/data_audit.md")
