# Check R version
R.version.string

# Check Git installation
Sys.which("git")

# Check required packages
packages <- c("tidyverse", "plotly", "renv", "janitor")

sapply(packages, requireNamespace, quietly = TRUE)
# Install only packages that are missing (the original one-time install,
# guarded so rerunning the project never reinstalls anything)
missing_packages <- packages[!sapply(packages, requireNamespace, quietly = TRUE)]
if (length(missing_packages) > 0) install.packages(missing_packages)
packages <- c("tidyverse", "plotly", "renv", "janitor")

sapply(packages, requireNamespace, quietly = TRUE)
sapply(packages, function(p) {
  as.character(packageVersion(p))
})
# =====================================================
# SECTION 2: CREATE PROJECT FOLDERS
# =====================================================

# Define the folders needed for our research project

folders <- c(
  "data/raw",          # Original, unmodified dataset
  "data/processed",    # Cleaned dataset
  "documentation",     # Prompt log, codebook and provenance
  "scripts",           # R analysis scripts
  "output/tables",     # Statistical results
  "output/figures",    # Graphs and visualizations
  "report/static",     # LaTeX research paper
  "docs",              # Interactive HTML report
  "scratch"            # Temporary experiments
)


# Create each folder within our project directory
# recursive = TRUE also creates any necessary parent folders
# showWarnings = FALSE avoids warnings for existing folders

for (folder in folders) {
  dir.create(
    folder,
    recursive = TRUE,
    showWarnings = FALSE
  )
}


# =====================================================
# SECTION 3: VERIFY PROJECT FOLDERS
# =====================================================

# Display all folders to confirm they were created

list.dirs(recursive = TRUE)
# =====================================================
# SECTION 4: CONFIGURE GIT IGNORE FILE
# =====================================================

# Define files and folders Git should not track

ignore_rules <- c(
  ".Rproj.user/",
  ".Rhistory",
  ".RData",
  ".DS_Store",
  ".Renviron",
  "scratch/"
)


# Read existing Git ignore rules, if the file exists

existing_rules <- if (file.exists(".gitignore")) {
  readLines(".gitignore")
} else {
  character(0)
}


# Combine existing and new rules without duplicates

writeLines(
  unique(c(existing_rules, ignore_rules)),
  ".gitignore"
)


# Display the final Git ignore rules for verification

readLines(".gitignore")
file.exists("scripts/00_setup.R")
# Verify our current project directory
getwd()

# Find all saved R scripts inside the project
list.files(
  recursive = TRUE,
  pattern = "\\.R$",
  ignore.case = TRUE
)
