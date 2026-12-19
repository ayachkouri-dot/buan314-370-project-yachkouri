# =====================================================
# 03_clean.R
# PURPOSE: Create the cleaned hip-hop research dataset
# =====================================================


# =====================================================
# SECTION 1: IMPORT THE ORIGINAL DATASET
# =====================================================

# Import the untouched original dataset

spotify_raw <- read.csv("data/raw/dataset.csv")

# Record the starting number of rows

original_rows <- nrow(spotify_raw)

# Record the original file checksum to verify
# that the raw data remains unchanged

raw_checksum <- tools::md5sum("data/raw/dataset.csv")


# =====================================================
# SECTION 2: FILTER FOR HIP-HOP
# =====================================================

# Retain only songs classified as hip-hop
# This defines our research population

hiphop_clean <- subset(
  spotify_raw,
  track_genre == "hip-hop"
)

# Record the number of remaining rows

hiphop_rows <- nrow(hiphop_clean)

print(hiphop_rows)


# =====================================================
# SECTION 3: VERIFY AND REMOVE DUPLICATE TRACKS
# =====================================================

# Identify repeated track IDs

duplicate_count <- sum(
  duplicated(hiphop_clean$track_id)
)

print(duplicate_count)

# Compare records using every column except the row index
# This verifies whether repeated IDs are genuinely redundant

comparison_data <- hiphop_clean[
  , setdiff(names(hiphop_clean), "X")
]

unique_records <- unique(comparison_data)

# Stop if the same track ID contains conflicting values
# Such records would require further investigation

stopifnot(!anyDuplicated(unique_records$track_id))

# Retain the first occurrence of each identical track ID

hiphop_clean <- hiphop_clean[
  !duplicated(hiphop_clean$track_id),
]

# Record the number of remaining observations

deduplicated_rows <- nrow(hiphop_clean)

print(deduplicated_rows)


# =====================================================
# SECTION 4: CHECK MISSING VALUES
# =====================================================

# Count missing values in every variable

missing_values <- colSums(is.na(hiphop_clean))

print(missing_values)

# Check for empty text values, which may not appear as NA

text_columns <- vapply(
  hiphop_clean,
  is.character,
  logical(1)
)

blank_values <- sapply(
  hiphop_clean[, text_columns, drop = FALSE],
  function(x) sum(trimws(x) == "", na.rm = TRUE)
)

print(blank_values)

# We do not automatically delete or impute missing values


# =====================================================
# SECTION 5: RETAIN ZERO POPULARITY AND INSTRUMENTALNESS
# =====================================================

# Popularity scores of zero are valid recorded values
# and will therefore remain in the dataset

zero_popularity_count <- sum(
  hiphop_clean$popularity == 0
)

print(zero_popularity_count)

# Instrumentalness will also remain unchanged
# No instrumentalness cutoff will be applied


# =====================================================
# SECTION 6: REMOVE UNNECESSARY ROW INDEX
# =====================================================

# Remove X because it represents the original row number
# rather than a meaningful musical characteristic

hiphop_clean$X <- NULL


# =====================================================
# SECTION 7: CONVERT SONG DURATION
# =====================================================

# Convert milliseconds into minutes for interpretation
# Retain the original duration_ms variable

hiphop_clean$duration_minutes <-
  hiphop_clean$duration_ms / 60000


# =====================================================
# SECTION 8: CREATE BINARY POPULARITY VARIABLE
# =====================================================

# Calculate the median using the cleaned dataset

popularity_threshold <- median(
  hiphop_clean$popularity
)

print(popularity_threshold)

# Create our classification target
# 1 = popularity at or above the median
# 0 = popularity below the median

hiphop_clean$high_popularity <- as.integer(
  hiphop_clean$popularity >= popularity_threshold
)

# Check the number of observations in each category

print(table(hiphop_clean$high_popularity))


# =====================================================
# SECTION 9: VALIDATE CLEANED DATASET
# =====================================================

# Verify that every remaining track belongs to hip-hop

stopifnot(
  all(hiphop_clean$track_genre == "hip-hop")
)

# Verify that track IDs are unique

stopifnot(
  !anyDuplicated(hiphop_clean$track_id)
)

# Verify that popularity scores are within 0-100

stopifnot(
  all(hiphop_clean$popularity >= 0 &
        hiphop_clean$popularity <= 100)
)

# Verify that our binary target contains only 0 and 1

stopifnot(
  all(hiphop_clean$high_popularity %in% c(0, 1))
)

# Verify that the raw dataset was not modified

stopifnot(
  identical(
    raw_checksum,
    tools::md5sum("data/raw/dataset.csv")
  )
)

print("All validation checks passed.")


# =====================================================
# SECTION 10: SAVE CLEANED DATASET
# =====================================================

# Save the prepared dataset separately from the raw data

write.csv(
  hiphop_clean,
  "data/processed/hiphop_clean.csv",
  row.names = FALSE
)

# Display the final dataset dimensions

print(dim(hiphop_clean))

# Display the cleaned dataset in RStudio

if (interactive()) View(hiphop_clean)  # opens viewer only in RStudio, skipped by run_all.R
# =====================================================
# SECTION 11: CREATE DATA WRANGLING LOG
# =====================================================

# Record each preparation decision, its reasoning,
# and the number of rows before and after the change

wrangling_log <- data.frame(
  
  Step = 1:8,
  
  Action = c(
    "Filter for hip-hop",
    "Remove duplicate track IDs",
    "Check missing values",
    "Retain zero popularity scores",
    "Retain instrumentalness",
    "Remove original row index",
    "Create duration in minutes",
    "Create binary popularity variable"
  ),
  
  Reason = c(
    "Match the research population",
    "Avoid counting identical tracks more than once",
    "No missing or blank values identified",
    "Zero is a valid popularity score",
    "Avoid incorrectly excluding tracks with vocals",
    "Row index is not a musical characteristic",
    "Make song duration easier to interpret",
    "Create median-based classification target"
  ),
  
  Rows_before = c(
    original_rows,
    hiphop_rows,
    rep(deduplicated_rows, 6)
  ),
  
  Rows_after = c(
    hiphop_rows,
    rep(deduplicated_rows, 7)
  )
)


# Record the script responsible for these steps

wrangling_log$Script <- "scripts/03_clean.R"


# Calculate the number of rows removed in each step

wrangling_log$Rows_removed <-
  wrangling_log$Rows_before -
  wrangling_log$Rows_after


# Verify that total removed rows match the difference
# between the original and final datasets

stopifnot(
  sum(wrangling_log$Rows_removed) ==
    original_rows - nrow(hiphop_clean)
)


# Display the completed wrangling log

if (interactive()) View(wrangling_log)  # opens viewer only in RStudio, skipped by run_all.R


# Save a CSV version for future reference

write.csv(
  wrangling_log,
  "documentation/wrangling_log.csv",
  row.names = FALSE
)


# =====================================================
# SECTION 12: SAVE MARKDOWN DOCUMENTATION
# =====================================================

# Convert the wrangling log into a Markdown table,
# which is the format required by the professor

markdown_header <- paste(
  "|",
  paste(names(wrangling_log), collapse = " | "),
  "|"
)

markdown_separator <- paste(
  "|",
  paste(rep("---", ncol(wrangling_log)), collapse = " | "),
  "|"
)

markdown_rows <- apply(
  wrangling_log,
  1,
  function(row) paste(
    "|",
    paste(row, collapse = " | "),
    "|"
  )
)


# Save the formatted document to the documentation folder

writeLines(
  c(
    "# Data Wrangling Log",
    "",
    "All data preparation decisions were approved by the student.",
    "",
    markdown_header,
    markdown_separator,
    markdown_rows
  ),
  "documentation/wrangling_log.md"
)


# Verify that the original dataset checksum still matches

print(raw_checksum)

# Verify that the documentation was created

file.exists("documentation/wrangling_log.md")