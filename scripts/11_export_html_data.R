# =====================================================
# 11_export_html_data.R
# PURPOSE: Write the data the interactive report needs into
#          docs/index.html, between the markers
#          /* DATA:BEGIN */ and /* DATA:END */.
#          Rerunning this script rebuilds the page's data, so no
#          number in the page is typed or pasted by hand.
# READS:   data/processed/hiphop_clean.csv, output/tables/*.csv,
#          documentation/eda_plan.csv, docs/figure_palette.csv
# WRITES:  docs/index.html (data block only), output/tables/html_data_check.csv
# =====================================================


# =====================================================
# SECTION 1: LOAD INPUTS
# =====================================================

# Read and write text as UTF-8 even when R runs in a plain "C" locale
# (keeps characters such as the en dash and R-squared sign intact)
invisible(suppressWarnings(Sys.setlocale("LC_CTYPE", "en_US.UTF-8")))

library(jsonlite)

hiphop <- read.csv("data/processed/hiphop_clean.csv")
fitted_values <- read.csv("output/tables/model_fitted_values.csv")
stopifnot(nrow(hiphop) == nrow(fitted_values),
          all(hiphop$popularity == fitted_values$popularity))

read_tab <- function(name) read.csv(file.path("output/tables", paste0(name, ".csv")))


# =====================================================
# SECTION 2: TRACK-LEVEL DATA (991 ROWS, NO PERSONAL DATA)
# =====================================================

# Track and artist names are public catalog metadata, used only in
# hover text. Values are rounded to keep the file small; rounding is
# recorded in the wrangling log note below.

tracks <- data.frame(
  t = hiphop$track_name,
  a = hiphop$artists,
  p = hiphop$popularity,
  e = ifelse(hiphop$explicit == "True", 1, 0),
  m = hiphop$mode,
  ac = round(hiphop$acousticness, 4),
  da = round(hiphop$danceability, 3),
  en = round(hiphop$energy, 3),
  du = round(hiphop$duration_minutes, 3),
  va = round(hiphop$valence, 3),
  lo = round(hiphop$loudness, 2),
  sp = round(hiphop$speechiness, 4),
  ins = round(hiphop$instrumentalness, 4),
  li = round(hiphop$liveness, 4),
  te = round(hiphop$tempo, 1),
  h = hiphop$high_popularity,
  yp = round(fitted_values$predicted_popularity, 2),
  pr = round(fitted_values$predicted_probability, 4)
)


# =====================================================
# SECTION 3: SUMMARY TABLES THE VIEWS NEED
# =====================================================

page_data <- list(
  palette = read.csv("docs/figure_palette.csv"),
  numbers = as.list(setNames(read_tab("report_numbers")$Value, read_tab("report_numbers")$Name)),
  tracks = tracks,
  popularity_frequency = read_tab("figure_q01_popularity_frequency"),
  explicit_summary = read_tab("figure_q04_explicit_summary"),
  sensitivity = read_tab("figure_q11_sensitivity_summary"),
  correlation = {
    cm <- read.csv("output/tables/figure_q12_correlation_matrix.csv", row.names = 1, check.names = FALSE)
    list(labels = colnames(cm), values = unname(as.matrix(round(cm, 3))))
  },
  estimates1 = read_tab("model1_popularity_estimates"),
  estimates2 = read_tab("model2_high_popularity_estimates"),
  confusion = read_tab("model2_confusion_matrix"),
  scenarios = read_tab("model_scenarios"),
  student = read.csv("output/tables/student_interpretations.csv", encoding = "UTF-8"),
  eda_plan = read.csv("documentation/eda_plan.csv")[, c("Question_number", "Research_question", "What_I_expect", "What_I_found")]
)

json <- toJSON(page_data, dataframe = "columns", digits = NA, auto_unbox = TRUE, na = "null")


# =====================================================
# SECTION 4: WRITE THE DATA BLOCK INTO THE PAGE
# =====================================================

page_path <- "docs/index.html"
page <- readLines(page_path, encoding = "UTF-8", warn = FALSE)

begin <- grep("/\\* DATA:BEGIN \\*/", page)
end <- grep("/\\* DATA:END \\*/", page)
stopifnot(length(begin) == 1, length(end) == 1, end > begin)

page <- c(
  page[1:begin],
  paste0("window.PAGE_DATA = ", json, ";"),
  page[end:length(page)]
)
writeLines(page, page_path, useBytes = TRUE)


# =====================================================
# SECTION 5: CHECK THE PAGE DATA AGAINST OUTPUT TABLES
# =====================================================

q01 <- read_tab("eda_q01_popularity")
q04 <- read_tab("eda_q04_explicit_popularity")
ms <- read_tab("model_summary")

check <- data.frame(
  View = c("Histogram (Q1)", "Box plot (Q4)", "Acousticness scatter (Q6)",
           "Explorer default", "Model 1 figures", "Model 2 figure"),
  Number = c("Mean popularity", "Explicit mean popularity", "Track count",
             "Correlation popularity-acousticness", "RMSE", "Mean predicted probability"),
  From_page_data = c(
    mean(tracks$p), mean(tracks$p[tracks$e == 1]), nrow(tracks),
    cor(tracks$p, hiphop$acousticness),
    sqrt(mean((tracks$p - fitted_values$predicted_popularity)^2)),
    mean(fitted_values$predicted_probability)
  ),
  From_output_tables = c(
    q01$Mean, q04$Mean_popularity[q04$Explicit_status == "Explicit"], q01$N,
    read_tab("eda_q06_acousticness_popularity")[1, grep("orrelation|^r$|Pearson", names(read_tab("eda_q06_acousticness_popularity")))[1]],
    ms$Value[ms$Measure == "m1_rmse_points"],
    ms$Value[ms$Measure == "m2_mean_predicted_probability"]
  )
)
check$Match <- abs(check$From_page_data - check$From_output_tables) < 1e-6
print(check)
stopifnot(all(check$Match))
write.csv(check, "output/tables/html_data_check.csv", row.names = FALSE)

print(paste("Page data size (KB):", round(nchar(json, type = "bytes") / 1024, 1)))
print(paste("Track records:", nrow(tracks)))
