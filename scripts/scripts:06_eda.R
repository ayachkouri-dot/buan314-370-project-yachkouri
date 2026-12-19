# =====================================================
# 06_eda.R
# PURPOSE: Explore hip-hop popularity and its
# relationships with musical characteristics
# =====================================================


# =====================================================
# SECTION 1: DEFINE THE APPROVED EXPLORATION PLAN
# =====================================================

# Record our approved research sub-questions,
# variables, statistical methods and visualizations.
#
# Only create the plan if it does not already exist.
# This protects findings we add later from being
# overwritten when the script is rerun.

if (!file.exists("documentation/eda_plan.csv")) {
  
  eda_plan <- read.table(
    text = "
1|How are popularity scores distributed?|popularity|Mean, median, SD, quartiles|Histogram|Understand popularity
2|How are musical characteristics distributed?|Numeric musical characteristics|Mean, median, SD, quartiles|Histograms and box plots|Understand musical characteristics
3|How common are explicit tracks and major or minor modes?|explicit, mode|Counts and percentages|Bar charts|Understand musical characteristics
4|Do explicit tracks have different popularity scores?|explicit, popularity|Group means and medians|Box plot|Identify characteristics associated with popularity
5|Are more danceable tracks more popular?|danceability, popularity|Correlation|Scatter plot|Identify characteristics associated with popularity
6|Are more acoustic tracks more popular?|acousticness, popularity|Correlation|Scatter plot|Identify characteristics associated with popularity
7|Are shorter or longer songs more popular?|duration_minutes, popularity|Correlation|Scatter plot|Identify characteristics associated with popularity
8|How do other musical characteristics relate to popularity?|energy, loudness, speechiness, instrumentalness, liveness, valence, tempo, popularity|Pairwise correlations|Scatter plots|Identify characteristics associated with popularity
9|Does explicit status or mode relate to high popularity?|explicit, mode, high_popularity|Group proportions|Grouped bar chart|Identify characteristics associated with higher popularity
10|Does the danceability relationship differ by explicit status?|danceability, explicit, popularity|Within-group correlations|Faceted scatter plot|Inform production choices
11|Do zero popularity scores or unusual observations affect our findings?|popularity, musical characteristics, time_signature|Sensitivity analysis and unusual-value checks|Comparison charts|Evaluate reliability of findings
12|Which characteristics have the strongest correlations with popularity?|Numeric characteristics, popularity, high_popularity|Correlation matrix|Heat map|Identify characteristics associated with popularity
",
    sep = "|",
    header = FALSE,
    quote = "",
    comment.char = "",
    stringsAsFactors = FALSE,
    col.names = c(
      "Question_number",
      "Research_question",
      "Variables",
      "Statistical_method",
      "Chart",
      "Research_objective"
    )
  )
  
  
  # =====================================================
  # SECTION 2: RECORD STUDENT EXPECTATIONS
  # =====================================================
  
  # Preserve expectations before formal cleaned-data
  # analysis. These were informed by our earlier
  # preliminary viability screen.
  
  eda_plan$What_I_expect <- c(
    
    "I expect it to be right skewed or bell shaped for popularity scores, meaning I expect most of the songs to have lower popularity or average populartiy.",
    
    "Since we're focusing on hiphop I don't expect much variation, so I'm curious to see in the small variation that there is if there is a noticeable difference in popularity score.",
    
    "For hip hop, explicit and minor.",
    
    "More.",
    
    "For hip hop, maybe, but for most songs I would say no simply because music that focuses on danceability is very similar and quite frankly an oversaturated market.",
    
    "Unsure.",
    
    "Shorter, because I feel like it would lead to people wanting more and listening again.",
    
    "Energy",
    
    "I think being explicit and being in a minor key to relate to higher popularity for hip hop because I think that is the industry standard for that type of music.",
    
    "I think danceability will be a more important factor for explicit tracks, because danceable explicit tracks seem less common to me.",
    
    "Its possible 0 popularity scores can show us which characteristics to not emphasize, but I would say that marketing also plays a huge role in music and that data wasn't reported on.",
    
    "I think instrumentallness will have a negative correlation and energy will have a positive correlation."
  )
  
  
  # Leave findings blank until analysis is performed
  
  eda_plan$What_I_found <- rep(
    "",
    nrow(eda_plan)
  )
  
  
  # Save the approved exploration plan
  
  write.csv(
    eda_plan,
    "documentation/eda_plan.csv",
    row.names = FALSE
  )
  
} else {
  
  # Load the existing plan if it has already been created
  
  eda_plan <- read.csv(
    "documentation/eda_plan.csv",
    stringsAsFactors = FALSE,
    na.strings = character(0)
  )
}


# =====================================================
# SECTION 3: SAVE MARKDOWN DOCUMENTATION
# =====================================================

# Convert the exploration plan into a Markdown table

markdown_header <- paste(
  "|",
  paste(names(eda_plan), collapse = " | "),
  "|"
)

markdown_separator <- paste(
  "|",
  paste(rep("---", ncol(eda_plan)), collapse = " | "),
  "|"
)

markdown_rows <- apply(
  eda_plan,
  1,
  function(row) paste(
    "|",
    paste(row, collapse = " | "),
    "|"
  )
)

# Save the exploration plan in the required format

writeLines(
  c(
    "# Approved Exploratory Data Analysis Plan",
    "",
    "Approved by student on December 18, 2026.",
    "",
    "Expectations recorded before formal cleaned-data analysis.",
    "",
    markdown_header,
    markdown_separator,
    markdown_rows
  ),
  "documentation/eda_plan.md"
)


# =====================================================
# SECTION 4: VERIFY THE EXPLORATION PLAN
# =====================================================

# Confirm all 12 questions are documented

stopifnot(nrow(eda_plan) == 12)

# Confirm all expectations have been recorded

stopifnot(
  all(nchar(trimws(eda_plan$What_I_expect)) > 0)
)

# Display the number of approved research questions

print(nrow(eda_plan))

# Verify the Markdown documentation exists

file.exists("documentation/eda_plan.md")

# Display the approved plan

if (interactive()) View(eda_plan)  # opens viewer only in RStudio, skipped by run_all.R
# =====================================================
# SECTION 5: IMPORT DATA AND DEFINE SUMMARY FUNCTION
# =====================================================

# Load the cleaned dataset and codebook

hiphop_clean <- read.csv("data/processed/hiphop_clean.csv")

codebook <- read.csv("documentation/codebook.csv")


# Create a reusable function that calculates descriptive
# statistics for any numeric variable

numeric_summary <- function(x) {
  
  # Calculate quartiles and interquartile range
  
  q1 <- unname(quantile(x, 0.25))
  q3 <- unname(quantile(x, 0.75))
  
  iqr <- IQR(x)
  
  # Calculate the boundaries used to flag outliers
  
  lower_fence <- q1 - 1.5 * iqr
  upper_fence <- q3 + 1.5 * iqr
  
  # Calculate skewness to measure distribution asymmetry
  
  skewness <- mean((x - mean(x))^3) /
    mean((x - mean(x))^2)^(3/2)
  
  # Return all summary statistics in one table
  
  data.frame(
    N = length(x),
    Mean = mean(x),
    Median = median(x),
    SD = sd(x),
    Minimum = min(x),
    Q1 = q1,
    Q3 = q3,
    Maximum = max(x),
    IQR = iqr,
    Skewness = skewness,
    Outlier_count = sum(
      x < lower_fence | x > upper_fence
    )
  )
}


# =====================================================
# SECTION 6: QUESTION 1 - POPULARITY DISTRIBUTION
# =====================================================

# Calculate descriptive statistics for popularity scores

popularity_summary <- numeric_summary(
  hiphop_clean$popularity
)

# Display the summary

print(popularity_summary, digits = 4)

# Save the summary table

write.csv(
  popularity_summary,
  "output/tables/eda_q01_popularity.csv",
  row.names = FALSE
)


# Calculate the percentage of tracks with zero popularity

zero_popularity_summary <- data.frame(
  
  Total_tracks = nrow(hiphop_clean),
  
  Zero_popularity_tracks = sum(
    hiphop_clean$popularity == 0
  ),
  
  Zero_popularity_percent = mean(
    hiphop_clean$popularity == 0
  ) * 100
)

# Display the zero-popularity statistics

print(zero_popularity_summary)

# Save the results

write.csv(
  zero_popularity_summary,
  "output/tables/eda_q01_zero_popularity.csv",
  row.names = FALSE
)


# =====================================================
# SECTION 7: QUESTION 2 - MUSICAL CHARACTERISTICS
# =====================================================

# Select the numeric musical characteristics
# Duration is measured in minutes for easier interpretation

musical_variables <- c(
  "duration_minutes",
  "danceability",
  "energy",
  "loudness",
  "speechiness",
  "acousticness",
  "instrumentalness",
  "liveness",
  "valence",
  "tempo"
)

# Calculate descriptive statistics for every characteristic

musical_summaries <- do.call(
  rbind,
  lapply(
    musical_variables,
    function(variable) {
      
      data.frame(
        Variable = variable,
        numeric_summary(hiphop_clean[[variable]])
      )
    }
  )
)

# Add descriptions using the codebook

musical_summaries$Description <- codebook$Description[
  match(musical_summaries$Variable, codebook$Variable)
]

# Add the units used to measure each characteristic

musical_summaries$Units <- codebook$Units[
  match(musical_summaries$Variable, codebook$Variable)
]

# Display the statistical results

print(musical_summaries, digits = 4)

if (interactive()) View(musical_summaries)  # opens viewer only in RStudio, skipped by run_all.R

# Save the table

write.csv(
  musical_summaries,
  "output/tables/eda_q02_musical_characteristics.csv",
  row.names = FALSE
)


# =====================================================
# SECTION 8: QUESTION 3 - EXPLICIT STATUS AND MODE
# =====================================================

# Count explicitly labeled tracks

explicit_counts <- table(hiphop_clean$explicit)

explicit_summary <- data.frame(
  
  Variable = "Explicit status",
  
  Category = ifelse(
    names(explicit_counts) == "True",
    "Explicit",
    "Not explicit or unknown"
  ),
  
  Count = as.integer(explicit_counts),
  
  Total_tracks = nrow(hiphop_clean),
  
  Percent = as.numeric(
    prop.table(explicit_counts) * 100
  )
)


# Count tracks in minor and major musical modes

mode_counts <- table(hiphop_clean$mode)

mode_summary <- data.frame(
  
  Variable = "Musical mode",
  
  Category = ifelse(
    names(mode_counts) == "0",
    "Minor",
    "Major"
  ),
  
  Count = as.integer(mode_counts),
  
  Total_tracks = nrow(hiphop_clean),
  
  Percent = as.numeric(
    prop.table(mode_counts) * 100
  )
)

# Combine the categorical summaries into one table

categorical_summary <- rbind(
  explicit_summary,
  mode_summary
)

# Flag any category containing fewer than 30 observations

categorical_summary$Small_group <- ifelse(
  categorical_summary$Count < 30,
  "Yes",
  "No"
)

# Display the results

print(categorical_summary)

# Save the table

write.csv(
  categorical_summary,
  "output/tables/eda_q03_categories.csv",
  row.names = FALSE
)
# =====================================================
# SECTION 9: QUESTION 4 - EXPLICIT STATUS AND POPULARITY
# =====================================================

# Create readable labels for explicit status

explicit_group <- ifelse(
  hiphop_clean$explicit == "True",
  "Explicit",
  "Not explicit or unknown"
)

# Separate popularity scores by explicit status

explicit_popularity_groups <- split(
  hiphop_clean$popularity,
  explicit_group
)

# Calculate popularity statistics for each group

explicit_popularity <- do.call(
  rbind,
  lapply(
    names(explicit_popularity_groups),
    function(group) {
      
      x <- explicit_popularity_groups[[group]]
      
      data.frame(
        Explicit_status = group,
        N = length(x),
        Mean_popularity = mean(x),
        Median_popularity = median(x),
        SD_popularity = sd(x),
        Small_group = length(x) < 30
      )
    }
  )
)

# Display and save the results

print(explicit_popularity)

write.csv(
  explicit_popularity,
  "output/tables/eda_q04_explicit_popularity.csv",
  row.names = FALSE
)


# =====================================================
# SECTION 10: DEFINE A CORRELATION SUMMARY FUNCTION
# =====================================================

# Create a reusable function that measures the Pearson
# correlation between a variable and popularity

popularity_correlation <- function(variable) {
  
  x <- hiphop_clean[[variable]]
  y <- hiphop_clean$popularity
  
  data.frame(
    Variable = variable,
    
    Description = codebook$Description[
      match(variable, codebook$Variable)
    ],
    
    N = length(x),
    
    Pearson_correlation = cor(x, y)
  )
}


# =====================================================
# SECTION 11: QUESTION 5 - DANCEABILITY AND POPULARITY
# =====================================================

danceability_results <- popularity_correlation(
  "danceability"
)

print(danceability_results)

write.csv(
  danceability_results,
  "output/tables/eda_q05_danceability_popularity.csv",
  row.names = FALSE
)


# =====================================================
# SECTION 12: QUESTION 6 - ACOUSTICNESS AND POPULARITY
# =====================================================

acousticness_results <- popularity_correlation(
  "acousticness"
)

print(acousticness_results)

write.csv(
  acousticness_results,
  "output/tables/eda_q06_acousticness_popularity.csv",
  row.names = FALSE
)


# =====================================================
# SECTION 13: QUESTION 7 - DURATION AND POPULARITY
# =====================================================

duration_results <- popularity_correlation(
  "duration_minutes"
)

print(duration_results)

write.csv(
  duration_results,
  "output/tables/eda_q07_duration_popularity.csv",
  row.names = FALSE
)


# =====================================================
# SECTION 14: QUESTION 8 - OTHER MUSICAL CHARACTERISTICS
# =====================================================

# Select our remaining continuous musical variables

other_variables <- c(
  "energy",
  "loudness",
  "speechiness",
  "instrumentalness",
  "liveness",
  "valence",
  "tempo"
)

# Calculate their correlations with popularity

other_correlations <- do.call(
  rbind,
  lapply(
    other_variables,
    popularity_correlation
  )
)

# Sort correlations from strongest to weakest
# using their absolute values

other_correlations <- other_correlations[
  order(
    abs(other_correlations$Pearson_correlation),
    decreasing = TRUE
  ),
]

# Display and save the results

print(other_correlations)

write.csv(
  other_correlations,
  "output/tables/eda_q08_other_characteristics.csv",
  row.names = FALSE
)


# =====================================================
# SECTION 15: QUESTION 9 - HIGH POPULARITY BY GROUP
# =====================================================

# Create a function that calculates the percentage
# of highly popular tracks within a category

high_popularity_summary <- function(group, variable_name) {
  
  groups <- split(
    hiphop_clean$high_popularity,
    group
  )
  
  do.call(
    rbind,
    lapply(
      names(groups),
      function(category) {
        
        x <- groups[[category]]
        
        data.frame(
          Variable = variable_name,
          Category = category,
          Total_tracks = length(x),
          Highly_popular_tracks = sum(x == 1),
          Below_median_tracks = sum(x == 0),
          High_popularity_percent = mean(x) * 100,
          Small_group = length(x) < 30
        )
      }
    )
  )
}


# Calculate high-popularity percentages by explicit status

explicit_high_popularity <- high_popularity_summary(
  explicit_group,
  "Explicit status"
)

# Create readable labels for musical mode

mode_group <- ifelse(
  hiphop_clean$mode == 0,
  "Minor",
  "Major"
)

# Calculate high-popularity percentages by musical mode

mode_high_popularity <- high_popularity_summary(
  mode_group,
  "Musical mode"
)

# Combine both sets of results

high_popularity_results <- rbind(
  explicit_high_popularity,
  mode_high_popularity
)

# Display and save the results

print(high_popularity_results)

write.csv(
  high_popularity_results,
  "output/tables/eda_q09_high_popularity.csv",
  row.names = FALSE
)
# =====================================================
# SECTION 16: QUESTION 10 - DANCEABILITY BY EXPLICIT STATUS
# =====================================================

# Separate tracks by their explicit status

danceability_groups <- split(
  hiphop_clean,
  explicit_group
)

# Calculate the correlation between danceability
# and popularity separately within each group

danceability_by_explicit <- do.call(
  rbind,
  lapply(
    names(danceability_groups),
    function(group) {
      
      d <- danceability_groups[[group]]
      
      data.frame(
        Explicit_status = group,
        N = nrow(d),
        Mean_danceability = mean(d$danceability),
        Mean_popularity = mean(d$popularity),
        Correlation = cor(
          d$danceability,
          d$popularity
        ),
        Small_group = nrow(d) < 30
      )
    }
  )
)

# Display and save the three-variable comparison

print(danceability_by_explicit)

write.csv(
  danceability_by_explicit,
  "output/tables/eda_q10_danceability_by_explicit.csv",
  row.names = FALSE
)


# =====================================================
# SECTION 17: QUESTION 11 - ZERO POPULARITY BY GROUP
# =====================================================

# Investigate whether zero popularity scores are
# more common in one explicit-status category

zero_by_explicit <- do.call(
  rbind,
  lapply(
    names(danceability_groups),
    function(group) {
      
      d <- danceability_groups[[group]]
      
      data.frame(
        Explicit_status = group,
        Total_tracks = nrow(d),
        Zero_tracks = sum(d$popularity == 0),
        Zero_percent = mean(d$popularity == 0) * 100,
        Mean_all_tracks = mean(d$popularity),
        Positive_tracks = sum(d$popularity > 0),
        Mean_positive_only = mean(
          d$popularity[d$popularity > 0]
        )
      )
    }
  )
)

# Display and save the comparison

print(zero_by_explicit)

write.csv(
  zero_by_explicit,
  "output/tables/eda_q11_zero_by_explicit.csv",
  row.names = FALSE
)


# =====================================================
# SECTION 18: CREATE TEMPORARY SENSITIVITY DATASETS
# =====================================================

# Create a temporary copy of the cleaned dataset

sensitivity_data <- hiphop_clean

# Convert explicit status into a binary variable
# 1 = Explicit
# 0 = Not explicit or unknown

sensitivity_data$explicit_binary <- as.integer(
  sensitivity_data$explicit == "True"
)

# Create a temporary subset containing only tracks
# with popularity scores greater than zero

positive_only <- subset(
  sensitivity_data,
  popularity > 0
)

# Create a second temporary subset excluding the
# 11 documented time signature exceptions

standard_time_signature <- subset(
  sensitivity_data,
  time_signature %in% 3:7
)

# Display the sample sizes of each dataset

print(nrow(sensitivity_data))
print(nrow(positive_only))
print(nrow(standard_time_signature))


# =====================================================
# SECTION 19: COMPARE CORRELATIONS ACROSS DATASETS
# =====================================================

# Include the continuous musical characteristics
# and the two binary musical variables

sensitivity_variables <- c(
  musical_variables,
  "explicit_binary",
  "mode"
)

# Compare each characteristic's popularity correlation
# across the original and temporary subsets

correlation_sensitivity <- do.call(
  rbind,
  lapply(
    sensitivity_variables,
    function(variable) {
      
      full <- cor(
        sensitivity_data[[variable]],
        sensitivity_data$popularity
      )
      
      positive <- cor(
        positive_only[[variable]],
        positive_only$popularity
      )
      
      standard <- cor(
        standard_time_signature[[variable]],
        standard_time_signature$popularity
      )
      
      data.frame(
        Variable = variable,
        Full_sample_N = nrow(sensitivity_data),
        Full_sample_r = full,
        Positive_only_N = nrow(positive_only),
        Positive_only_r = positive,
        Change_without_zeros = positive - full,
        Standard_time_N = nrow(standard_time_signature),
        Standard_time_r = standard,
        Change_without_time_exceptions = standard - full
      )
    }
  )
)

# Flag variables whose correlations change
# by at least 0.10 after excluding zero scores

correlation_sensitivity$Large_change <- abs(
  correlation_sensitivity$Change_without_zeros
) >= 0.10

# Display results

print(correlation_sensitivity, digits = 4)

if (interactive()) View(correlation_sensitivity)  # opens viewer only in RStudio, skipped by run_all.R

# Save the sensitivity analysis

write.csv(
  correlation_sensitivity,
  "output/tables/eda_q11_correlation_sensitivity.csv",
  row.names = FALSE
)


# =====================================================
# SECTION 20: VERIFY ORIGINAL SAMPLE WAS PRESERVED
# =====================================================

# Confirm that no observations were permanently removed

stopifnot(nrow(hiphop_clean) == 991)

print("Sensitivity analysis complete.")
print("Original cleaned dataset remains unchanged.")
# =====================================================
# SECTION 21: PREPARE CORRELATION MATRIX
# =====================================================

# Load ggplot2 for visualization

library(ggplot2)

# Select numeric and binary variables

correlation_variables <- c(
  "popularity",
  "high_popularity",
  "duration_ms",
  musical_variables,
  "explicit_binary",
  "mode"
)

# Exclude unordered categorical codes such as key
# and the documented time signature variable

matrix_data <- sensitivity_data[
  , correlation_variables
]

# Calculate Pearson correlations

correlation_matrix <- cor(
  matrix_data,
  use = "complete.obs"
)

# Display the sample size and correlation matrix

print(nrow(matrix_data))

print(round(correlation_matrix, 2))

# Save the complete correlation matrix

write.csv(
  correlation_matrix,
  "output/tables/eda_q12_correlation_matrix.csv"
)


# =====================================================
# SECTION 22: IDENTIFY STRONGER CORRELATION PAIRS
# =====================================================

# Select only the upper triangle of the matrix
# This avoids counting each relationship twice

pair_indices <- which(
  upper.tri(correlation_matrix),
  arr.ind = TRUE
)

# Create a table of variable pairs and correlations

correlation_pairs <- data.frame(
  
  Variable_1 = rownames(correlation_matrix)[
    pair_indices[, 1]
  ],
  
  Variable_2 = colnames(correlation_matrix)[
    pair_indices[, 2]
  ],
  
  Correlation = correlation_matrix[pair_indices]
)

# Retain correlations with absolute values of
# at least 0.20, as required by the project

strong_pairs <- subset(
  correlation_pairs,
  abs(Correlation) >= 0.20
)

# Sort from strongest to weakest

strong_pairs <- strong_pairs[
  order(
    abs(strong_pairs$Correlation),
    decreasing = TRUE
  ),
]

print(strong_pairs)

write.csv(
  strong_pairs,
  "output/tables/eda_q12_strong_pairs.csv",
  row.names = FALSE
)


# =====================================================
# SECTION 23: RANK CORRELATIONS WITH BOTH TARGETS
# =====================================================

# Exclude the outcome variables from the predictor list

predictor_variables <- setdiff(
  correlation_variables,
  c(
    "popularity",
    "high_popularity",
    "duration_ms"
  )
)

# Use duration in minutes rather than including
# two versions of the same predictor

target_correlations <- data.frame(
  
  Variable = predictor_variables,
  
  Numeric_popularity_r = correlation_matrix[
    predictor_variables,
    "popularity"
  ],
  
  Binary_popularity_r = correlation_matrix[
    predictor_variables,
    "high_popularity"
  ]
)

# Sort by absolute correlation with numeric popularity

target_correlations <- target_correlations[
  order(
    abs(target_correlations$Numeric_popularity_r),
    decreasing = TRUE
  ),
]

print(target_correlations)

write.csv(
  target_correlations,
  "output/tables/eda_q12_popularity_correlations.csv",
  row.names = FALSE
)


# =====================================================
# SECTION 24: COMPARE WITH PRELIMINARY CORRELATIONS
# =====================================================

# Reconstruct the original hip-hop preview dataset
# before the nine duplicate records were removed

spotify_preview <- read.csv("data/raw/dataset.csv")

hiphop_before_cleaning <- subset(
  spotify_preview,
  track_genre == "hip-hop"
)

# Create equivalent derived variables for comparison

hiphop_before_cleaning$duration_minutes <-
  hiphop_before_cleaning$duration_ms / 60000

hiphop_before_cleaning$explicit_binary <- as.integer(
  hiphop_before_cleaning$explicit == "True"
)

preview_median <- median(
  hiphop_before_cleaning$popularity
)

hiphop_before_cleaning$high_popularity <- as.integer(
  hiphop_before_cleaning$popularity >= preview_median
)

# Calculate correlations before cleaning

preview_matrix <- cor(
  hiphop_before_cleaning[, correlation_variables],
  use = "complete.obs"
)

# Compare correlations before and after cleaning

preview_comparison <- correlation_pairs

preview_comparison$Before_cleaning <-
  preview_matrix[pair_indices]

preview_comparison$After_cleaning <-
  correlation_matrix[pair_indices]

preview_comparison$Change <-
  preview_comparison$After_cleaning -
  preview_comparison$Before_cleaning

# Identify changes greater than 0.05 in magnitude

preview_comparison$Large_change <- abs(
  preview_comparison$Change
) > 0.05

# Display flagged changes

print(
  subset(preview_comparison, Large_change)
)

# Save the comparison

write.csv(
  preview_comparison,
  "output/tables/eda_q12_preview_comparison.csv",
  row.names = FALSE
)


# =====================================================
# SECTION 25: PREPARE HEAT MAP LABELS
# =====================================================

# Convert the correlation matrix into a format
# that ggplot2 can use

heatmap_data <- as.data.frame(
  as.table(correlation_matrix)
)

names(heatmap_data) <- c(
  "Variable_1",
  "Variable_2",
  "Correlation"
)

# Create readable labels based on our codebook

heatmap_labels <- c(
  popularity = "Popularity",
  high_popularity = "High popularity",
  duration_ms = "Duration (ms)",
  duration_minutes = "Duration (min)",
  danceability = "Danceability",
  energy = "Energy",
  loudness = "Loudness",
  speechiness = "Speechiness",
  acousticness = "Acousticness",
  instrumentalness = "Instrumentalness",
  liveness = "Liveness",
  valence = "Valence",
  tempo = "Tempo",
  explicit_binary = "Explicit status",
  mode = "Musical mode"
)

heatmap_data$Label_1 <- factor(
  heatmap_labels[
    as.character(heatmap_data$Variable_1)
  ],
  levels = unname(heatmap_labels[correlation_variables])
)

heatmap_data$Label_2 <- factor(
  heatmap_labels[
    as.character(heatmap_data$Variable_2)
  ],
  levels = unname(heatmap_labels[correlation_variables])
)


# =====================================================
# SECTION 26: GENERATE THE CORRELATION HEAT MAP
# =====================================================

# Use a diverging color palette centered at zero
# Blue = negative correlation
# White = correlation near zero
# Red = positive correlation

correlation_heatmap <- ggplot(
  heatmap_data,
  aes(
    x = Label_2,
    y = Label_1,
    fill = Correlation
  )
) +
  
  geom_tile(color = "white") +
  
  geom_text(
    aes(
      label = sprintf("%.2f", Correlation),
      color = ifelse(
        abs(Correlation) > 0.65,
        "white",
        "black"
      )
    ),
    size = 3
  ) +
  
  scale_color_identity() +
  
  scale_fill_gradient2(
    low = "#2166AC",
    mid = "white",
    high = "#B2182B",
    midpoint = 0,
    limits = c(-1, 1),
    name = "Pearson r"
  ) +
  
  scale_y_discrete(
    limits = rev(
      unname(heatmap_labels[correlation_variables])
    )
  ) +
  
  labs(
    title = "Correlations Among Hip-Hop Track Characteristics",
    subtitle = "991 unique Spotify hip-hop tracks",
    x = NULL,
    y = NULL,
    caption = paste(
      "Source: Spotify Tracks Dataset, Hugging Face.",
      "Correlations do not establish causality."
    )
  ) +
  
  coord_fixed() +
  
  theme_minimal() +
  
  theme(
    axis.text.x = element_text(
      angle = 45,
      hjust = 1
    ),
    panel.grid = element_blank(),
    plot.title = element_text(face = "bold")
  )

# Display the heat map in RStudio

print(correlation_heatmap)

# Save a high-resolution copy for the research paper

ggsave(
  filename = "output/figures/eda_q12_correlation_heatmap.png",
  plot = correlation_heatmap,
  width = 12,
  height = 10,
  dpi = 300
)

# Verify that the figure was saved

file.exists(
  "output/figures/eda_q12_correlation_heatmap.png"
)
# =====================================================
# SECTION 27: RECORD STUDENT FINDINGS
# =====================================================

# Record the student's interpretations of the results
# Original expectations remain unchanged

stopifnot(
  identical(as.integer(eda_plan$Question_number), 1:12)
)

eda_plan$What_I_found <- c(
  
  # Question 1
  
  "I found that the mean of 38.08 is much lower than the median of 58, and there is a slight negative skewness of -0.188. I had thought that most tracks would have lower popularity, but found that a majority scored higher than the mean and 51.3% scored at or above the median, even when including songs with zero popularity.",
  
  # Question 2
  
  "I expected limited variation in musical characteristics because all tracks belong to the same genre. While this was somewhat true for danceability, which had an IQR of 0.145, energy and valence had larger IQRs of 0.228 and 0.334. Tempo also ranged from approximately 63 to 214 BPM, suggesting that hip-hop is more musically diverse than I initially expected.",
  
  # Question 3
  
  "A minority of tracks were labeled explicit (31.7%), and only 90 of the 508 highly popular tracks were labeled explicit. Minor-mode tracks represented a slight majority of all tracks (52.1%) and 297 of the 508 highly popular tracks.",
  
  # Question 4
  
  "Explicit tracks were actually less popular, with an average popularity of 23.63 compared to 44.79 for tracks not marked explicit or with unknown status. This makes me wonder whether wider audience reach, radio exposure, and audience tolerance may help explain the difference, although these factors were not measured.",
  
  # Question 5
  
  "Greater danceability was associated with lower popularity among hip-hop tracks, with a correlation of -0.276. This was consistent with my general expectation that more danceable music would not necessarily be more popular.",
  
  # Question 6
  
  "I found a weak positive correlation between acousticness and hip-hop popularity (+0.277). Compared to the other musical characteristics examined, it had the strongest positive correlation with numeric popularity.",
  
  # Question 7
  
  "I found a weak positive correlation between duration and hip-hop popularity (+0.109), suggesting that longer songs tended to be more popular, contrary to my initial belief.",
  
  # Question 8
  
  "Energy, loudness, and instrumentalness had correlations of +0.070, -0.094, and +0.070 with popularity, respectively, indicating negligible linear relationships. This was surprising because I expected energy to have a strong positive correlation. The remaining characteristics examined in this question also had absolute correlation values below 0.10.",
  
  # Question 9
  
  "Tracks not marked explicit or with unknown explicit status were more than twice as likely to achieve popularity at or above the median compared to explicit tracks (61.7% versus 28.7%), contradicting my initial prediction. However, minor-mode tracks were more likely to achieve high popularity than major-mode tracks (57.6% versus 44.4%), supporting my initial prediction.",
  
  # Question 10
  
  "Both categories had weak negative correlations between danceability and popularity. The negative relationship was stronger among tracks not marked explicit or with unknown explicit status (-0.251) than explicit tracks (-0.170). This contradicts my prediction that danceability would have a stronger relationship with popularity in explicit tracks.",
  
  # Question 11
  
  "Several findings were sensitive to the inclusion of zero-popularity tracks. The average popularity gap between explicit-status groups fell from 21.16 to 4.87 points when temporarily excluding zero scores. Five correlations changed by at least 0.10. Marketing remains an important factor that was not measured in this dataset.",
  
  # Question 12
  
  "I expected instrumentalness and energy to have strong correlations but found that both had weak positive correlations of approximately 0.070. Instead, explicit status (-0.303), acousticness (+0.277), and danceability (-0.276) had the strongest absolute correlations with numeric popularity."
)


# =====================================================
# SECTION 28: SAVE THE COMPLETED EXPLORATION PLAN
# =====================================================

# Save the plan containing both original expectations
# and observed findings

write.csv(
  eda_plan,
  "documentation/eda_plan.csv",
  row.names = FALSE
)

# Rebuild the Markdown table

markdown_header <- paste(
  "|",
  paste(names(eda_plan), collapse = " | "),
  "|"
)

markdown_separator <- paste(
  "|",
  paste(rep("---", ncol(eda_plan)), collapse = " | "),
  "|"
)

markdown_rows <- apply(
  eda_plan,
  1,
  function(row) paste(
    "|",
    paste(row, collapse = " | "),
    "|"
  )
)

# Save the completed Markdown documentation

writeLines(
  c(
    "# Completed Exploratory Data Analysis Plan",
    "",
    "Expectations recorded before formal cleaned-data analysis.",
    "",
    "Findings written by the student with AI-assisted accuracy review.",
    "",
    markdown_header,
    markdown_separator,
    markdown_rows
  ),
  "documentation/eda_plan.md"
)

# Confirm that all 12 findings have been recorded

stopifnot(
  all(nchar(trimws(eda_plan$What_I_found)) > 0)
)

print("All 12 EDA findings recorded.")

# Display the completed plan

if (interactive()) View(eda_plan)  # opens viewer only in RStudio, skipped by run_all.R