# Rates and gaps are already per 100 or in percentile points.
size_in <- c(12.2, 3.5)

gap_panel <- function(d, title, ylab, limits, step, formatter) {
  dodge <- position_dodge(width = .35)
  ggplot(d, aes(age_bin, gap, group = type, colour = type)) +
    geom_hline(yintercept = 0, linewidth = .6) +
    geom_errorbar(aes(ymin = conf_low, ymax = conf_high),
                  width = .15, linewidth = .5, position = dodge) +
    geom_point(size = 2.1, position = dodge) +
    scale_colour_manual(values = c(Adjusted = "#1B6B6B", Observed = "#6FB7B7")) +
    scale_y_continuous(limits = limits, breaks = seq(limits[1], limits[2], step), labels = formatter) +
    labs(title = title, x = "Career age (binned)", y = ylab) + classic(13,"top")
}

make_figure <- function(d) {
  d$a$gender <- factor(d$a$gender, c("Women","Men"))
  a <- ggplot(d$a, aes(age_bin, rate_per_100, group = gender, colour = gender)) +
    geom_errorbar(aes(ymin = conf_low, ymax = conf_high), width = .15, linewidth = .5) +
    geom_point(size = 2.1) + geom_line(linewidth = .8) +
    scale_y_continuous(limits = c(0,1.25), breaks = seq(0,1.25,.25), labels = label_number(.01)) +
    scale_colour_manual(values = gender_cols) +
    labs(title = "a", x = "Career age (binned)",
         y = "First PI-award rate\n(awards per 100 eligible astronomer-years)") +
    classic(13, "top")
  b <- gap_panel(transform(d$b, gap = gap_per_100), "b",
                 "Women–men difference in first PI-award rate\n(awards per 100 eligible astronomer-years)",
                 c(-1,1), .5, label_number(.1))
  c <- gap_panel(transform(d$c, gap = gap_pp), "c",
                 "Women–men difference in first-programme size\n(percentile points)",
                 c(-20,20), 10, label_number(1, suffix = " pp"))
  panel_row(a, b, c)
}
