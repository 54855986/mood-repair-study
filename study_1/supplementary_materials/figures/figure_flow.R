# figure_flow.R
# Flow of the survey: the four conditions side by side, one column per condition (base R grid, no extra packages).
# Figure 1 of the manuscript. Run from any folder: Rscript figure_flow.R
# The figure is saved as figure_flow.png next to this script.
# Style: plain boxes and arrows. An arrow that passes a row marks a step that the condition did not include.
# A light gray band with a dashed border marks the steps replicated from Hurst and Sintov (2022, Study 2),
# from consent to the experienced guilt and pride ratings. A key at the bottom explains the band (APA 7: legend inside the figure).
library(grid)

file_arg <- gsub("~+~", " ", sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)), fixed = TRUE)
script_dir <- tryCatch({
  if (length(file_arg) == 1) dirname(normalizePath(file_arg))           # run with Rscript
  else if (!is.null(sys.frame(1)$ofile)) dirname(sys.frame(1)$ofile)   # run with source()
  else dirname(rstudioapi::getSourceEditorContext()$path)              # run in RStudio
}, error = function(e) getwd())
out <- file.path(script_dir, "figure_flow.png")

# Column headings = the four conditions
heads <- c("Neutral control", "Guilt only", "Guilt and\nNeutral promise", "Guilt and\nRelief promise")

# One row per survey step, one entry per condition (NA = the condition did not include the step)
all4 <- function(s) rep(s, 4)
steps <- list(
  all4("Consent, demographics,\nand bot check"),
  all4("Environmental self-identity\nand filler task"),
  all4("Mission statements\nand vote"),
  c(NA, "Guilt manipulation", "Guilt manipulation", "Guilt manipulation"),
  all4("Experienced guilt\nand pride"),
  c(NA, NA, "Neutral promise", "Relief promise"),
  all4("Mood repair motivation"),
  all4("Anticipated mood"),
  all4("Feedback perception"),
  c(NA, NA, "Choice of the most\nneutral of four pictures", "Choice of the most\npleasant of four pictures"),
  all4("Debriefing")
)

x <- c(0.125, 0.375, 0.625, 0.875)                          # column centres
w <- 0.215; h <- 0.052                                      # box width and height
y <- seq(0.855, 0.105, length.out = length(steps))          # row centres, top to bottom (room for the key below)
rep_rows <- 1:5                                             # replicated steps: consent to experienced guilt and pride

png(out, width = 11, height = 13, units = "in", res = 300)
grid.newpage()

# Gray band behind the replicated steps, drawn first so the boxes and arrows sit on top
pad <- 0.009
band_top <- y[min(rep_rows)] + h / 2 + pad; band_bot <- y[max(rep_rows)] - h / 2 - pad
grid.rect(0.5, (band_top + band_bot) / 2, 0.985, band_top - band_bot,
          gp = gpar(fill = "gray88", col = "black", lwd = 1.2, lty = "dashed"))

# Key: a small copy of the band and its meaning
grid.rect(0.215, 0.035, 0.045, 0.022, gp = gpar(fill = "gray88", col = "black", lwd = 1.2, lty = "dashed"))
grid.text("Procedure replicated from Hurst and Sintov (2022, Study 2)", 0.25, 0.035,
          just = "left", gp = gpar(fontsize = 12.5))

for (i in 1:4) grid.text(heads[i], x[i], 0.955, gp = gpar(fontsize = 15, fontface = "bold", lineheight = 1))

for (col in 1:4) {
  rows <- which(!is.na(sapply(steps, `[`, col)))           # steps this condition included
  for (r in rows) {
    grid.rect(x[col], y[r], w, h, gp = gpar(lwd = 1.6, fill = "white"))
    grid.text(steps[[r]][col], x[col], y[r], gp = gpar(fontsize = 12.5, lineheight = 1))
  }
  for (k in seq_along(rows)[-1]) {                          # arrow from each box to the next box of the column
    grid.lines(x[col], c(y[rows[k - 1]] - h / 2, y[rows[k]] + h / 2),
               arrow = arrow(angle = 20, length = unit(0.13, "in"), type = "closed"),
               gp = gpar(lwd = 1.6, fill = "black"))
  }
}

dev.off()
cat("Saved", out, "\n")
