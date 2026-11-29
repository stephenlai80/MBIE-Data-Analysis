# Shared ggplot2 theme, palette and helpers for the story.
suppressMessages({
  library(ggplot2); library(ggiraph); library(dplyr); library(tidyr)
  library(readr); library(scales); library(forcats); library(stringr)
})

# Palette (validated with the dataviz palette checker, light surface) ----------
ink       <- "#191919"
ink_2     <- "#666666"
grid_col  <- "#e8e8e8"
surface   <- "#ffffff"
muted     <- "#c9c9c9"

cat_cols  <- c("#257de0", "#f47230", "#00b894", "#f2a600", "#ee7fac")
# Fixed year encoding used everywhere a chart compares three years
year_cols <- c("2019" = "#257de0", "2023" = "#f47230", "2025" = "#00b894")
# Ordinal ramp for ANZSCO skill levels (1 = highest skill)
skill_cols <- c("Skill level 1" = "#0e3d7e", "Skill level 2" = "#1b64be",
                "Skill level 3" = "#257de0", "Skill level 4" = "#519ced",
                "Skill level 5" = "#84b9f3")
partial_col <- "#9dc8f7"   # lighter step of the same blue for part-years

font_family <- "Arial"

theme_story <- function(base_size = 13) {
  theme_minimal(base_size = base_size, base_family = font_family) +
    theme(
      plot.background   = element_rect(fill = surface, colour = NA),
      panel.background  = element_rect(fill = surface, colour = NA),
      panel.grid.major.x = element_blank(),
      panel.grid.minor  = element_blank(),
      panel.grid.major.y = element_line(colour = grid_col, linewidth = 0.4),
      axis.text         = element_text(colour = ink_2, size = rel(0.85)),
      axis.title        = element_text(colour = ink_2, size = rel(0.85)),
      axis.ticks        = element_blank(),
      plot.title        = element_text(colour = ink, face = "bold", size = rel(1.15),
                                       margin = margin(b = 4)),
      plot.subtitle     = element_text(colour = ink_2, size = rel(0.9),
                                       margin = margin(b = 12), lineheight = 1.15),
      plot.caption      = element_text(colour = ink_2, size = rel(0.72), hjust = 0,
                                       margin = margin(t = 10)),
      plot.title.position   = "plot",
      plot.caption.position = "plot",
      legend.position   = "top",
      legend.justification = "left",
      legend.title      = element_blank(),
      legend.text       = element_text(colour = ink, size = rel(0.85)),
      strip.text        = element_text(colour = ink, face = "bold", hjust = 0),
      plot.margin       = margin(8, 12, 8, 8)
    )
}
theme_set(theme_story())

src_caption <- "Source: MBIE / Immigration New Zealand, work visa decisions by occupation (W3). Counts randomly rounded to base 3."

# Interactive wrapper: hover tooltips on every mark
girafe_story <- function(p, height = 4.8, width = 8) {
  girafe(
    ggobj = p, width_svg = width, height_svg = height,
    fonts = list(sans = font_family),
    options = list(
      opts_tooltip(css = paste0(
        "background:#ffffff;color:#191919;border:1px solid #d0d0d0;",
        "border-radius:6px;padding:6px 9px;font-family:Arial,sans-serif;",
        "font-size:13px;box-shadow:0 2px 8px rgba(0,0,0,.12);"),
        use_fill = FALSE, opacity = 1),
      opts_hover(css = "opacity:1;"),
      opts_hover_inv(css = "opacity:0.35;"),
      opts_toolbar(saveaspng = TRUE, hidden = c("lasso_select", "lasso_deselect", "zoom_onoff", "zoom_rect", "zoom_reset", "selection")),
      opts_sizing(rescale = TRUE)
    )
  )
}

# Formatting helpers for inline numbers
n0  <- function(x) format(round(x), big.mark = ",", trim = TRUE)
p1  <- function(x) paste0(format(round(100 * x, 1), nsmall = 1, trim = TRUE), "%")
p0  <- function(x) paste0(round(100 * x), "%")

d <- function(name) read_csv(file.path("data", "derived", paste0(name, ".csv")),
                             show_col_types = FALSE)
