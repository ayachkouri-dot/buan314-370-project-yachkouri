# =====================================================
# 09_models.R
# PURPOSE: Fit the two approved linear regression models
#   Model 1 (regression problem):     popularity (0-100 points)
#   Model 2 (classification problem): high_popularity (1 = score >= 58)
#            fitted as a linear probability model
# Predictors (approved by the student before fitting; see
# documentation/model_plan.md): explicit, acousticness,
# danceability, duration_minutes, mode, energy
# Rules: ordinary least squares only, all processed rows,
# no split, no transformation, no capping of probabilities.
# =====================================================


# =====================================================
# SECTION 1: LOAD PROJECT STYLE AND DATA
# =====================================================

library(ggplot2)

# Load the shared project theme and colors (same file 08 uses)

source("scripts/scripts:07_figure_style.R")

hiphop_clean <- read.csv("data/processed/hiphop_clean.csv")

# Create the 0/1 version of explicit status used in the models
# 1 = explicit; 0 = not explicit or unknown (reference category)

hiphop_clean$explicit_binary <- ifelse(hiphop_clean$explicit == "True", 1, 0)

# Readable group label used for figure colors

hiphop_clean$explicit_group <- ifelse(
  hiphop_clean$explicit_binary == 1,
  "Explicit",
  "Not explicit or unknown"
)

# The approved predictors, in the order used everywhere

predictors <- c(
  "explicit_binary", "acousticness", "danceability",
  "duration_minutes", "mode", "energy"
)

# Plain-English labels taken from the codebook

predictor_labels <- c(
  explicit_binary  = "Explicit (1 = explicit; ref. = not explicit or unknown)",
  acousticness     = "Acousticness (0-1 index)",
  danceability     = "Danceability (0-1 index)",
  duration_minutes = "Duration (minutes)",
  mode             = "Mode (1 = major; ref. = minor)",
  energy           = "Energy (0-1 index)"
)

# Rows left out for missing values (expected: none)

model_data <- hiphop_clean[, c("popularity", "high_popularity", predictors)]
rows_missing <- sum(!complete.cases(model_data))
print(paste("Rows with a missing model variable:", rows_missing))
stopifnot(rows_missing == 0)

n_rows <- nrow(model_data)


# =====================================================
# SECTION 2: CHECK PREDICTOR COLLINEARITY
# =====================================================

# Correlations among the six predictors; flag any above 0.8

predictor_cor <- cor(model_data[, predictors])
write.csv(predictor_cor, "output/tables/model_predictor_correlations.csv")

max_abs_cor <- max(abs(predictor_cor[upper.tri(predictor_cor)]))
print(paste("Largest absolute predictor correlation:", round(max_abs_cor, 3)))


# =====================================================
# SECTION 3: FIT BOTH MODELS
# =====================================================

model_formula_rhs <- paste(predictors, collapse = " + ")

# Model 1: regression problem (numeric target)

model_popularity <- lm(
  as.formula(paste("popularity ~", model_formula_rhs)),
  data = model_data
)

# Model 2: classification problem (linear probability model)

model_high <- lm(
  as.formula(paste("high_popularity ~", model_formula_rhs)),
  data = model_data
)

print(summary(model_popularity))
print(summary(model_high))


# =====================================================
# SECTION 4: SAVE TABLES OF ESTIMATES
# =====================================================

# Helper: turn a fitted model into a tidy table

estimates_table <- function(model) {
  s <- summary(model)$coefficients
  data.frame(
    Term = rownames(s),
    Label = c("Intercept", predictor_labels[rownames(s)[-1]]),
    Estimate = s[, "Estimate"],
    Std_error = s[, "Std. Error"],
    t_value = s[, "t value"],
    p_value = s[, "Pr(>|t|)"],
    row.names = NULL
  )
}

estimates_popularity <- estimates_table(model_popularity)
estimates_high <- estimates_table(model_high)

write.csv(estimates_popularity, "output/tables/model1_popularity_estimates.csv", row.names = FALSE)
write.csv(estimates_high, "output/tables/model2_high_popularity_estimates.csv", row.names = FALSE)


# =====================================================
# SECTION 5: WRITE OUT THE FITTED EQUATIONS
# =====================================================

# Build "target-hat = b0 + b1 x1 + ..." from the estimates

write_equation <- function(model, target, digits) {
  b <- coef(model)
  terms <- paste0(
    ifelse(b[-1] < 0, " - ", " + "),
    format(abs(round(b[-1], digits)), nsmall = digits, trim = TRUE),
    " x ", names(b)[-1]
  )
  paste0(
    target, "_hat = ",
    format(round(b[1], digits), nsmall = digits),
    paste(terms, collapse = "")
  )
}

equation_popularity <- write_equation(model_popularity, "popularity", 3)
equation_high <- write_equation(model_high, "high_popularity", 4)

print(equation_popularity)
print(equation_high)

writeLines(
  c(equation_popularity, equation_high),
  "output/tables/model_equations.txt"
)


# =====================================================
# SECTION 6: FIT MEASURES - MODEL 1
# =====================================================

predicted_popularity <- fitted(model_popularity)
residual_popularity <- residuals(model_popularity)

r2_popularity <- summary(model_popularity)$r.squared
adj_r2_popularity <- summary(model_popularity)$adj.r.squared

# Root mean squared error: typical size of a prediction error, in points

rmse_popularity <- sqrt(mean(residual_popularity^2))


# =====================================================
# SECTION 7: FIT MEASURES - MODEL 2 (LINEAR PROBABILITY)
# =====================================================

predicted_prob <- fitted(model_high)

r2_high <- summary(model_high)$r.squared
adj_r2_high <- summary(model_high)$adj.r.squared

# Predicted probabilities are NOT trimmed, rounded or capped

prob_min <- min(predicted_prob)
prob_max <- max(predicted_prob)
n_below_0 <- sum(predicted_prob < 0)
n_above_1 <- sum(predicted_prob > 1)
n_outside <- n_below_0 + n_above_1

# In OLS the average prediction equals the share of yes rows

share_yes <- mean(model_data$high_popularity)
mean_prob <- mean(predicted_prob)
stopifnot(abs(share_yes - mean_prob) < 1e-10)

# Classification table with the 0.5 cutoff

predicted_class <- ifelse(predicted_prob >= 0.5, 1, 0)

confusion <- table(
  Predicted = factor(predicted_class, levels = c(0, 1)),
  Actual = factor(model_data$high_popularity, levels = c(0, 1))
)
print(confusion)

confusion_table <- data.frame(
  Predicted = c("Predicted below median (0)", "Predicted high popularity (1)"),
  Actual_below_median = as.vector(confusion[, "0"]),
  Actual_high_popularity = as.vector(confusion[, "1"])
)
write.csv(confusion_table, "output/tables/model2_confusion_matrix.csv", row.names = FALSE)

accuracy <- mean(predicted_class == model_data$high_popularity)

# Baseline: always guess the more common category

majority_count <- max(table(model_data$high_popularity))
baseline_accuracy <- majority_count / n_rows


# =====================================================
# SECTION 8: SAVE ONE SUMMARY TABLE OF FIT MEASURES
# =====================================================

model_summary <- data.frame(
  Measure = c(
    "rows_used", "rows_missing",
    "m1_r_squared", "m1_adj_r_squared", "m1_rmse_points",
    "m2_r_squared", "m2_adj_r_squared",
    "m2_min_probability", "m2_max_probability",
    "m2_n_below_0", "m2_n_above_1", "m2_n_outside_0_1", "m2_share_outside_0_1",
    "m2_share_yes", "m2_mean_predicted_probability",
    "m2_true_negatives", "m2_false_positives",
    "m2_false_negatives", "m2_true_positives",
    "m2_n_correct", "m2_accuracy",
    "m2_majority_count", "m2_baseline_accuracy",
    "max_abs_predictor_correlation"
  ),
  Value = c(
    n_rows, rows_missing,
    r2_popularity, adj_r2_popularity, rmse_popularity,
    r2_high, adj_r2_high,
    prob_min, prob_max,
    n_below_0, n_above_1, n_outside, n_outside / n_rows,
    share_yes, mean_prob,
    confusion["0", "0"], confusion["1", "0"],
    confusion["0", "1"], confusion["1", "1"],
    sum(predicted_class == model_data$high_popularity), accuracy,
    majority_count, baseline_accuracy,
    max_abs_cor
  )
)

print(model_summary)
write.csv(model_summary, "output/tables/model_summary.csv", row.names = FALSE)


# =====================================================
# SECTION 9: EXPECTED VERSUS OBSERVED DIRECTIONS
# =====================================================

# Student's expected signs, recorded before fitting
# (documentation/model_plan.md)

expected_sign <- c(
  explicit_binary = "Negative", acousticness = "Positive",
  danceability = "Negative", duration_minutes = "Positive",
  mode = "Negative", energy = "Positive"
)

sign_word <- function(x) ifelse(x > 0, "Positive", "Negative")

direction_check <- data.frame(
  Predictor = predictors,
  Expected = expected_sign[predictors],
  Model1_slope = coef(model_popularity)[predictors],
  Model1_sign = sign_word(coef(model_popularity)[predictors]),
  Model2_slope = coef(model_high)[predictors],
  Model2_sign = sign_word(coef(model_high)[predictors]),
  row.names = NULL
)
direction_check$Model1_matches <- direction_check$Expected == direction_check$Model1_sign
direction_check$Model2_matches <- direction_check$Expected == direction_check$Model2_sign

print(direction_check)
write.csv(direction_check, "output/tables/model_expected_vs_observed.csv", row.names = FALSE)


# =====================================================
# SECTION 10: VERIFY PREDICTIONS BY HAND (THREE ROWS)
# =====================================================

# Pick three fixed rows: first, middle and last

check_rows <- c(1, 496, 991)

manual_check <- do.call(rbind, lapply(check_rows, function(i) {
  x <- unlist(model_data[i, predictors])
  b1 <- coef(model_popularity)
  b2 <- coef(model_high)
  manual_1 <- b1[1] + sum(b1[predictors] * x)
  manual_2 <- b2[1] + sum(b2[predictors] * x)
  data.frame(
    Row = i,
    track_name = hiphop_clean$track_name[i],
    t(x),
    Step_by_step_m1 = paste0(
      round(b1[1], 3), " + ",
      paste0("(", round(b1[predictors], 3), " x ", round(x, 4), ")", collapse = " + ")
    ),
    Manual_popularity = manual_1,
    Script_popularity = unname(predicted_popularity[i]),
    Actual_popularity = model_data$popularity[i],
    Manual_probability = manual_2,
    Script_probability = unname(predicted_prob[i]),
    Actual_high_popularity = model_data$high_popularity[i],
    check.names = FALSE,
    row.names = NULL
  )
}))

stopifnot(
  all(abs(manual_check$Manual_popularity - manual_check$Script_popularity) < 1e-8),
  all(abs(manual_check$Manual_probability - manual_check$Script_probability) < 1e-8)
)

print(manual_check)
write.csv(manual_check, "output/tables/model_manual_verification.csv", row.names = FALSE)


# =====================================================
# SECTION 11: SCENARIO PREDICTIONS (APPROVED CASES)
# =====================================================

med <- function(v) median(model_data[[v]])
q <- function(v, p) unname(quantile(model_data[[v]], p))

scenarios <- data.frame(
  Case = c(
    "1. Typical explicit track",
    "2. Typical non-explicit track",
    "3. Acoustic-leaning non-explicit track"
  ),
  explicit_binary = c(1, 0, 0),
  acousticness = c(med("acousticness"), med("acousticness"), q("acousticness", 0.75)),
  danceability = c(med("danceability"), med("danceability"), q("danceability", 0.25)),
  duration_minutes = rep(med("duration_minutes"), 3),
  mode = c(0, 0, 0),
  energy = rep(med("energy"), 3)
)

scenarios$Predicted_popularity <- predict(model_popularity, newdata = scenarios)
scenarios$Predicted_probability_high <- predict(model_high, newdata = scenarios)

# Flag any value outside the range observed in the data

scenarios$Outside_observed_range <- apply(scenarios[, predictors], 1, function(r) {
  any(mapply(function(v, val) val < min(model_data[[v]]) || val > max(model_data[[v]]),
             predictors, r))
})

print(scenarios)
write.csv(scenarios, "output/tables/model_scenarios.csv", row.names = FALSE)

# Arithmetic for case 1, written out for the report

b1 <- coef(model_popularity)
x1 <- unlist(scenarios[1, predictors])
writeLines(
  paste0(
    "Case 1 popularity = ", round(b1[1], 3), " + ",
    paste0("(", round(b1[predictors], 3), " x ", round(x1, 4), ")", collapse = " + "),
    " = ", round(scenarios$Predicted_popularity[1], 2)
  ),
  "output/tables/model_scenario_arithmetic.txt"
)


# =====================================================
# SECTION 12: SAVE FITTED VALUES FOR FIGURES AND HTML
# =====================================================

fitted_values <- data.frame(
  track_name = hiphop_clean$track_name,
  artists = hiphop_clean$artists,
  explicit_group = hiphop_clean$explicit_group,
  popularity = model_data$popularity,
  predicted_popularity = predicted_popularity,
  residual = residual_popularity,
  high_popularity = model_data$high_popularity,
  predicted_probability = predicted_prob
)
write.csv(fitted_values, "output/tables/model_fitted_values.csv", row.names = FALSE)


# =====================================================
# SECTION 13: FIGURE 7 - PREDICTED VERSUS ACTUAL (MODEL 1)
# =====================================================

figure_07 <- ggplot(fitted_values, aes(x = predicted_popularity, y = popularity, color = explicit_group)) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "#333333") +
  geom_point(alpha = 0.55, size = 1.8) +
  scale_color_manual(values = explicit_colors, name = "Explicit status") +
  coord_cartesian(xlim = c(0, 100), ylim = c(0, 100)) +
  labs(
    title = paste0("Predictions span only ", floor(min(predicted_popularity)), " to ",
                   ceiling(max(predicted_popularity)), "; actual scores span ",
                   min(model_data$popularity), " to ", max(model_data$popularity)),
    subtitle = paste0("Model 1: R-squared = ", round(r2_popularity, 3),
                      "; RMSE = ", round(rmse_popularity, 2), " points. Dashed line = perfect prediction."),
    x = "Predicted Spotify popularity score (0-100)",
    y = "Actual Spotify popularity score (0-100)",
    caption = figure_caption(n_rows)
  ) +
  theme_project()

ggsave("output/figures/figure_m1_predicted_actual.png", figure_07, width = 6.5, height = 4.8, dpi = 300)
ggsave("output/figures/figure_m1_predicted_actual.pdf", figure_07, width = 6.5, height = 4.8)


# =====================================================
# SECTION 14: FIGURE 8 - PREDICTION ERRORS (MODEL 1)
# =====================================================

figure_08 <- ggplot(fitted_values, aes(x = predicted_popularity, y = residual, color = explicit_group)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "#333333") +
  geom_point(alpha = 0.55, size = 1.8) +
  scale_color_manual(values = explicit_colors, name = "Explicit status") +
  labs(
    title = "Errors split into two bands: zero-score tracks and popular tracks",
    subtitle = "Model 1 prediction error (actual minus predicted) against the prediction",
    x = "Predicted Spotify popularity score (0-100)",
    y = "Prediction error (points)",
    caption = figure_caption(n_rows)
  ) +
  theme_project()

ggsave("output/figures/figure_m1_residuals.png", figure_08, width = 6.5, height = 4.8, dpi = 300)
ggsave("output/figures/figure_m1_residuals.pdf", figure_08, width = 6.5, height = 4.8)


# =====================================================
# SECTION 15: FIGURE 9 - PREDICTED PROBABILITY BY ACTUAL CLASS
# =====================================================

fitted_values$actual_class <- factor(
  ifelse(fitted_values$high_popularity == 1, "High popularity", "Below median"),
  levels = c("Below median", "High popularity")
)

class_counts <- table(fitted_values$actual_class)

figure_09 <- ggplot(fitted_values, aes(x = predicted_probability, fill = actual_class)) +
  geom_histogram(binwidth = 0.025, boundary = 0, color = "white") +
  geom_vline(xintercept = 0.5, linetype = "dashed", color = "#333333") +
  facet_wrap(~actual_class, ncol = 1,
             labeller = as_labeller(c(
               "Below median" = paste0("Actual: below median (n = ", class_counts[["Below median"]], ")"),
               "High popularity" = paste0("Actual: high popularity (n = ", class_counts[["High popularity"]], ")")
             ))) +
  scale_fill_manual(values = popularity_colors, guide = "none") +
  labs(
    title = paste0("Model 2 classifies ", round(100 * accuracy, 1), "% of tracks correctly, but the groups overlap"),
    subtitle = paste0("Linear probability model; dashed line = 0.5 cutoff. Always guessing\n",
                      "the larger group would be right ", round(100 * baseline_accuracy, 1), "% of the time."),
    x = "Predicted probability of popularity at or above 58",
    y = "Number of tracks",
    caption = figure_caption(n_rows)
  ) +
  theme_project()

ggsave("output/figures/figure_m2_probability.png", figure_09, width = 6.5, height = 4.8, dpi = 300)
ggsave("output/figures/figure_m2_probability.pdf", figure_09, width = 6.5, height = 4.8)


# =====================================================
# SECTION 16: VERIFY OUTPUT FILES
# =====================================================

model_outputs <- c(
  "output/tables/model1_popularity_estimates.csv",
  "output/tables/model2_high_popularity_estimates.csv",
  "output/tables/model_summary.csv",
  "output/tables/model2_confusion_matrix.csv",
  "output/tables/model_scenarios.csv",
  "output/tables/model_manual_verification.csv",
  "output/tables/model_expected_vs_observed.csv",
  "output/figures/figure_m1_predicted_actual.png",
  "output/figures/figure_m1_residuals.png",
  "output/figures/figure_m2_probability.png"
)
stopifnot(all(file.exists(model_outputs)))
print("All model outputs saved.")
