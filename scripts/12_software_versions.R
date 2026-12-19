# =====================================================
# 12_software_versions.R
# PURPOSE: Record the R version and the version of every package the
#          scripts load, in a reinstallable form (renv.lock) and as plain
#          text (documentation/software_versions.txt).
# =====================================================

# Packages the project scripts actually use (checked with grep over
# scripts/: library(), requireNamespace() and pkg:: calls)

project_packages <- c("ggplot2", "plotly", "htmlwidgets", "colorspace", "jsonlite", "renv")

# tidyverse was installed in setup and checked in 00_setup.R

checked_packages <- c("tidyverse", "janitor")

all_packages <- c(project_packages, checked_packages)
versions <- vapply(all_packages, function(p) as.character(packageVersion(p)), "")

lines <- c(
  "Software versions used to produce this project",
  paste("Recorded:", format(Sys.Date())),
  "",
  R.version.string,
  paste("Platform:", R.version$platform),
  "",
  "Packages loaded by the scripts:",
  paste0("  ", project_packages, " ", versions[project_packages]),
  "",
  "Packages checked by scripts/00_setup.R (installed, not loaded):",
  paste0("  ", checked_packages, " ", versions[checked_packages]),
  "Base packages also used: tools, stats, utils, graphics, grDevices.",
  "",
  "To restore the exact versions: install R and the renv package, open the",
  "project, and run renv::restore(). renv reads renv.lock and installs the",
  "listed versions into a project library without touching other projects."
)
writeLines(lines, "documentation/software_versions.txt")

# Reinstallable lockfile with the packages above and their dependencies

renv::snapshot(packages = project_packages, lockfile = "renv.lock", prompt = FALSE)

cat(lines, sep = "\n")
