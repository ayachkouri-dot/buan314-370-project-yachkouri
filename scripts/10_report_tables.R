# =====================================================
# 10_report_tables.R
# PURPOSE: Build every number and table the LaTeX report uses
#          directly from output/tables and documentation, so that
#          no number in the report is typed by hand.
# WRITES:  report/static/numbers.tex   (one \newcommand per number)
#          report/static/tables/*.tex  (LaTeX tables)
#          report/static/figures/*.pdf (copies of the script figures)
# =====================================================


# =====================================================
# SECTION 1: HELPERS
# =====================================================

# Read and write text as UTF-8 even when R runs in a plain "C" locale
# (keeps characters such as the en dash and R-squared sign intact)
invisible(suppressWarnings(Sys.setlocale("LC_CTYPE", "en_US.UTF-8")))

dir.create("report/static/tables", recursive = TRUE, showWarnings = FALSE)
dir.create("report/static/figures", recursive = TRUE, showWarnings = FALSE)

read_tab <- function(name) read.csv(file.path("output/tables", paste0(name, ".csv")))

# Format a number with a fixed number of decimals (keeps the minus sign)

f <- function(x, d = 2) {
  out <- formatC(as.numeric(x), format = "f", digits = d, big.mark = ",")
  sub("^-", "\\\\ensuremath{-}", out)  # typeset a true minus sign
}

# Escape characters that LaTeX treats as special

esc <- function(x) {
  x <- gsub("\\\\", "\\\\textbackslash{}", x)
  x <- gsub("([&%$#_{}])", "\\\\\\1", x)
  x <- gsub("~", "\\\\textasciitilde{}", x)
  x <- gsub("\\^", "\\\\textasciicircum{}", x)
  # Non-ASCII typography that pdfLaTeX needs written as commands
  x <- gsub("\u00b2", "\\\\textsuperscript{2}", x)  # superscript two (R-squared)
  x <- gsub("\u2014", "---", x)                       # em dash
  x <- gsub("\u2013", "--", x)                        # en dash
  x <- gsub("[\u201c\u201d]", "\"", x)                # curly double quotes to straight
  x <- gsub("[\u2018\u2019]", "'", x)                  # curly single quotes to straight
  x <- gsub('"([^"]*)"', "``\\1''", x)              # straight quote pairs to LaTeX quotes
  x
}

macros <- character(0)
plain_numbers <- list()
add <- function(name, value) {
  macros <<- c(macros, paste0("\\newcommand{\\", name, "}{", value, "}"))
  # Plain-text copy for the HTML report (no LaTeX markup)
  plain_numbers[[name]] <<- gsub("\\\\ensuremath\\{-\\}", "-", value)
}


# =====================================================
# SECTION 2: DATA AND CLEANING NUMBERS
# =====================================================

wrangling <- read.csv("documentation/wrangling_log.csv")

add("NRaw", f(wrangling$Rows_before[1], 0))
add("NHipHopRaw", f(wrangling$Rows_after[1], 0))
add("NDuplicates", f(wrangling$Rows_removed[2], 0))
add("NTracks", f(wrangling$Rows_after[nrow(wrangling)], 0))

raw_lines <- readLines("documentation/data_provenance.md")
genre_line <- grep("Observed genres", raw_lines, value = TRUE)
add("NGenres", sub(".*: *", "", genre_line))

codebook <- read.csv("documentation/codebook.csv")
add("NVariables", nrow(codebook))



# Counts quoted in the data and preparation sections

hiphop <- read.csv("data/processed/hiphop_clean.csv")
add("NMidScores", sum(hiphop$popularity >= 10 & hiphop$popularity <= 54))
add("NTimeSigOne", sum(hiphop$time_signature == 1))
validation <- read.csv("output/tables/validation_results.csv")
add("NValidation", nrow(validation))
add("NValidationPass", sum(grepl("^PASS", validation$Result)))
add("NRawCols", sub(".*: *", "", grep("Original columns", raw_lines, value = TRUE)))
add("NSubQuestions", nrow(read.csv("documentation/eda_plan.csv")))


# =====================================================
# SECTION 3: EXPLORATORY NUMBERS
# =====================================================

q01 <- read_tab("eda_q01_popularity")
add("PopMean", f(q01$Mean))
add("PopMedian", f(q01$Median, 0))
add("PopSD", f(q01$SD))
add("PopSkew", f(q01$Skewness, 3))
add("PopQThree", f(q01$Q3, 0))
add("PopMax", f(q01$Maximum, 0))

zeros <- read_tab("eda_q01_zero_popularity")
add("NZero", f(zeros$Zero_popularity_tracks, 0))
add("PctZero", f(zeros$Zero_popularity_percent, 1))

q03 <- read_tab("eda_q03_categories")
get_cat <- function(cat, col) q03[q03$Category == cat, col]
add("NExplicit", f(get_cat("Explicit", "Count"), 0))
add("NNotExplicit", f(get_cat("Not explicit or unknown", "Count"), 0))
add("PctExplicit", f(get_cat("Explicit", "Percent"), 1))
add("NMinor", f(get_cat("Minor", "Count"), 0))
add("NMajor", f(get_cat("Major", "Count"), 0))
add("PctMinor", f(get_cat("Minor", "Percent"), 1))

q04 <- read_tab("eda_q04_explicit_popularity")
add("MeanExplicit", f(q04$Mean_popularity[q04$Explicit_status == "Explicit"]))
add("MeanNotExplicit", f(q04$Mean_popularity[q04$Explicit_status != "Explicit"]))
add("MedianExplicit", f(q04$Median_popularity[q04$Explicit_status == "Explicit"], 0))
add("MedianNotExplicit", f(q04$Median_popularity[q04$Explicit_status != "Explicit"], 0))

q09 <- read_tab("eda_q09_high_popularity")
get9 <- function(cat, col) q09[q09$Category == cat, col]
add("HighExplicit", f(get9("Explicit", "Highly_popular_tracks"), 0))
add("HighNotExplicit", f(get9("Not explicit or unknown", "Highly_popular_tracks"), 0))
add("HighExplicitPct", f(get9("Explicit", "High_popularity_percent"), 1))
add("HighNotExplicitPct", f(get9("Not explicit or unknown", "High_popularity_percent"), 1))
add("HighMinor", f(get9("Minor", "Highly_popular_tracks"), 0))
add("HighMajor", f(get9("Major", "Highly_popular_tracks"), 0))
add("HighMinorPct", f(get9("Minor", "High_popularity_percent"), 1))
add("HighMajorPct", f(get9("Major", "High_popularity_percent"), 1))
add("NHigh", f(sum(q09$Highly_popular_tracks[q09$Variable == "Explicit status"]), 0))
add("NBelow", f(sum(q09$Below_median_tracks[q09$Variable == "Explicit status"]), 0))

cors <- read_tab("eda_q12_popularity_correlations")
getr <- function(v, col = "Numeric_popularity_r") cors[cors$Variable == v, col]
add("rExplicit", f(getr("explicit_binary"), 3))
add("rAcoustic", f(getr("acousticness"), 3))
add("rDance", f(getr("danceability"), 3))
add("rDuration", f(getr("duration_minutes"), 3))
add("rMode", f(getr("mode"), 3))
add("rEnergy", f(getr("energy"), 3))
add("rLoudness", f(getr("loudness"), 3))
add("rInstrumental", f(getr("instrumentalness"), 3))
add("rbExplicit", f(getr("explicit_binary", "Binary_popularity_r"), 3))
add("rbAcoustic", f(getr("acousticness", "Binary_popularity_r"), 3))
add("rbDance", f(getr("danceability", "Binary_popularity_r"), 3))

cm <- read.csv("output/tables/eda_q12_correlation_matrix.csv", row.names = 1)
add("rEnergyLoudness", f(cm["energy", "loudness"], 3))

q10 <- read_tab("eda_q10_danceability_by_explicit")
add("rDanceExplicit", f(q10$Correlation[q10$Explicit_status == "Explicit"], 3))
add("rDanceNot", f(q10$Correlation[q10$Explicit_status != "Explicit"], 3))

q06 <- read_tab("figure_q06_acousticness_summary")
add("rAcousticExplicit", f(q06$Pearson_correlation[q06$Explicit_status == "Explicit"], 3))
add("rAcousticNot", f(q06$Pearson_correlation[q06$Explicit_status != "Explicit"], 3))

q11 <- read_tab("eda_q11_zero_by_explicit")
add("ZeroPctExplicit", f(q11$Zero_percent[q11$Explicit_status == "Explicit"], 1))
add("ZeroPctNot", f(q11$Zero_percent[q11$Explicit_status != "Explicit"], 1))
add("PosMeanExplicit", f(q11$Mean_positive_only[q11$Explicit_status == "Explicit"]))
add("PosMeanNot", f(q11$Mean_positive_only[q11$Explicit_status != "Explicit"]))
add("NPositive", f(sum(q11$Positive_tracks), 0))
add("GapAll", f(diff(rev(q11$Mean_all_tracks))))
add("GapPositive", f(diff(rev(q11$Mean_positive_only))))

sens <- read_tab("eda_q11_correlation_sensitivity")
add("NLargeChange", sum(sens$Large_change))


# =====================================================
# SECTION 4: MODEL NUMBERS
# =====================================================

ms <- read_tab("model_summary")
m <- setNames(ms$Value, ms$Measure)

add("MOneRsq", f(m["m1_r_squared"], 3))
add("MOneRsqPct", f(100 * m["m1_r_squared"], 1))
add("MOneRMSE", f(m["m1_rmse_points"]))
add("MTwoRsq", f(m["m2_r_squared"], 3))
add("MTwoMinProb", f(m["m2_min_probability"], 3))
add("MTwoMaxProb", f(m["m2_max_probability"], 3))
add("MTwoBelowZero", f(m["m2_n_below_0"], 0))
add("MTwoAboveOne", f(m["m2_n_above_1"], 0))
add("MTwoOutside", f(m["m2_n_outside_0_1"], 0))
add("MTwoOutsidePct", f(100 * m["m2_share_outside_0_1"], 1))
add("MTwoShareYes", f(m["m2_share_yes"], 4))
add("MTwoMeanProb", f(m["m2_mean_predicted_probability"], 4))
add("MTwoTN", f(m["m2_true_negatives"], 0))
add("MTwoFP", f(m["m2_false_positives"], 0))
add("MTwoFN", f(m["m2_false_negatives"], 0))
add("MTwoTP", f(m["m2_true_positives"], 0))
add("MTwoCorrect", f(m["m2_n_correct"], 0))
add("MTwoAccuracy", f(100 * m["m2_accuracy"], 1))
add("MTwoMajority", f(m["m2_majority_count"], 0))
add("MTwoBaseline", f(100 * m["m2_baseline_accuracy"], 1))
add("MaxPredictorCor", f(m["max_abs_predictor_correlation"], 3))

e1 <- read_tab("model1_popularity_estimates")
e2 <- read_tab("model2_high_popularity_estimates")
term_macro <- c("(Intercept)" = "Int", explicit_binary = "Explicit", acousticness = "Acoustic",
                danceability = "Dance", duration_minutes = "Duration", mode = "Mode", energy = "Energy")
for (i in seq_len(nrow(e1))) {
  add(paste0("bOne", term_macro[e1$Term[i]]), f(e1$Estimate[i], 3))
  add(paste0("bTwo", term_macro[e2$Term[i]]), f(e2$Estimate[i], 4))
  # Model 2 slopes expressed in percentage points
  add(paste0("ppTwo", term_macro[e2$Term[i]]), f(100 * e2$Estimate[i], 1))
  # Model 1 and 2 slopes for a 0.1 change in a 0-1 index
  add(paste0("bOneTenth", term_macro[e1$Term[i]]), f(e1$Estimate[i] / 10, 2))
  add(paste0("ppTwoTenth", term_macro[e2$Term[i]]), f(10 * e2$Estimate[i], 1))
}


# Fitted equations typeset for display math (signs written out)

eq_tex <- function(est, d) {
  names_tex <- c("\\text{Explicit}", "\\text{Acousticness}", "\\text{Danceability}",
                 "\\text{Duration}", "\\text{Mode}", "\\text{Energy}")
  b <- est$Estimate
  body <- paste0(ifelse(b[-1] < 0, " - ", " + "),
                 formatC(abs(b[-1]), format = "f", digits = d), "\\,", names_tex,
                 c("", "", " \\\\\n&\\quad", "", "", ""))
  paste0(formatC(b[1], format = "f", digits = d), paste(body, collapse = ""))
}
add("EqOne", eq_tex(e1, 3))
add("EqTwo", eq_tex(e2, 4))

sc <- read_tab("model_scenarios")
for (i in 1:3) {
  w <- c("One", "Two", "Three")[i]
  add(paste0("ScenPop", w), f(sc$Predicted_popularity[i], 1))
  add(paste0("ScenProb", w), f(sc$Predicted_probability_high[i], 3))
  add(paste0("ScenProbPct", w), f(100 * sc$Predicted_probability_high[i], 1))
}
add("ScenAcousticMed", f(sc$acousticness[1], 3))
add("ScenAcousticQThree", f(sc$acousticness[3], 3))
add("ScenDanceMed", f(sc$danceability[1], 3))
add("ScenDanceQOne", f(sc$danceability[3], 3))
add("ScenDuration", f(sc$duration_minutes[1], 2))
add("ScenEnergy", f(sc$energy[1], 2))



# Student-written EDA findings, copied word for word from the plan

eda_plan <- read.csv("documentation/eda_plan.csv")
for (i in seq_len(nrow(eda_plan))) {
  add(paste0("Found", LETTERS[i]), esc(eda_plan$What_I_found[i]))
  add(paste0("Expect", LETTERS[i]), esc(eda_plan$What_I_expect[i]))
}



# Student-written interpretations (documentation/student_interpretations.md)
# An empty section becomes a red [STUDENT TO WRITE] marker

student_md <- readLines("documentation/student_interpretations.md", encoding = "UTF-8", warn = FALSE)
student_md <- paste(student_md, collapse = "\n")
student_md <- gsub("<!--.*?-->", "", student_md, perl = TRUE)
student_parts <- strsplit(student_md, "\n## ")[[1]][-1]
student_text <- list()
for (part in student_parts) {
  key <- trimws(sub("\n.*", "", part))
  body <- trimws(sub("^[^\n]*", "", part))
  student_text[[key]] <- body
}
student_hint <- c(
  summary = "executive summary (at most 250 words)",
  model1_slopes = "one sentence per Model 1 slope, in points",
  model2_slopes = "one sentence per Model 2 slope, in percentage points",
  model_reading = "your reading of the fit and the scenarios",
  findings = "findings and recommendations",
  limitations = "limitations",
  next_steps = "how BUAN 381 could test and improve the predictions",
  prescriptive_data = "further data the prescriptive problem needs",
  ai_statement = "AI-use statement"
)
macro_name <- c(summary = "StudentSummary", model1_slopes = "StudentModelOne",
                model2_slopes = "StudentModelTwo", model_reading = "StudentModelReading",
                findings = "StudentFindings", limitations = "StudentLimitations",
                next_steps = "StudentNextSteps", prescriptive_data = "StudentPrescriptiveData",
                ai_statement = "StudentAI")
for (key in names(macro_name)) {
  body <- student_text[[key]]
  if (is.null(body) || body == "") {
    value <- paste0("\\student{", student_hint[[key]], " (documentation/student\\_interpretations.md)}")
  } else {
    value <- gsub("\n[[:space:]]*\n", "\n\\\\par ", esc(body))  # blank line = new paragraph
    value <- gsub("\n(?!\\\\par )", "\\\\newline\n", value, perl = TRUE)  # single line break kept (numbered lists)
  }
  macros <- c(macros, paste0("\\newcommand{\\", macro_name[[key]], "}{", value, "}"))
}
write.csv(
  data.frame(Key = names(macro_name),
             Text = vapply(names(macro_name), function(k) if (is.null(student_text[[k]])) "" else student_text[[k]], "")),
  "output/tables/student_interpretations.csv", row.names = FALSE, fileEncoding = "UTF-8"
)


# =====================================================
# SECTION 5: WRITE THE MACRO FILE
# =====================================================

writeLines(
  c("% Generated by scripts/10_report_tables.R. Do not edit by hand.", macros),
  "report/static/numbers.tex"
)

# Same numbers as plain text, read by 11_export_html_data.R

keep <- !grepl("^(Eq|Found|Expect)", names(plain_numbers))
write.csv(
  data.frame(Name = names(plain_numbers)[keep], Value = unlist(plain_numbers[keep])),
  "output/tables/report_numbers.csv", row.names = FALSE, fileEncoding = "UTF-8"
)


# =====================================================
# SECTION 6: LATEX TABLES
# =====================================================

write_table <- function(file, header, rows, align, caption, label, size = "\\small") {
  lines <- c(
    "% Generated by scripts/10_report_tables.R. Do not edit by hand.",
    "\\begin{table}[htbp]", "\\centering", size,
    paste0("\\caption{", caption, "}"), paste0("\\label{", label, "}"),
    paste0("\\begin{tabular}{", align, "}"), "\\toprule",
    paste0(paste(header, collapse = " & "), " \\\\"), "\\midrule",
    paste0(apply(rows, 1, paste, collapse = " & "), " \\\\"),
    "\\bottomrule", "\\end{tabular}", "\\end{table}"
  )
  writeLines(lines, file.path("report/static/tables", file))
}

# Table: key variables (from the codebook)

key_vars <- c("popularity", "high_popularity", "explicit", "acousticness",
              "danceability", "duration_minutes", "mode", "energy")
kv <- codebook[match(key_vars, codebook$Variable), ]
write_table(
  "key_variables.tex",
  c("Variable", "Description", "Units", "Observed values"),
  cbind(paste0("\\texttt{", esc(kv$Variable), "}"), esc(kv$Description),
        esc(kv$Units), esc(kv$Observed_values)),
  "llll", "Key variables in the processed data (from the codebook)", "tab:keyvars"
)

# Table: wrangling log

write_table(
  "wrangling.tex",
  c("Step", "Action", "Reason", "Rows before", "Rows after"),
  cbind(wrangling$Step, esc(wrangling$Action), esc(wrangling$Reason),
        f(wrangling$Rows_before, 0), f(wrangling$Rows_after, 0)),
  "rp{3.6cm}p{5.2cm}rr", "Data preparation steps and row accounting", "tab:wrangling"
)

# Table: model estimates side by side

labels <- c("Intercept", "Explicit (1 = explicit)", "Acousticness (0--1)", "Danceability (0--1)",
            "Duration (minutes)", "Mode (1 = major)", "Energy (0--1)")
write_table(
  "model_estimates.tex",
  c("Predictor", "Model 1 slope", "Std. error", "Model 2 slope", "Std. error"),
  cbind(labels, f(e1$Estimate, 3), f(e1$Std_error, 3), f(e2$Estimate, 4), f(e2$Std_error, 4)),
  "lrrrr",
  "Estimated coefficients. Model 1: popularity score (points). Model 2: probability of popularity $\\geq 58$ (linear probability model). $n = 991$.",
  "tab:estimates"
)

# Table: classification table

cmx <- read_tab("model2_confusion_matrix")
write_table(
  "confusion.tex",
  c("", "Actual below median (0)", "Actual high popularity (1)"),
  cbind(cmx$Predicted, cmx$Actual_below_median, cmx$Actual_high_popularity),
  "lrr", "Model 2 classification table (cutoff 0.5)", "tab:confusion"
)

# Table: scenarios

write_table(
  "scenarios.tex",
  c("Case", "Explicit", "Acoustic.", "Dance.", "Minutes", "Mode", "Energy",
    "Pred. score", "Pred. prob."),
  cbind(esc(sub("^[0-9]\\. ", "", sc$Case)), sc$explicit_binary, f(sc$acousticness, 3),
        f(sc$danceability, 3), f(sc$duration_minutes, 2), ifelse(sc$mode == 0, "Minor", "Major"),
        f(sc$energy, 2), f(sc$Predicted_popularity, 1), f(sc$Predicted_probability_high, 3)),
  "p{2.9cm}rrrrlrrr", "Scenario predictions from both models (no value lies outside the observed range)",
  "tab:scenarios", "\\footnotesize"
)

# Table: expected versus observed signs

dc <- read_tab("model_expected_vs_observed")
write_table(
  "directions.tex",
  c("Predictor", "Expected (before fitting)", "Model 1", "Model 2"),
  cbind(labels[-1], dc$Expected, dc$Model1_sign, dc$Model2_sign),
  "llll", "Expected and estimated directions of each slope", "tab:directions"
)

# Appendix: full codebook

write_table(
  "codebook.tex",
  c("Variable", "Description", "Type", "Units", "Allowed values"),
  cbind(paste0("\\texttt{", esc(codebook$Variable), "}"), esc(codebook$Description),
        esc(codebook$Type), esc(codebook$Units), esc(codebook$Allowed_values)),
  "lp{4.3cm}llp{3cm}", "Codebook (full version with sources: documentation/codebook.md)",
  "tab:codebook", "\\scriptsize"
)


# =====================================================
# SECTION 7: COPY FIGURES USED BY THE REPORT
# =====================================================

report_figures <- c(
  "figure_q01_popularity", "figure_q04_explicit_popularity",
  "figure_q06_acousticness_popularity", "figure_q10_danceability_by_explicit",
  "figure_q11_sensitivity", "figure_q12_correlation",
  "figure_m1_predicted_actual", "figure_m1_residuals", "figure_m2_probability"
)
file.copy(file.path("output/figures", paste0(report_figures, ".pdf")),
          "report/static/figures", overwrite = TRUE)
stopifnot(all(file.exists(file.path("report/static/figures", paste0(report_figures, ".pdf")))))

print(paste("Macros written:", length(macros)))
