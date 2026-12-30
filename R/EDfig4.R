# Programme size and balancing specifications by post-award window.
size_in <- c(8.2, 7)
adjustments <- c("Original Fig.3", "Observed PI time", "Programme context balanced",
                 "Programme time balanced")
adjustment_labels <- c("Main Fig.3 sample", "Programme-time observed", "Context balanced",
                       "Context and time balanced")
adjustment_cols <- setNames(c("#1f77b4", teal, "#59A14F", "#E15759"), adjustments)

gain_panel <- function(d, title, ylab, by_size) {
  if (by_size) {
    d$group <- factor(d$programme_group, c("Large","Small"))
    d$series <- factor(d$gender, c("Female","Male"))
    position <- position_dodge(width = .35)
    colours <- scale_colour_manual(values = c(Female = "#d62728", Male = "#1f77b4"),
                                   labels = c("Women","Men"))
    labels <- c("Above-median\nprogramme", "Below-median\nprogramme")
    limits <- c(-.1,.6)
  } else {
    d$group <- d$series <- factor(d$adjustment, adjustments)
    position <- position_identity()
    colours <- scale_colour_manual(values = adjustment_cols, labels = adjustment_labels,
                                   guide = guide_legend(nrow = 2, byrow = TRUE))
    labels <- adjustment_labels
    limits <- c(-.2,.4)
  }
  stopifnot(!anyNA(d$group), !anyNA(d$series))
  ggplot(d, aes(group, est, colour = series)) +
    geom_hline(yintercept = 0, linewidth = .6) +
    geom_errorbar(aes(ymin = lo, ymax = hi), width = .18, linewidth = .6, position = position) +
    geom_point(size = 2.6, shape = 16, position = position) +
    outcome_axis(limits, .2) + facet_wrap(~window) + colours +
    scale_x_discrete(labels = labels) +
    labs(title = title, x = if (by_size) "Programme size" else NULL, y = ylab) +
    classic(9,"bottom") +
    theme(axis.text.x = if (by_size) element_text(size = 6.8, lineheight = .95)
                        else element_text(angle = 20, hjust = .8, vjust = .8),
          legend.text = element_text(size = if (by_size) 7.2 else 8))
}

make_figure <- function(d) {
  y1 <- "Estimated difference in\nlog field-normalized citations"
  y2 <- "Estimated difference in\nlog article count"
  top <- panel_row(gain_panel(d$a, "a  Citation-rate change by first-programme size", y1, TRUE),
                   gain_panel(d$b, "b  Publication-output change by first-programme size", y2, TRUE))
  bottom <- panel_row(gain_panel(d$c, "c  Women–men difference in citation-rate change", y1, FALSE),
                      gain_panel(d$d, "d  Women–men difference in publication-output change", y2, FALSE))
  two_rows(top, bottom, heights = c(8, 9.6))
}
