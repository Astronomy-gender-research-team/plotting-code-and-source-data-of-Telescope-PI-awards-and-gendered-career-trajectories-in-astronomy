# Both violin plots use all 2,091 observations.
size_in <- c(12, 6.5)

age_panel <- function(d, title, ylab, colours, title_size) {
  dodge <- position_dodge(width = .25)
  ggplot(d, aes(age_bin, estimate, group = gender, colour = gender)) +
    geom_errorbar(aes(ymin = low, ymax = high), width = .15, linewidth = .5, position = dodge) +
    geom_point(size = 2.1, position = dodge) + geom_line(linewidth = .8, position = dodge) +
    scale_colour_manual(values = colours) +
    labs(title = title, x = "Career age (binned)", y = ylab) + classic(title_size, "top")
}

programme_distribution <- function(d, title, by_age = FALSE) {
  d$gender <- factor(d$gender, levels = c("Women","Men"))
  p <- ggplot(d, aes(gender, programme_size_percentile, fill = gender)) +
    geom_violin(trim = TRUE, alpha = .35, colour = NA) +
    geom_boxplot(width = .18, outlier.shape = NA, linewidth = .6, colour = "black") +
    scale_fill_manual(values = gender_cols) +
    labs(title = title, x = NULL, y = "First-programme size\n(within-facility percentile)") +
    classic(if (by_age) 13 else 12)
  if (!by_age) return(p + scale_y_continuous(limits = c(0,100), breaks = seq(0,100,10)))
  p + facet_wrap(~age_bin, ncol = 5, strip.position = "bottom") +
    theme(strip.placement = "outside", strip.background = element_blank(),
          axis.text.x = element_text(size = 6.2),
          strip.text = element_text(size = 8))
}

repeat_award <- function(d, title, years) {
  ggplot(d, aes(gender, pred_pct, colour = gender)) +
    geom_errorbar(aes(ymin = conf_low_pct, ymax = conf_high_pct), width = .15, linewidth = .5) +
    geom_point(size = 2.2) + scale_y_continuous(limits = c(0,100), labels = pct()) +
    scale_colour_manual(values = gender_cols) +
    labs(title = title, x = NULL, y = sprintf("Adjusted probability of another PI award within %d years", years)) +
    classic(12) + theme(axis.title.y = element_text(size = 8))
}

make_figure <- function(d) {
  first <- transform(d$a, estimate = pred_pct, low = conf_low_pct, high = conf_high_pct)
  size <- transform(d$d, estimate = adjusted_programme_size_percentile,
                    low = conf_low, high = conf_high, gender = factor(gender, c("Women","Men")))
  a <- age_panel(first, "a", "Adjusted probability of first PI award", ribbon_cols, 12) +
    scale_y_continuous(limits = c(0,1.5), breaks = seq(0,1.5,.5), labels = pct(.1))
  b <- programme_distribution(d$b, "b")
  c <- programme_distribution(d$c, "c", by_age = TRUE)
  adjusted <- age_panel(size, "d", "Adjusted first-programme size\n(within-facility percentile)", gender_cols, 13)
  two_rows(panel_row(a, b, c),
           panel_row(adjusted, repeat_award(d$e, "e", 5), repeat_award(d$f, "f", 3)))
}
