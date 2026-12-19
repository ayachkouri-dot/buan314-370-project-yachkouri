# =====================================================
# 01_download.R
# PURPOSE: Download and verify the original Spotify data
# =====================================================


# =====================================================
# SECTION 1: DEFINE DATA SOURCE
# =====================================================

# Link to the original Spotify Tracks Dataset

# Pinned to repository revision 635b034f... so a fresh copy downloads the
# identical file (verified by SHA-256 in Section 5)

url <- "https://huggingface.co/datasets/maharshipandya/spotify-tracks-dataset/resolve/635b034f69257814eff850a5c2b3346fe458134f/dataset.csv"

# Location where we will store the original CSV

raw_path <- "data/raw/dataset.csv"


# =====================================================
# SECTION 2: PROTECT RAW DATA FROM PUBLIC UPLOAD
# =====================================================

# Read existing Git ignore rules and exclude raw data
# until redistribution permissions are confirmed

existing_rules <- readLines(".gitignore")

writeLines(
  unique(c(existing_rules, "data/raw/")),
  ".gitignore"
)


# =====================================================
# SECTION 3: DOWNLOAD DATASET
# =====================================================

# Download the dataset only if it does not already exist
# This protects our original data from being overwritten

dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)

if (!file.exists(raw_path)) {
  download.file(
    url,
    destfile = raw_path,
    mode = "wb"
  )
}


# =====================================================
# SECTION 4: IMPORT DATASET INTO R
# =====================================================

# Store the original dataset in an R data frame
# This does not change the original CSV file

spotify_raw <- read.csv(raw_path)


# =====================================================
# SECTION 5: VERIFY THE DATASET
# =====================================================

# Check the number of rows and columns

dim(spotify_raw)

# Verify that the file matches our original download

tools::md5sum(raw_path)

# Stop if the file is not the exact file used in this project

expected_sha256 <- "b202fa49909b2d5cef71a04b1d21243cfeb36414535f2ca9272aa646721177bd"
expected_md5 <- "e50a70711e823b75c8ebe231468f5faf"

if (nzchar(Sys.which("shasum"))) {
  # macOS / Linux: compare the SHA-256 fingerprint published by Hugging Face
  observed_sha256 <- system2("shasum", c("-a", "256", shQuote(raw_path)), stdout = TRUE)
  stopifnot(substr(observed_sha256, 1, 64) == expected_sha256)
} else {
  # Windows fallback: compare the MD5 fingerprint recorded in provenance
  stopifnot(unname(tools::md5sum(raw_path)) == expected_md5)
}

# View the dataset as a spreadsheet in RStudio

if (interactive()) View(spotify_raw)  # opens viewer only in RStudio, skipped by run_all.R
