# figure_flow.R
# Study 1 flow: the four conditions side by side (base R grid, no extra packages).
# Figure 1 of the Study 1 manuscript. Run from any folder: Rscript figure_flow.R
# The figure is saved as figure_flow.png next to this script.
library(grid)

file_arg <- gsub("~+~", " ", sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)), fixed = TRUE)
script_dir <- tryCatch({
  if (length(file_arg) == 1) dirname(normalizePath(file_arg))           # run with Rscript
  else if (!is.null(sys.frame(1)$ofile)) dirname(sys.frame(1)$ofile)   # run with source()
  else dirname(rstudioapi::getSourceEditorContext()$path)              # run in RStudio
}, error = function(e) getwd())
out <- file.path(script_dir, "figure_flow.png")
png(out, width = 8, height = 8, units = "in", res = 200)
grid.newpage()

x  <- c(0.14, 0.38, 0.62, 0.86)            # column centres, conditions 1-4
w  <- 0.21; h <- 0.050                     # box size
rows <- seq(0.86, 0.10, length.out = 11)   # 11 row positions, top to bottom

box <- function(xc, row, label, shade = FALSE, width = w, empty = FALSE) {
  if (empty) {
    grid.roundrect(xc, rows[row], width, h, r = unit(0.25, "snpc"),
                   gp = gpar(lwd = 0.8, lty = 2, col = "grey60", fill = NA))
    grid.text(label, xc, rows[row], gp = gpar(fontsize = 8.5, col = "grey45"))
  } else {
    grid.roundrect(xc, rows[row], width, h, r = unit(0.25, "snpc"),
                   gp = gpar(lwd = 1.2, fill = if (shade) "grey85" else "white"))
    grid.text(label, xc, rows[row], gp = gpar(fontsize = 9))
  }
}
span <- function(from, to) c(mean(x[c(from, to)]), x[to] - x[from] + w)   # centre and width over columns
full <- function(row, label, shade = FALSE) box(0.5, row, label, shade, width = 0.93)
txt  <- function(xc, y, s, bold = FALSE, size = 10, just = "centre", col = "black")
  grid.text(s, xc, y, just = just,
            gp = gpar(fontsize = size, col = col, fontface = if (bold) "bold" else "plain"))

# Column headings
heads <- c("Control", "Guilt manipulation\nonly", "Neutral promise", "Relief promise")
for (i in 1:4) txt(x[i], 0.945, heads[i], bold = TRUE, size = 9.5)

# Rows shared by all conditions
full(1, "Consent, demographics, and bot check (after the gender question)")
full(2, "Environmental self-identity and filler task")
full(3, "Mission statements and vote")
full(5, "Experienced guilt and pride")
full(7, "Mood repair motivation (outcome)", shade = TRUE)
full(8, "Anticipated mood (manipulation check)")
full(9, "Feedback perception")
full(11, "Debriefing")

# Row 4: feedback
box(x[1], 4, "No feedback", empty = TRUE)
s <- span(2, 4); box(s[1], 4, "Guilt manipulation (negative carbon feedback, 20 s minimum)", width = s[2])

# Row 6: promise
s <- span(1, 2); box(s[1], 6, "No promise", width = s[2], empty = TRUE)
box(x[3], 6, "Neutral pictures promised\n(10 s minimum)")
box(x[4], 6, "Pleasant pictures promised\n(10 s minimum)")

# Row 10: picture task (last task of the study)
s <- span(1, 2); box(s[1], 10, "No pictures", width = s[2], empty = TRUE)
box(x[3], 10, "Choice of the most\nneutral of 4 pictures")
box(x[4], 10, "Choice of the most\npleasant of 4 pictures")

# Legend
txt(0.035, 0.035, "Shaded = outcome. Dashed = nothing shown. About 250 per condition.\nThe control and guilt manipulation only conditions follow Hurst and Sintov (2022, Study 2) up to the guilt and pride ratings.",
    size = 7.5, just = "left", col = "grey30")

dev.off()
cat("Saved", out, "\n")
