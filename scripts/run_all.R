# =====================================================
# run_all.R
# PURPOSE: Reproduce the whole project from the raw data.
# HOW:     Open buan314-370-project-yachkouri.Rproj in RStudio and run
#          source("scripts/run_all.R"), or from a terminal in the
#          project folder: Rscript scripts/run_all.R
# Each numbered script runs in its own fresh R session, in order,
# so no script depends on objects left over from another.
# =====================================================


# =====================================================
# SECTION 1: CHECK WE ARE IN THE PROJECT FOLDER
# =====================================================

stopifnot(file.exists("buan314-370-project-yachkouri.Rproj"))


# =====================================================
# SECTION 2: THE RUN ORDER
# =====================================================

# Some file names begin with "scripts:" (kept as the student saved them)

run_order <- c(
  "scripts/00_setup.R",                    # check software, create folders
  "scripts/scripts:01_download.R",         # download raw data, verify checksum
  "scripts/scripts:02_inspect.R",          # read-only inspection, data_audit.md
  "scripts/scripts:03_clean.R",            # approved cleaning -> processed data
  "scripts/scripts:04_documentation.R",    # codebook, range audit, provenance
  "scripts/scripts:05_validate.R",         # independent validation tests
  "scripts/scripts:06_eda.R",              # exploration tables, plan, heat map
  "scripts/scripts:07_figure_style.R",     # shared style and palette
  "scripts/scripts:08_figures.R",          # six exploratory figures
  "scripts/09_models.R",                   # two linear regression models
  "scripts/10_report_tables.R",            # LaTeX numbers, tables, figures
  "scripts/11_export_html_data.R",         # data block inside docs/index.html
  "scripts/12_software_versions.R"         # record R and package versions
)


# =====================================================
# SECTION 3: RUN EACH SCRIPT IN A CLEAN SESSION
# =====================================================

rscript <- file.path(R.home("bin"), "Rscript")
log_dir <- "output/run_logs"
dir.create(log_dir, recursive = TRUE, showWarnings = FALSE)

start_all <- Sys.time()
timing <- data.frame(Script = character(0), Seconds = numeric(0), Status = character(0))

for (script in run_order) {
  start <- Sys.time()
  log_file <- file.path(log_dir, paste0(sub("^scripts:", "", basename(script)), ".log"))
  # pdf(NULL) stops print() of a plot from writing Rplots.pdf
  status <- system2(
    rscript,
    c("-e", shQuote(paste0("pdf(NULL); source('", script, "', echo = FALSE)"))),
    stdout = log_file, stderr = log_file
  )
  secs <- round(as.numeric(difftime(Sys.time(), start, units = "secs")), 1)
  timing <- rbind(timing, data.frame(Script = script, Seconds = secs,
                                     Status = ifelse(status == 0, "OK", "FAILED")))
  message(sprintf("%-42s %6.1f s  %s", script, secs, ifelse(status == 0, "OK", "FAILED")))
  if (status != 0) {
    message(paste(tail(readLines(log_file), 20), collapse = "\n"))
    stop("Stopped: ", script, " failed. See ", log_file)
  }
}

total <- round(as.numeric(difftime(Sys.time(), start_all, units = "secs")), 1)
message("All scripts finished in ", total, " seconds.")
write.csv(timing, file.path(log_dir, "run_timing.csv"), row.names = FALSE)
