# =====================================================
# 07_figure_style.R
# PURPOSE: Establish consistent visualization standards
# =====================================================


# =====================================================
# SECTION 1: LOAD VISUALIZATION PACKAGE
# =====================================================

library(ggplot2)


# =====================================================
# SECTION 2: DEFINE CATEGORY COLORS
# =====================================================

# Assign a permanent color to each explicit category

explicit_colors <- c(
  "Explicit" = "#D55E00",
  "Not explicit or unknown" = "#0072B2"
)

# Assign colors to musical modes

mode_colors <- c(
  "Minor" = "#009E73",
  "Major" = "#CC79A7"
)

# Assign colors to popularity categories

popularity_colors <- c(
  "High popularity" = "#56B4E9",
  "Below median" = "#999999"
)

# Define colors for numeric distributions

distribution_color <- "#0072B2"

# Define the correlation heat map palette

negative_color <- "#2166AC"
neutral_color <- "#FFFFFF"
positive_color <- "#B2182B"


# =====================================================
# SECTION 3: DEFINE THE PROJECT THEME
# =====================================================

# Create a reusable theme for all project figures

theme_project <- function() {
  
  theme_minimal(base_size = 11) +
    
    theme(
      
      plot.background = element_rect(
        fill = "white",
        color = NA
      ),
      
      panel.background = element_rect(
        fill = "white",
        color = NA
      ),
      
      panel.grid.major = element_line(
        color = "#E5E7EB"
      ),
      
      panel.grid.minor = element_blank(),
      
      plot.title = element_text(
        face = "bold",
        size = 13
      ),
      
      plot.subtitle = element_text(
        size = 11,
        color = "#555555"
      ),
      
      plot.caption = element_text(
        size = 8,
        color = "#555555"
      ),
      
      axis.title = element_text(
        face = "bold"
      ),
      
      legend.position = "bottom"
    )
}


# =====================================================
# SECTION 4: DEFINE STANDARD FIGURE CAPTIONS
# =====================================================

# Create consistent source captions for our figures

figure_caption <- function(n) {
  
  paste(
    "Source: Spotify Tracks Dataset, Hugging Face.",
    paste0("n = ", n, " tracks.")
  )
}


# =====================================================
# SECTION 5: SAVE THE PROJECT PALETTE
# =====================================================

# Create a table of fixed category colors

palette_table <- data.frame(
  
  Variable = rep(
    c(
      "Explicit status",
      "Musical mode",
      "Popularity classification"
    ),
    each = 2
  ),
  
  Category = c(
    names(explicit_colors),
    names(mode_colors),
    names(popularity_colors)
  ),
  
  Color = c(
    unname(explicit_colors),
    unname(mode_colors),
    unname(popularity_colors)
  )
)

# Save the palette for use in the HTML report

write.csv(
  palette_table,
  "docs/figure_palette.csv",
  row.names = FALSE
)

print(palette_table)


# =====================================================
# SECTION 6: PREVIEW COLOR ACCESSIBILITY
# =====================================================

# Create a sample showing our original colors

palette_preview <- palette_table

palette_preview$Vision <- "Original"

# If colorspace is available, simulate three common
# types of color-vision deficiency

if (requireNamespace("colorspace", quietly = TRUE)) {
  
  deutan_preview <- palette_table
  deutan_preview$Color <- colorspace::deutan(
    palette_table$Color
  )
  deutan_preview$Vision <- "Deutan"
  
  protan_preview <- palette_table
  protan_preview$Color <- colorspace::protan(
    palette_table$Color
  )
  protan_preview$Vision <- "Protan"
  
  tritan_preview <- palette_table
  tritan_preview$Color <- colorspace::tritan(
    palette_table$Color
  )
  tritan_preview$Vision <- "Tritan"
  
  palette_preview <- rbind(
    palette_preview,
    deutan_preview,
    protan_preview,
    tritan_preview
  )
  
  print("Color-vision simulations generated.")
  
} else {
  
  print("Colorspace unavailable; simulation pending.")
  
}


# =====================================================
# SECTION 7: GENERATE PALETTE PREVIEW
# =====================================================

# Create a visual sample of all category colors

palette_plot <- ggplot(
  palette_preview,
  aes(
    x = Vision,
    y = Category,
    fill = Color
  )
) +
  
  geom_tile(
    color = "white",
    linewidth = 1
  ) +
  
  scale_fill_identity() +
  
  labs(
    title = "Project Visualization Palette",
    x = NULL,
    y = NULL
  ) +
  
  theme_project() +
  
  theme(
    panel.grid = element_blank()
  )

# Display the sample

print(palette_plot)

# Save the sample figure

ggsave(
  "output/figures/palette_preview.png",
  plot = palette_plot,
  width = 7,
  height = 4,
  dpi = 300
)


# =====================================================
# SECTION 8: VERIFY OUTPUT FILES
# =====================================================

file.exists("docs/figure_palette.csv")

file.exists("output/figures/palette_preview.png")