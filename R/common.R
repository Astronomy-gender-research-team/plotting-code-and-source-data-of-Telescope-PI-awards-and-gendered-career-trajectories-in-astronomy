# Source Data are already in plotting units. Never multiply percentages by 100.
gender_cols <- c(Men = "#1f77b4", Women = "#d62728")
ribbon_cols <- c(Men = "steelblue", Women = "#d62728")
teal <- "#4C9A9A"
domains <- c("Extragalactic", "Galactic", "Solar", "Mixed")
stages <- c("Doctoral", "Postdoctoral", "Junior", "Senior")
windows <- c("[+1,+5]", "[+6,+10]")
ages <- c("[0,3]", "(3,6]", "(6,9]", "(9,12]", "(12,15]", "(15,18]",
          "(18,21]", "(21,24]", "(24,27]", "(27,30]", "(30+)")
pi_ages <- c("[3,6]", ages[3:6])
pct <- function(accuracy = 1) label_number(accuracy = accuracy, suffix = "%")

read_panel <- function(path, n) {
  file <- basename(path)
  if (!file.exists(path)) stop("Missing Source Data workbook: ", file)
  x <- as.data.frame(read_excel(path, sheet = 1))
  if (nrow(x) != n || anyNA(x)) stop("Unexpected row count or missing value in ", file)
  check_levels <- function(v, expected) {
    if (!setequal(v, expected)) stop("Unexpected categories in ", file)
    factor(v, levels = expected)
  }
  if ("age_bin" %in% names(x))
    x$age_bin <- check_levels(x$age_bin, if ("[0,3]" %in% x$age_bin) ages else pi_ages)
  if ("career_stage" %in% names(x)) x$career_stage <- check_levels(x$career_stage, stages)
  if ("window" %in% names(x)) x$window <- check_levels(x$window, windows)
  if ("event_time" %in% names(x)) {
    span <- (n - 1) / 2
    if (!setequal(x$event_time, -span:span) || x$estimate[x$event_time == -1] != 0)
      stop("Check the event-time or reference year in ", file)
  }
  for (pair in list(c("lo","hi"), c("ci_low","ci_high"),
                    c("conf_low","conf_high"), c("conf_low_pct","conf_high_pct"))) {
    if (all(pair %in% names(x)) && any(x[[pair[1]]] > x[[pair[2]]]))
      stop("Reversed confidence interval in ", file)
  }
  x
}

render <- function(module, data, filename, format) {
  w <- module$size_in[1]
  h <- module$size_in[2]
  if (format == "pdf") {
    cairo_pdf(filename, width = w, height = h, bg = "white")
  } else {
    tiff(filename, width = w, height = h, units = "in", res = 600,
         compression = "lzw", type = "cairo", bg = "white")
  }
  on.exit(dev.off())
  grid.newpage()
  figure <- module$make_figure(data)
  grid.draw(figure)
}

# Absolute panel widths reproduce the centred layouts in the submission.
panel_row <- function(..., widths = NULL) {
  panels <- list(...)
  if (is.null(widths)) widths <- rep(10, length(panels))
  arrangeGrob(grobs = panels, nrow = 1, widths = unit(widths, "cm"))
}
two_rows <- function(top, bottom, heights = c(8, 8)) {
  arrangeGrob(top, bottom, ncol = 1, heights = unit(heights, "cm"))
}
classic <- function(title_size = 10, legend = "none") {
  theme_classic(base_size = 9) +
    theme(plot.title.position = "plot",
          plot.title = element_text(face = "bold", size = title_size, hjust = 0),
          axis.line = element_line(linewidth = 0.6),
          axis.ticks = element_line(linewidth = 0.6),
          legend.position = legend, legend.title = element_blank())
}
cohort_theme <- function(legend = "none") {
  theme_classic() +
    theme(legend.position = legend, plot.title.position = "plot",
          plot.title = element_text(hjust = 0, vjust = 1, size = 12, face = "bold"),
          axis.title = element_text(size = 8), axis.text = element_text(size = 8),
          legend.text = element_text(size = 8), legend.title = element_text(size = 8))
}

# Fig. 1b and ED Fig. 2a–d
stage_map <- function(d, title, domain = FALSE, key = TRUE) {
  limits <- if (domain) c(0,40) else quantile(d$women_pct, c(.05,.95)) + c(-1.5,1.5)
  ggplot(d, aes(year_bin, career_stage, fill = women_pct)) +
    geom_tile(colour = "white", linewidth = .4) +
    geom_text(aes(label = pct(.1)(women_pct)), size = 2.5) +
    scale_fill_gradient(low = "#FEE08B", high = "#D73027", limits = limits,
                        oob = squish, labels = pct(), name = if (domain) "% Female" else "Women (%)") +
    scale_x_continuous(breaks = seq(1970,2020,10),
                       labels = c(paste0(seq(1970,2010,10),"s"), "2020-24 (partial)")) +
    scale_y_discrete(labels = if (domain) c("PhD","Postdoc","Junior","Senior") else stages) +
    labs(title = title, x = if (domain) "Year" else "Calendar period", y = "Career stage") +
    cohort_theme(if (key) "right" else "none") +
    theme(axis.text.x = if (domain) element_text(angle = 30, hjust = 1, vjust = 1)
                        else element_text(angle = 20, hjust = .5, vjust = .6))
}

# Fig. 1d and ED Fig. 2e–h
exit_curve <- function(d, title, domain = FALSE) {
  d$gender <- factor(d$gender, c("Men","Women"))
  p <- ggplot(d, aes(age_bin, pred_pct, group = gender)) +
    geom_ribbon(aes(ymin = conf_low_pct, ymax = conf_high_pct, fill = gender),
                alpha = .18, colour = NA) +
    geom_line(aes(colour = gender), linewidth = .9) +
    scale_y_continuous(labels = pct()) +
    scale_colour_manual(values = ribbon_cols) + scale_fill_manual(values = ribbon_cols) +
    labs(title = title, x = "Career age (binned)", y = "Annual probability of leaving astronomy",
         colour = NULL, fill = NULL) +
    cohort_theme("top") + theme(axis.text.x = element_text(angle = 30, hjust = 1, vjust = 1))
  if (!domain) return(p)
  early <- vapply(ages[1:2], function(bin) {
    a <- d[d$age_bin == bin, ]
    sprintf("%.2f%% (M), %.2f%% (F) at %s",
            a$pred_pct[a$gender == "Men"], a$pred_pct[a$gender == "Women"], bin)
  }, character(1))
  later <- range(d$pred_pct[!d$age_bin %in% ages[1:2]])
  captions <- c(early, sprintf("~%.2f–%.2f%% thereafter", later[1], later[2]))
  p + coord_cartesian(ylim = c(0,8)) +
    annotate("text", x = ages[1:3], y = max(d$conf_high_pct) * 1.05,
             label = captions, size = 2.5, hjust = c(-.1,-.08,-.05), vjust = c(2,6,9))
}

# Figs. 3 and 4. Event time -1 is the reference year included in each workbook.
event_panel <- function(d, title, ylab, colour, span, limits, step) {
  ggplot(d, aes(event_time, estimate)) +
    geom_hline(yintercept = 0, linetype = "dashed", linewidth = .5) +
    geom_vline(xintercept = -1, linetype = "dotted", linewidth = .6) +
    geom_errorbar(aes(ymin = ci_low, ymax = ci_high), width = .25, linewidth = .6, colour = colour) +
    geom_line(linewidth = .8, colour = colour) + geom_point(size = 2.4, colour = colour) +
    scale_x_continuous(breaks = seq(-span, span, by = span/5), limits = c(-1,1) * (span + .2)) +
    outcome_axis(limits, step) +
    labs(title = title, x = "Years from first PI award", y = ylab) + classic()
}
outcome_axis <- function(limits, step) {
  scale_y_continuous(limits = limits, breaks = seq(limits[1], limits[2], by = step),
                     labels = label_number(accuracy = if (step >= 1) 1 else .1))
}

# Figs. 3c,f and 4c, ED Figs. 5 and 6. The two windows are already aggregated.
window_panel <- function(d, title, limits, step = .2, title_size = 10,
                         ylab = "Women–men difference (log points)") {
  ggplot(d, aes(window, est)) +
    geom_hline(yintercept = 0, linewidth = .6) +
    geom_errorbar(aes(ymin = lo, ymax = hi), width = .22, linewidth = .6, colour = teal) +
    geom_point(size = 2.6, shape = 16, colour = teal) +
    outcome_axis(limits, step) +
    labs(title = title, x = "Years from first PI award", y = ylab) + classic(title_size)
}
