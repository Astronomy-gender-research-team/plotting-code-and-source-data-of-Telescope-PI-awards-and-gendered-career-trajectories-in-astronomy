# Career stages, transitions and annual exit probabilities.
size_in <- c(8, 6.5)

make_figure <- function(d) {
  a <- ggplot(d$a, aes(year, n_author, colour = gender)) +
    geom_vline(xintercept = 2010, linetype = "dashed", linewidth = .5) +
    annotate("text", x = 2010, y = Inf, label = "Cohort entry closes in 2010",
             vjust = 1, hjust = 1.1, size = 3) +
    geom_point(shape = 18, size = 1.8, alpha = .8) +
    scale_colour_manual(values = gender_cols) +
    labs(title = "a", x = "Calendar year", y = "Number of active astronomers", colour = NULL) +
    cohort_theme("top")
  b <- stage_map(d$b, "b")
  # Original Origin export. Only the panel letter and placement are set here.
  art <- png::readPNG(file.path(root, "Origin", "fig1c.png"), native = TRUE)
  c <- grobTree(rasterGrob(art, x = .5, y = .435, width = 1, height = .87,
                           interpolate = TRUE),
                textGrob("c", x = .02, y = .96, just = "left",
                         gp = gpar(fontsize = 12, fontface = "bold")))
  two_rows(panel_row(a,b), panel_row(c, exit_curve(d$d, "d")))
}


