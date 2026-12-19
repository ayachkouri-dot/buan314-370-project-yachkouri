# =====================================================
# 05_validate.R
# PURPOSE: Independently verify dataset quality
# =====================================================


# =====================================================
# SECTION 1: IMPORT REQUIRED FILES
# =====================================================

# Import the original and cleaned datasets

spotify_raw <- read.csv("data/raw/dataset.csv")

hiphop_clean <- read.csv(
  "data/processed/hiphop_clean.csv"
)

# Import the documentation created previously

codebook <- read.csv("documentation/codebook.csv")

wrangling_log <- read.csv(
  "documentation/wrangling_log.csv"
)


# =====================================================
# SECTION 2: VALIDATE DATASET STRUCTURE
# =====================================================

# Check the expected number of rows and columns

correct_row_count <- nrow(hiphop_clean) == 991

correct_column_count <- ncol(hiphop_clean) == 22

# Confirm that every track ID is unique

unique_identifiers <- !anyDuplicated(
  hiphop_clean$track_id
)

# Confirm that every song belongs to hip-hop

correct_genre <- all(
  hiphop_clean$track_genre == "hip-hop"
)

# Confirm that there are no missing values

no_missing_values <- !anyNA(hiphop_clean)


# =====================================================
# SECTION 3: VALIDATE NUMERIC VARIABLE RANGES
# =====================================================

# Identify musical characteristics bounded by 0 and 1

bounded_variables <- c(
  "danceability",
  "energy",
  "speechiness",
  "acousticness",
  "instrumentalness",
  "liveness",
  "valence"
)

# Check that every value falls within its allowed range

valid_musical_ranges <- all(
  sapply(
    hiphop_clean[, bounded_variables],
    function(x) all(x >= 0 & x <= 1)
  )
)

# Confirm that popularity scores are valid

valid_popularity <- all(
  hiphop_clean$popularity %in% 0:100
)

# Confirm positive duration and tempo

valid_duration <- all(
  hiphop_clean$duration_ms > 0
)

valid_tempo <- all(
  hiphop_clean$tempo > 0
)

# Check the documented typical loudness range

valid_loudness <- all(
  hiphop_clean$loudness >= -60 &
    hiphop_clean$loudness <= 0
)


# =====================================================
# SECTION 4: VALIDATE CATEGORICAL VARIABLES
# =====================================================

# Confirm valid binary mode values

valid_mode <- all(
  hiphop_clean$mode %in% c(0, 1)
)

# Confirm valid musical key codes

valid_key <- all(
  hiphop_clean$key %in% -1:11
)

# Confirm valid explicit status

valid_explicit <- all(
  hiphop_clean$explicit %in% c("True", "False")
)

# Check text columns for blank values

text_columns <- vapply(
  hiphop_clean,
  is.character,
  logical(1)
)

no_blank_values <- all(
  sapply(
    hiphop_clean[, text_columns, drop = FALSE],
    function(x) all(trimws(x) != "")
  )
)


# =====================================================
# SECTION 5: VALIDATE THE APPROVED EXCEPTION
# =====================================================

# Confirm that exactly 11 time signatures fall outside
# the publisher's documented range

time_signature_exceptions <- sum(
  !(hiphop_clean$time_signature %in% 3:7)
)

# Verify that these exceptions are the approved code 1
# observations, rather than previously unidentified codes

approved_exception <- (
  time_signature_exceptions == 11 &&
    all(hiphop_clean$time_signature %in% c(1, 3:7))
)

# Display the known exception openly

print(time_signature_exceptions)


# =====================================================
# SECTION 6: VALIDATE CREATED VARIABLES
# =====================================================

# Confirm that duration was correctly converted

valid_duration_conversion <- all(
  abs(
    hiphop_clean$duration_minutes -
      hiphop_clean$duration_ms / 60000
  ) < 0.00000001
)

# Confirm that the median popularity score remains 58

correct_median <- median(
  hiphop_clean$popularity
) == 58

# Verify binary popularity classifications

valid_binary_target <- all(
  hiphop_clean$high_popularity ==
    as.integer(hiphop_clean$popularity >= 58)
)


# =====================================================
# SECTION 7: VERIFY DOCUMENTATION AND ROW ACCOUNTING
# =====================================================

# Confirm that every column is documented exactly once

complete_codebook <- (
  nrow(codebook) == ncol(hiphop_clean) &&
    !anyDuplicated(codebook$Variable) &&
    setequal(codebook$Variable, names(hiphop_clean))
)

# Confirm that all removed rows are accounted for

correct_row_accounting <- (
  nrow(spotify_raw) -
    sum(wrangling_log$Rows_removed) ==
    nrow(hiphop_clean)
)

# Confirm that each recorded row removal is correct

correct_log_calculations <- all(
  wrangling_log$Rows_before -
    wrangling_log$Rows_after ==
    wrangling_log$Rows_removed
)

# Verify that the original dataset is unchanged

unchanged_raw_data <- (
  unname(tools::md5sum("data/raw/dataset.csv")) ==
    "e50a70711e823b75c8ebe231468f5faf"
)


# =====================================================
# SECTION 8: CREATE VALIDATION RESULTS TABLE
# =====================================================

# Combine all independent validation tests

validation_tests <- c(
  correct_row_count = correct_row_count,
  correct_column_count = correct_column_count,
  unique_identifiers = unique_identifiers,
  correct_genre = correct_genre,
  no_missing_values = no_missing_values,
  no_blank_values = no_blank_values,
  valid_musical_ranges = valid_musical_ranges,
  valid_popularity = valid_popularity,
  valid_duration = valid_duration,
  valid_tempo = valid_tempo,
  valid_loudness = valid_loudness,
  valid_mode = valid_mode,
  valid_key = valid_key,
  valid_explicit = valid_explicit,
  approved_exception = approved_exception,
  valid_duration_conversion = valid_duration_conversion,
  correct_median = correct_median,
  valid_binary_target = valid_binary_target,
  complete_codebook = complete_codebook,
  correct_row_accounting = correct_row_accounting,
  correct_log_calculations = correct_log_calculations,
  unchanged_raw_data = unchanged_raw_data
)

# Convert results into a readable table

validation_results <- data.frame(
  Test = names(validation_tests),
  Result = ifelse(validation_tests, "PASS", "FAIL")
)

# Clearly distinguish the approved exception
# from ordinary passing tests

validation_results$Result[
  validation_results$Test == "approved_exception" &
    approved_exception
] <- "PASS WITH DOCUMENTED EXCEPTION"

# Display all validation results

print(validation_results)

# Save the validation results

write.csv(
  validation_results,
  "output/tables/validation_results.csv",
  row.names = FALSE
)


# =====================================================
# SECTION 9: FINAL VALIDATION
# =====================================================

# Stop execution if any required validation test fails

if (!isTRUE(all(validation_tests))) {
  stop("Validation failed. Investigate before analysis.")
}

print("All required validation tests passed.")
print("11 documented time signature exceptions retained.")
print("Dataset is ready for analysis once documentation is complete.")