# Citation and publication estimates are in log points.
size_in <- c(12.2, 6.5)
make_figure <- function(d) {
  citations <- c(-.4, .9)
  output <- c(-.6, 1)
  y1 <- "Estimated difference\nin log field-normalized citations"
  y2 <- "Estimated difference in log article count"
  top <- panel_row(
    event_panel(d$a, "a  Citation-rate change after first PI award: women",
                y1, gender_cols[["Women"]], 10, citations, .2),
    event_panel(d$b, "b  Citation-rate change after first PI award: men",
                y1, gender_cols[["Men"]], 10, citations, .2),
    window_panel(d$c, "c  Women–men difference in citation-rate change", citations)
  )
  bottom <- panel_row(
    event_panel(d$d, "d  Publication-output change after first PI award: women",
                y2, gender_cols[["Women"]], 10, output, .2),
    event_panel(d$e, "e  Publication-output change after first PI award: men",
                y2, gender_cols[["Men"]], 10, output, .2),
    window_panel(d$f, "f  Women–men difference in publication-output change", output)
  )
  two_rows(top, bottom)
}
