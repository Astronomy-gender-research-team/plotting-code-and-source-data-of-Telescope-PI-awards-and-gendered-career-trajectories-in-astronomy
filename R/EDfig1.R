# Cohort shares are percentages. Odds ratios are unscaled.
size_in <- c(12, 6.5)

odds_panel <- function(d, cohort, title) {
  d$cohort <- factor(d[[cohort]], levels = sort(unique(d[[cohort]])))
  ggplot(d, aes(cohort, OR)) +
    geom_hline(yintercept = 1, colour = "grey40", linewidth = .6) +
    geom_point(colour = teal, size = 2.4) +
    geom_errorbar(aes(ymin = conf_low, ymax = conf_high), colour = teal, width = .18, linewidth = .7) +
    scale_y_log10() + coord_cartesian(ylim = c(.7,1.5)) +
    labs(title = title, x = "Entry cohort", y = "Odds ratio of exit (Female vs Male)") +
    cohort_theme() + theme(axis.text.x = element_text(angle = 30, hjust = 1, vjust = 1),
                           axis.line = element_line(linewidth = .6))
}

make_figure <- function(d) {
  a <- ggplot(d$a, aes(year, women_pct)) +
    geom_vline(xintercept = 2010, linetype = "dashed", linewidth = .5) +
    annotate("text", x = 2010, y = 20, label = "Cohort entry closes in 2010",
             vjust = 3, hjust = 1.2, size = 3) +
    geom_line(colour = teal, linetype = "dashed", linewidth = .8) +
    scale_y_continuous(breaks = seq(5,20,3), labels = pct()) + coord_cartesian(ylim = c(5,20)) +
    labs(title = "a", x = "Calendar year", y = "Women’s share") + cohort_theme()

  b <- ggplot(d$b, aes(entry_cohort_decade, women_pct)) +
    geom_errorbar(aes(ymin = conf_low_pct, ymax = conf_high_pct), width = .12, linewidth = .5, colour = teal) +
    geom_point(size = 2.2, colour = teal) +
    geom_text(aes(label = paste0("Authors, n=", format(n, big.mark = ",", trim = TRUE))),
              vjust = -4, size = 3) +
    scale_y_continuous(limits = c(8,25), breaks = seq(8,25,3), labels = pct()) +
    labs(title = "b", x = "Calendar period", y = "Women’s share") + cohort_theme() +
    theme(axis.text.x = element_text(angle = 10, hjust = 1, vjust = 1))

  exits <- c("Retired or no longer observed", "Moved to another research field", "Moved outside academia")
  c <- ggplot(d$c, aes(exit_type, career_stage)) +
    geom_point(aes(size = N, colour = women_pct), alpha = .85) +
    geom_text(aes(label = paste0("N=", N, "\n", pct(.01)(women_pct))), size = 2.7, lineheight = .95) +
    scale_colour_gradient(low = "#FEE08B", high = "#D73027", limits = c(10,30),
                          oob = squish, labels = pct(), name = "% Women") +
    scale_size_continuous(range = c(5,20), guide = "none") +
    scale_x_discrete(limits = exits) + labs(title = "c", x = NULL, y = NULL) +
    cohort_theme("right") + theme(axis.text.x = element_text(angle = 12, hjust = .5, vjust = .5))

  two_rows(panel_row(a, b, c),
           panel_row(odds_panel(d$d, "entry_cohort_5yr", "d"),
                     odds_panel(d$e, "entry_cohort_10yr", "e")))
}
