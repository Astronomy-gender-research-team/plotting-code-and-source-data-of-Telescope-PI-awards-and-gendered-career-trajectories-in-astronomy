# Columns represent authorship roles.
size_in <- c(12.2, 6.5)
make_figure <- function(d) {
  roles <- c("first-author", "corresponding-author", "other co-authored")
  draw_row <- function(keys, outcome, limits) {
    plots <- lapply(seq_along(keys), function(i) {
      title <- sprintf("%s  Women–men difference\n    in %s %s change", keys[i], roles[i], outcome)
      window_panel(d[[keys[i]]], title, limits, title_size = 9)
    })
    do.call(panel_row, plots)
  }
  two_rows(draw_row(c("a","b","c"), "citation-rate", c(-.3,.5)),
           draw_row(c("d","e","f"), "publication-output", c(-.4,.5)))
}
