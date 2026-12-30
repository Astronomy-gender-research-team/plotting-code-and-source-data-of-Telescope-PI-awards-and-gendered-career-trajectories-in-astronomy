# Exit probability changes are already in percentage points.
# The submitted PDF uses -4 to 4, including for the window estimates.
size_in <- c(12, 3.5)
make_figure <- function(d) {
  limits <- c(-4,4)
  y <- "Difference in annual exit probability\n(percentage points)"
  panel_row(
    event_panel(d$a, "a  Change in exit probability after first PI award: women",
                y, gender_cols[["Women"]], 5, limits, 2),
    event_panel(d$b, "b  Change in exit probability after first PI award: men",
                y, gender_cols[["Men"]], 5, limits, 2),
    window_panel(d$c, "c  Women–men difference in exit-probability change", limits, step = 2,
                 ylab = "Women–men difference in exit-probability change\n(percentage points)")
  )
}
