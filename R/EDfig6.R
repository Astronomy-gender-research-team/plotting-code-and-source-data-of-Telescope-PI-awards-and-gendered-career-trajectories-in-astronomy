# Domain-specific estimates for citations (a–d) and publications (e–h).
# In particular, panel f reads EDfig6f (Galactic output), independently of b.
size_in <- c(16, 6.5)
make_figure <- function(d) {
  draw_row <- function(keys, outcome, limits) {
    plots <- lapply(seq_along(keys), function(i) {
      title <- sprintf("%s  Women–men difference in %s change:\n    %s", keys[i], outcome, domains[i])
      window_panel(d[[keys[i]]], title, limits, step = .3, title_size = 9)
    })
    do.call(panel_row, plots)
  }
  two_rows(draw_row(c("a","b","c","d"), "citation-rate", c(-.5,1.25)),
           draw_row(c("e","f","g","h"), "publication-output", c(-.6,.9)))
}
