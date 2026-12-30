# Trends by astronomy domain.
size_in <- c(16, 6.5)
make_figure <- function(d) {
  maps <- lapply(1:4, function(i) {
    stage_map(d[[i]], paste(letters[i], domains[i], sep = "  "), domain = TRUE, key = i == 4)
  })
  curves <- lapply(1:4, function(i) {
    exit_curve(d[[i+4]], paste(letters[i+4], domains[i], sep = "  "), domain = TRUE)
  })
  top <- do.call(panel_row, c(maps, list(widths = c(9.5,9.5,9.5,11.5))))
  two_rows(top, do.call(panel_row, curves))
}
