# =====================================================
# 08_figures.R
# PURPOSE: Generate report-quality research figures
# =====================================================


# =====================================================
# SECTION 1: LOAD PROJECT STYLE AND DATA
# =====================================================

# Load our consistent visualization theme and colors
# Use the actual filename in our scripts folder

style_path <- "scripts/scripts:07_figure_style.R"

# Confirm that the style script exists and is saved

stopifnot(
  file.exists(style_path),
  file.info(style_path)$size > 0
)

source(style_path)

# Import the cleaned dataset

hiphop_clean <- read.csv("data/processed/hiphop_clean.csv")

# Import the codebook

codebook <- read.csv("documentation/codebook.csv")


# =====================================================
# SECTION 2: FIGURE 1 - POPULARITY DISTRIBUTION
# =====================================================

# Calculate the median and zero-popularity percentage

median_popularity <- median(hiphop_clean$popularity)

zero_percent <- mean(
  hiphop_clean$popularity == 0
) * 100

# Create a histogram with one bin per popularity score

figure_01 <- ggplot(
  hiphop_clean,
  aes(x = popularity)
) +
  
  geom_histogram(
    binwidth = 1,
    boundary = -0.5,
    fill = distribution_color,
    color = "white",
    linewidth = 0.15
  ) +
  
  # Add a dashed reference line at the median
  
  geom_vline(
    xintercept = median_popularity,
    color = "#333333",
    linetype = "dashed",
    linewidth = 0.8
  ) +
  
  # Set the horizontal axis
  
  scale_x_continuous(
    breaks = seq(0, 100, 10)
  ) +
  
  # Add titles, axis labels and source caption
  
  labs(
    title = "Nearly 29% of hip-hop tracks have zero popularity",
    subtitle = paste0(
      "Median popularity = ",
      median_popularity,
      " (dashed line)"
    ),
    x = "Spotify popularity score (0–100)",
    y = "Number of tracks",
    caption = figure_caption(nrow(hiphop_clean))
  ) +
  
  # Apply our consistent project appearance
  
  theme_project()

# Display the finished figure

print(figure_01)


# =====================================================
# SECTION 3: VERIFY THE NUMBERS BEHIND FIGURE 1
# =====================================================

# Count tracks at every possible popularity score

popularity_frequency <- as.data.frame(
  table(
    factor(
      hiphop_clean$popularity,
      levels = 0:100
    )
  )
)

# Give the table meaningful column names

names(popularity_frequency) <- c(
  "Popularity_score",
  "Track_count"
)

# Verify that the frequencies account for all tracks

stopifnot(
  sum(popularity_frequency$Track_count) ==
    nrow(hiphop_clean)
)

# Display frequencies for scores present in the dataset

print(
  subset(popularity_frequency, Track_count > 0)
)

# Display the percentage with zero popularity

print(zero_percent)

# Save the data behind the visualization

write.csv(
  popularity_frequency,
  "output/tables/figure_q01_popularity_frequency.csv",
  row.names = FALSE
)


# =====================================================
# SECTION 4: SAVE FIGURE 1
# =====================================================

# Save a high-resolution PNG version

ggsave(
  "output/figures/figure_q01_popularity.png",
  plot = figure_01,
  width = 6.5,
  height = 4.5,
  dpi = 300
)

# Save a PDF version for the LaTeX research report

ggsave(
  "output/figures/figure_q01_popularity.pdf",
  plot = figure_01,
  width = 6.5,
  height = 4.5
)


# =====================================================
# SECTION 5: VERIFY SAVED FIGURES
# =====================================================

file.exists("output/figures/figure_q01_popularity.png")

file.exists("output/figures/figure_q01_popularity.pdf")
# =====================================================
# SECTION 6: FIGURE 2 - EXPLICIT STATUS AND POPULARITY
# =====================================================

# Create readable labels for explicit status

hiphop_clean$explicit_group <- factor(
  ifelse(
    hiphop_clean$explicit == "True",
    "Explicit",
    "Not explicit or unknown"
  ),
  levels = c(
    "Explicit",
    "Not explicit or unknown"
  )
)

# Create a box plot comparing popularity distributions

figure_02 <- ggplot(
  hiphop_clean,
  aes(
    x = explicit_group,
    y = popularity,
    fill = explicit_group
  )
) +
  
  geom_boxplot(
    width = 0.5,
    alpha = 0.8
  ) +
  
  # Display each group's mean as a white diamond
  
  stat_summary(
    fun = mean,
    geom = "point",
    shape = 23,
    size = 3,
    fill = "white",
    color = "black"
  ) +
  
  # Apply our established category colors
  
  scale_fill_manual(
    values = explicit_colors
  ) +
  
  scale_y_continuous(
    breaks = seq(0, 100, 20)
  ) +
  
  labs(
    title = "Explicit tracks had a median popularity of zero",
    subtitle = "The other group had a median of 59. Diamonds show means.",
    x = "Explicit status",
    y = "Spotify popularity score (0-100)",
    caption = figure_caption(nrow(hiphop_clean))
  ) +
  
  theme_project() +
  
  # Remove redundant legend because the categories
  # are already identified on the horizontal axis
  
  theme(
    legend.position = "none"
  )

# Display the figure

print(figure_02)


# =====================================================
# SECTION 7: VERIFY THE NUMBERS BEHIND FIGURE 2
# =====================================================

# Calculate the distribution statistics for each group

figure_02_summary <- do.call(
  rbind,
  lapply(
    split(
      hiphop_clean$popularity,
      hiphop_clean$explicit_group
    ),
    function(x) {
      
      data.frame(
        N = length(x),
        Mean = mean(x),
        Median = median(x),
        Q1 = unname(quantile(x, 0.25)),
        Q3 = unname(quantile(x, 0.75)),
        SD = sd(x)
      )
    }
  )
)

# Convert row names into a readable category column

figure_02_summary$Explicit_status <- rownames(
  figure_02_summary
)

# Display the summary

print(figure_02_summary)

# Save the numbers behind the figure

write.csv(
  figure_02_summary,
  "output/tables/figure_q04_explicit_summary.csv",
  row.names = FALSE
)


# =====================================================
# SECTION 8: SAVE FIGURE 2
# =====================================================

# Save the PNG version

ggsave(
  "output/figures/figure_q04_explicit_popularity.png",
  plot = figure_02,
  width = 6.5,
  height = 4.5,
  dpi = 300
)

# Save the PDF version

ggsave(
  "output/figures/figure_q04_explicit_popularity.pdf",
  plot = figure_02,
  width = 6.5,
  height = 4.5
)


# =====================================================
# SECTION 9: VERIFY SAVED FIGURES
# =====================================================

file.exists(
  "output/figures/figure_q04_explicit_popularity.png"
)

file.exists(
  "output/figures/figure_q04_explicit_popularity.pdf"
)
# =====================================================
# SECTION 10: FIGURE 3 - ACOUSTICNESS AND POPULARITY
# =====================================================

# Calculate the overall Pearson correlation

acousticness_r <- cor(
  hiphop_clean$acousticness,
  hiphop_clean$popularity
)

# Create a scatter plot showing three variables

figure_03 <- ggplot(
  hiphop_clean,
  aes(
    x = acousticness,
    y = popularity
  )
) +
  
  # Each point represents one track
  # Color and shape identify explicit status
  
  geom_point(
    aes(
      color = explicit_group,
      shape = explicit_group
    ),
    alpha = 0.5,
    size = 1.8
  ) +
  
  # Add an overall linear fitted line
  # This is descriptive, not a causal estimate
  
  geom_smooth(
    method = "lm",
    formula = y ~ x,
    se = FALSE,
    color = "#333333",
    linewidth = 0.9
  ) +
  
  # Apply our consistent explicit-status colors
  
  scale_color_manual(
    name = "Explicit status",
    values = explicit_colors
  ) +
  
  # Use different shapes to improve accessibility
  
  scale_shape_manual(
    name = "Explicit status",
    values = c(
      "Explicit" = 17,
      "Not explicit or unknown" = 16
    )
  ) +
  
  scale_x_continuous(
    breaks = seq(0, 1, 0.2)
  ) +
  
  scale_y_continuous(
    breaks = seq(0, 100, 20)
  ) +
  
  labs(
    title = "More acoustic tracks tended to be more popular",
    subtitle = paste(
      "Overall Pearson correlation:",
      round(acousticness_r, 3)
    ),
    x = "Acousticness (0-1 index)",
    y = "Spotify popularity score (0-100)",
    caption = figure_caption(nrow(hiphop_clean))
  ) +
  
  theme_project()

# Display the figure

print(figure_03)


# =====================================================
# SECTION 11: VERIFY THE NUMBERS BEHIND FIGURE 3
# =====================================================

# Calculate statistics for each explicit-status group

figure_03_summary <- do.call(
  rbind,
  lapply(
    split(
      hiphop_clean,
      hiphop_clean$explicit_group
    ),
    function(d) {
      
      data.frame(
        N = nrow(d),
        Mean_acousticness = mean(d$acousticness),
        Mean_popularity = mean(d$popularity),
        Pearson_correlation = cor(
          d$acousticness,
          d$popularity
        )
      )
    }
  )
)

# Add explicit-status category labels

figure_03_summary$Explicit_status <- rownames(
  figure_03_summary
)

# Display the group statistics and overall correlation

print(figure_03_summary)

print(acousticness_r)

# Save the summary table

write.csv(
  figure_03_summary,
  "output/tables/figure_q06_acousticness_summary.csv",
  row.names = FALSE
)


# =====================================================
# SECTION 12: SAVE FIGURE 3
# =====================================================

# Save the PNG version

ggsave(
  "output/figures/figure_q06_acousticness_popularity.png",
  plot = figure_03,
  width = 6.5,
  height = 4.5,
  dpi = 300
)

# Save the PDF version

ggsave(
  "output/figures/figure_q06_acousticness_popularity.pdf",
  plot = figure_03,
  width = 6.5,
  height = 4.5
)


# =====================================================
# SECTION 13: VERIFY SAVED FIGURES
# =====================================================

file.exists(
  "output/figures/figure_q06_acousticness_popularity.png"
)

file.exists(
  "output/figures/figure_q06_acousticness_popularity.pdf"
)
# =====================================================
# SECTION 14: CALCULATE DANCEABILITY GROUP STATISTICS
# =====================================================

# Calculate the relationship between danceability
# and popularity within each explicit-status group

figure_04_summary <- do.call(
  rbind,
  lapply(
    split(
      hiphop_clean,
      hiphop_clean$explicit_group
    ),
    function(d) {
      
      data.frame(
        N = nrow(d),
        Mean_danceability = mean(d$danceability),
        Mean_popularity = mean(d$popularity),
        Pearson_correlation = cor(
          d$danceability,
          d$popularity
        )
      )
    }
  )
)

# Add readable group labels

figure_04_summary$Explicit_status <- rownames(
  figure_04_summary
)

# Display the statistics behind our visualization

print(figure_04_summary)

# Save the summary table

write.csv(
  figure_04_summary,
  "output/tables/figure_q10_danceability_summary.csv",
  row.names = FALSE
)


# =====================================================
# SECTION 15: CREATE FACET LABELS
# =====================================================

# Include each group's sample size and correlation
# in its panel heading

facet_labels <- setNames(
  
  paste0(
    figure_04_summary$Explicit_status,
    "\nn = ",
    figure_04_summary$N,
    " | r = ",
    round(
      figure_04_summary$Pearson_correlation,
      3
    )
  ),
  
  figure_04_summary$Explicit_status
)


# =====================================================
# SECTION 16: FIGURE 4 - FACETED SCATTER PLOT
# =====================================================

# Create a scatter plot of danceability and popularity

figure_04 <- ggplot(
  hiphop_clean,
  aes(
    x = danceability,
    y = popularity
  )
) +
  
  # Color each track according to explicit status
  
  geom_point(
    aes(color = explicit_group),
    size = 1.7,
    alpha = 0.5
  ) +
  
  # Add a separate fitted line within each panel
  
  geom_smooth(
    method = "lm",
    formula = y ~ x,
    se = FALSE,
    color = "#333333",
    linewidth = 0.9
  ) +
  
  # Separate the groups into two panels
  # Fixed scales allow direct comparisons
  
  facet_wrap(
    ~ explicit_group,
    nrow = 1,
    scales = "fixed",
    labeller = as_labeller(facet_labels)
  ) +
  
  # Apply our existing explicit-status colors
  
  scale_color_manual(
    values = explicit_colors
  ) +
  
  scale_x_continuous(
    breaks = seq(0.4, 1, 0.2)
  ) +
  
  scale_y_continuous(
    breaks = seq(0, 100, 20)
  ) +
  
  # Maintain the same visible range in both panels
  
  coord_cartesian(
    xlim = c(0.3, 1),
    ylim = c(0, 100)
  ) +
  
  labs(
    title = "Danceability was negatively related to popularity",
    subtitle = "The negative correlation was stronger in the other group.",
    x = "Danceability (0-1 index)",
    y = "Spotify popularity score (0-100)",
    caption = figure_caption(nrow(hiphop_clean))
  ) +
  
  theme_project() +
  
  theme(
    legend.position = "none",
    strip.text = element_text(
      face = "bold",
      size = 10
    )
  )

# Display the figure

print(figure_04)


# =====================================================
# SECTION 17: SAVE FIGURE 4
# =====================================================

# Save the PNG version

ggsave(
  "output/figures/figure_q10_danceability_by_explicit.png",
  plot = figure_04,
  width = 6.5,
  height = 4.5,
  dpi = 300
)

# Save the PDF version

ggsave(
  "output/figures/figure_q10_danceability_by_explicit.pdf",
  plot = figure_04,
  width = 6.5,
  height = 4.5
)


# =====================================================
# SECTION 18: VERIFY SAVED FIGURES
# =====================================================

file.exists(
  "output/figures/figure_q10_danceability_by_explicit.png"
)

file.exists(
  "output/figures/figure_q10_danceability_by_explicit.pdf"
)
# =====================================================
# SECTION 19: PREPARE SENSITIVITY ANALYSIS DATA
# =====================================================

# Create a reusable function that summarizes popularity
# by explicit status for a given sample

summarize_popularity <- function(data, sample_name) {
  
  do.call(
    rbind,
    lapply(
      split(data, data$explicit_group),
      function(d) {
        
        data.frame(
          Sample = sample_name,
          Explicit_status = as.character(
            d$explicit_group[1]
          ),
          N = nrow(d),
          Mean_popularity = mean(d$popularity)
        )
      }
    )
  )
}

# Calculate average popularity using all observations

all_tracks_summary <- summarize_popularity(
  hiphop_clean,
  "All tracks"
)

# Create a temporary subset with positive popularity
# This does not modify our original dataset

positive_tracks <- subset(
  hiphop_clean,
  popularity > 0
)

# Calculate average popularity for this temporary subset

positive_tracks_summary <- summarize_popularity(
  positive_tracks,
  "Positive scores only"
)

# Combine the two sets of results

figure_05_summary <- rbind(
  all_tracks_summary,
  positive_tracks_summary
)

# Set the order of sample categories

figure_05_summary$Sample <- factor(
  figure_05_summary$Sample,
  levels = c(
    "All tracks",
    "Positive scores only"
  )
)

# Set the order of explicit-status categories

figure_05_summary$Explicit_status <- factor(
  figure_05_summary$Explicit_status,
  levels = c(
    "Explicit",
    "Not explicit or unknown"
  )
)

# Display the numbers behind the chart

print(figure_05_summary)

# Save the summary table

write.csv(
  figure_05_summary,
  "output/tables/figure_q11_sensitivity_summary.csv",
  row.names = FALSE
)


# =====================================================
# SECTION 20: FIGURE 5 - SENSITIVITY BAR CHART
# =====================================================

# Create a grouped bar chart comparing average
# popularity across both samples

figure_05 <- ggplot(
  figure_05_summary,
  aes(
    x = Sample,
    y = Mean_popularity,
    fill = Explicit_status
  )
) +
  
  # Display bars side by side rather than stacked
  
  geom_col(
    position = position_dodge(width = 0.8),
    width = 0.7
  ) +
  
  # Display each group's mean and sample size
  
  geom_text(
    aes(
      label = paste0(
        sprintf("%.2f", Mean_popularity),
        "\n(n = ",
        N,
        ")"
      )
    ),
    position = position_dodge(width = 0.8),
    vjust = -0.2,
    size = 3
  ) +
  
  # Apply our consistent category palette
  
  scale_fill_manual(
    name = "Explicit status",
    values = explicit_colors
  ) +
  
  # Maintain the full popularity scale
  # Bar charts should have a zero baseline
  
  scale_y_continuous(
    limits = c(0, 100),
    breaks = seq(0, 100, 20),
    expand = expansion(mult = c(0, 0.02))
  ) +
  
  labs(
    title = "Excluding zero scores narrows the popularity gap",
    subtitle = "The difference falls from 21.16 to 4.87 points.",
    x = "Sample included in analysis",
    y = "Average Spotify popularity score (0-100)",
    caption = paste(
      "Source: Spotify Tracks Dataset, Hugging Face.",
      "\nFull sample: 991 tracks; positive-only subset: 708 tracks."
    )
  ) +
  
  theme_project()

# Display the figure

print(figure_05)


# =====================================================
# SECTION 21: SAVE FIGURE 5
# =====================================================

# Save the PNG version

ggsave(
  "output/figures/figure_q11_sensitivity.png",
  plot = figure_05,
  width = 6.5,
  height = 4.5,
  dpi = 300
)

# Save the PDF version

ggsave(
  "output/figures/figure_q11_sensitivity.pdf",
  plot = figure_05,
  width = 6.5,
  height = 4.5
)


# =====================================================
# SECTION 22: VERIFY FIGURE AND DATA
# =====================================================

# Confirm that the original dataset remains unchanged
# in its number of observations

stopifnot(nrow(hiphop_clean) == 991)

# Verify that both figures were saved

file.exists("output/figures/figure_q11_sensitivity.png")

file.exists("output/figures/figure_q11_sensitivity.pdf")
# =====================================================
# SECTION 23: PREPARE THE CORRELATION MATRIX
# =====================================================

# Select popularity and the musical characteristics

heatmap_data <- hiphop_clean[, c(
  "popularity",
  "duration_minutes",
  "danceability",
  "energy",
  "loudness",
  "mode",
  "speechiness",
  "acousticness",
  "instrumentalness",
  "liveness",
  "valence",
  "tempo"
)]

# Convert explicit status into a numeric indicator

heatmap_data$explicit <- as.integer(
  hiphop_clean$explicit == "True"
)

# Use readable variable names for the figure

names(heatmap_data) <- c(
  "Popularity",
  "Duration",
  "Danceability",
  "Energy",
  "Loudness",
  "Mode",
  "Speechiness",
  "Acousticness",
  "Instrumentalness",
  "Liveness",
  "Valence",
  "Tempo",
  "Explicit"
)

# Calculate Pearson correlations

heatmap_matrix <- cor(heatmap_data)

print(round(heatmap_matrix, 2))

# Save the underlying correlation matrix

write.csv(
  heatmap_matrix,
  "output/tables/figure_q12_correlation_matrix.csv"
)

# Convert the matrix into a format suitable for ggplot

heatmap_long <- as.data.frame(
  as.table(heatmap_matrix)
)

names(heatmap_long) <- c(
  "Variable_1",
  "Variable_2",
  "Correlation"
)

# Reverse the vertical ordering so that the diagonal
# runs from the upper left to the lower right

heatmap_long$Variable_2 <- factor(
  heatmap_long$Variable_2,
  levels = rev(colnames(heatmap_matrix))
)


# =====================================================
# SECTION 24: FIGURE 6 - CORRELATION HEAT MAP
# =====================================================

figure_06 <- ggplot(
  heatmap_long,
  aes(
    x = Variable_1,
    y = Variable_2,
    fill = Correlation
  )
) +
  
  # Each square represents one pair of variables
  
  geom_tile(color = "white") +
  
  # Display the correlation inside each square
  
  geom_text(
    aes(
      label = sprintf("%.2f", Correlation),
      color = abs(Correlation) >= 0.65
    ),
    size = 2.3
  ) +
  
  scale_color_manual(
    values = c("FALSE" = "black", "TRUE" = "white"),
    guide = "none"
  ) +
  
  # Use a diverging palette centered at zero
  
  scale_fill_gradient2(
    low = "#B35806",
    mid = "#F7F7F7",
    high = "#2166AC",
    midpoint = 0,
    limits = c(-1, 1),
    name = "Pearson r"
  ) +
  
  coord_fixed() +
  
  labs(
    title = paste(
      "Explicit status, acousticness and danceability",
      "\nlead popularity correlations"
    ),
    subtitle = "Pairwise Pearson correlations",
    x = "Track characteristic",
    y = "Track characteristic",
    caption = figure_caption(nrow(hiphop_clean))
  ) +
  
  theme_project() +
  
  theme(
    axis.text.x = element_text(
      angle = 45,
      hjust = 1,
      size = 8
    ),
    axis.text.y = element_text(size = 8),
    panel.grid = element_blank(),
    legend.position = "bottom"
  )

print(figure_06)


# =====================================================
# SECTION 25: SAVE FIGURE 6
# =====================================================

ggsave(
  "output/figures/figure_q12_correlation.png",
  plot = figure_06,
  width = 6.5,
  height = 7,
  dpi = 300
)

ggsave(
  "output/figures/figure_q12_correlation.pdf",
  plot = figure_06,
  width = 6.5,
  height = 7
)


# =====================================================
# SECTION 26: EXPERIMENT WITH HISTOGRAM BIN WIDTHS
# =====================================================

# The scratch folder is not tracked by Git, so create it in a fresh copy

dir.create("scratch", showWarnings = FALSE)

# Compare three histogram designs to determine
# which best communicates the popularity distribution

for (width in c(1, 5, 10)) {
  
  alternative <- ggplot(
    hiphop_clean,
    aes(x = popularity)
  ) +
    geom_histogram(
      binwidth = width,
      boundary = -0.5,
      fill = distribution_color,
      color = "white"
    ) +
    labs(
      title = paste("Popularity distribution: bin width", width),
      x = "Spotify popularity score",
      y = "Number of tracks"
    ) +
    theme_project()
  
  ggsave(
    paste0("scratch/histogram_width_", width, ".png"),
    plot = alternative,
    width = 6.5,
    height = 4.5,
    dpi = 150
  )
}

# Retain our original one-point histogram as the
# report version because it reveals exact score frequencies


# =====================================================
# SECTION 27: INTERACTIVE VISUALIZATION TRIAL
# =====================================================

# Load the interactive plotting library

library(plotly)

# Create track information that appears when hovering

hiphop_clean$hover_text <- paste0(
  "Track: ", hiphop_clean$track_name,
  "<br>Artist: ", hiphop_clean$artists,
  "<br>Popularity: ", hiphop_clean$popularity,
  "<br>Acousticness: ", hiphop_clean$acousticness,
  "<br>Status: ", hiphop_clean$explicit_group
)

# Create an interactive scatter plot

interactive_trial <- plot_ly(
  data = hiphop_clean,
  x = ~acousticness,
  y = ~popularity,
  color = ~explicit_group,
  colors = explicit_colors,
  text = ~hover_text,
  hoverinfo = "text",
  type = "scatter",
  mode = "markers",
  marker = list(opacity = 0.6, size = 6)
) |>
  layout(
    title = "Acousticness and popularity",
    xaxis = list(title = "Acousticness (0-1)"),
    yaxis = list(title = "Spotify popularity (0-100)")
  )

# Save the temporary trial outside the deliverables

htmlwidgets::saveWidget(
  interactive_trial,
  "scratch/interactive_trial.html",
  selfcontained = FALSE
)

# Display the interactive graph in RStudio

if (interactive()) print(interactive_trial)


# =====================================================
# SECTION 28: VERIFY ALL SIX EDA FIGURES
# =====================================================

expected_figures <- c(
  "figure_q01_popularity",
  "figure_q04_explicit_popularity",
  "figure_q06_acousticness_popularity",
  "figure_q10_danceability_by_explicit",
  "figure_q11_sensitivity",
  "figure_q12_correlation"
)

# Check that every figure has both file formats

figure_verification <- data.frame(
  Figure = expected_figures,
  
  PNG = file.exists(
    paste0("output/figures/", expected_figures, ".png")
  ),
  
  PDF = file.exists(
    paste0("output/figures/", expected_figures, ".pdf")
  )
)

print(figure_verification)

stopifnot(
  all(figure_verification$PNG),
  all(figure_verification$PDF)
)

print("All six EDA figures saved successfully.")
# =====================================================
# SECTION 29: DOCUMENT INTERACTIVE REPORT PLAN
# =====================================================

# Plan how each static figure will be recreated
# using CSS and JavaScript in the final HTML report

interactive_plan <- c(
  "# Interactive Report Plan",
  "",
  "Decision-makers: Recording artists and A&Rs.",
  "",
  "| Figure | EDA question | Format | Interaction and purpose | Data required |",
  "|---|---|---|---|---|",
  "| Popularity histogram | Q1 | Interactive | Hover to see exact popularity frequencies | Popularity frequency table |",
  "| Explicit status box plot | Q4 | Static | Compare distributions and group means | Explicit status and popularity |",
  "| Acousticness scatter plot | Q6 | Interactive | Hover to identify tracks and toggle explicit-status groups | Track name, artist, acousticness, popularity, explicit status |",
  "| Faceted danceability scatter plot | Q10 | Static | Compare relationships using identical axes | Danceability, popularity, explicit status |",
  "| Sensitivity bar chart | Q11 | Static | Compare means with and without zero scores | Sensitivity summary table |",
  "| Correlation heat map | Q12 | Interactive | Hover to inspect exact pairwise correlations | Correlation matrix |",
  "| Model 1 predicted vs actual | Models | Interactive | Hover to see each track's actual score, prediction and error; toggle explicit-status groups to see that explicit tracks are predicted low | Fitted values, track name, artist |",
  "| Model 1 prediction errors | Models | Static | Show the two bands of errors; no interaction needed | Fitted values |",
  "| Model 2 predicted probability by actual class | Models | Static | Compare the two histograms against the 0.5 cutoff | Predicted probabilities, actual class |",
  "| Musical characteristics explorer | Q5-Q12 | Interactive | Select a musical characteristic and explicit-status group; update scatter plot, correlation, average popularity and track count | Cleaned hip-hop dataset |",
  "",
  "## Explorer controls",
  "",
  "- Control 1: Musical characteristic. Default: acousticness.",
  "- Control 2: Explicit-status group. Default: all tracks.",
  "- Optional third control: minimum popularity slider. Default: 0 (setting it to 1 repeats the zero-score sensitivity check of Q11).",
  "- Updated information: Scatter plot, Pearson correlation, mean popularity, mean of the characteristic and sample size.",
  "- If a selection leaves fewer than 3 tracks, a message replaces the chart.",
  "",
  "## Reason for each interaction",
  "",
  "- Histogram: exact counts at single scores (for example the 283 zeros) are hard to read off bar heights.",
  "- Acousticness scatter: 991 overlapping points; hover names the track and toggling shows each group's pattern (Q6).",
  "- Heat map: 169 small cells; hover gives the exact pair and value without squinting at labels.",
  "- Model 1 predicted vs actual: hover shows which tracks the model misses most; toggling isolates explicit tracks.",
  "- The box plot, faceted scatter, sensitivity bars, error plot and probability histograms are static because their comparison is already direct on screen.",
  "",
  "## Data limits",
  "",
  "Track-level views contain no more than 991 observations.",
  "The correlation matrix contains 169 cells.",
  "All six EDA figures and the three model figures are included (nine figures).",
  "No sampling is necessary.",
  "",

  "The final HTML report will recreate the visualizations",
  "using CSS and JavaScript rather than embedding static PNG files."
)

# Save the interactive report plan

writeLines(
  interactive_plan,
  "documentation/interactive_plan.md"
)

# Verify that the plan was saved

file.exists("documentation/interactive_plan.md")