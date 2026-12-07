# =============================================================================
# Study 1: power analysis, extracted from study1_power.qmd with knitr::purl().
# The .qmd is the master file. Edit the .qmd, then extract this script again.
# Render the report: open study1_power.qmd in RStudio and click Render.
# Run this script alone: Rscript study1_power.R (from any folder). It reuses
# study1_power_results.csv unless rerun <- TRUE (about one minute).
# =============================================================================

## ----settings-----------------------------------------------------------------
n_sims <- 5000                          # simulated studies per setting
sesois <- c(0.20, 0.30)                 # SESOI compared (chosen: 0.30)
n_tot  <- c(800, 900, 1000, 1100, 1200) # total N compared (chosen: 1,000)
rerun  <- FALSE                         # TRUE = run the simulation again (about one minute)

library(ggplot2)
library(knitr)

# Folder of this report. The results are saved here and reused on the next render.
file_arg <- gsub("~+~", " ", sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)), fixed = TRUE)
run_alone <- length(file_arg) == 1 && !isTRUE(getOption("knitr.in.progress"))   # run with Rscript
out_dir <- if (run_alone) dirname(normalizePath(file_arg)) else normalizePath(getwd())
res_file <- file.path(out_dir, "study1_power_results.csv")

theme_set(theme_minimal(base_size = 12) +
            theme(text = element_text(colour = "black"), axis.text = element_text(colour = "black"),
                  panel.grid.minor = element_blank()))


## ----simulation---------------------------------------------------------------
# Condition codes: 1 control, 2 guilt induction only, 3 neutral promise, 4 relief promise

# 95% CI of the difference "condition a minus condition b"
# (equal-variance t, the same interval as lm(outcome ~ condition indicator) on the two conditions)
ci <- function(y, cond, a, b) t.test(y[cond == a], y[cond == b], var.equal = TRUE)$conf.int

# One simulated study: TRUE/FALSE for "supported" in each of the six tests
one_study <- function(N, s) {
  cond  <- sample(1:4, N, replace = TRUE)          # simple randomization
  guilt <- c(0, s, s, s)[cond] + rnorm(N)          # experienced guilt
  motiv <- c(0, s, s, 0)[cond] + rnorm(N)          # mood repair motivation
  mood  <- c(0, 0, 0, s)[cond] + rnorm(N)          # anticipated mood
  mc1 <- ci(guilt, cond, 2, 1)
  mc2 <- ci(mood,  cond, 4, 2)
  mc3 <- ci(mood,  cond, 3, 2)
  h1  <- ci(motiv, cond, 2, 1)
  h2  <- ci(motiv, cond, 4, 2)
  h3  <- ci(motiv, cond, 3, 2)
  c(MC1 = mc1[1] > 0 & mc1[2] > s,      # raises
    MC2 = mc2[1] > 0 & mc2[2] > s,      # raises
    MC3 = mc3[2] < s,                   # does not raise
    H1  = h1[1]  > 0 & h1[2]  > s,      # raises
    H2  = h2[2]  < 0 & h2[1]  < -s,     # lowers
    H3  = h3[1]  > -s,                  # does not lower
    smallest = min(tabulate(cond, 4)))  # size of the smallest condition
}

# Power for one total N and one SESOI
power_at <- function(N, s) {
  sims <- replicate(n_sims, one_study(N, s))
  ok   <- sims[1:6, ] == 1
  p    <- rowMeans(ok)
  data.frame(N = N, SESOI = s, t(round(p, 3)),
             H2_and_H3 = round(mean(ok["H2", ] & ok["H3", ]), 3),
             lowest    = round(min(p), 3),
             smallest_condition_median = median(sims["smallest", ]))
}

if (rerun || !file.exists(res_file)) {
  set.seed(1)
  results <- do.call(rbind, lapply(sesois, function(s)
    do.call(rbind, lapply(n_tot, function(N) power_at(N, s)))))
  write.csv(results, res_file, row.names = FALSE)
} else {
  results <- read.csv(res_file)          # saved results of the last run (seed 1)
}


## ----table--------------------------------------------------------------------
tab_for <- function(s) {
  r <- subset(results, SESOI == s)
  kable(r[, c("N", "MC1", "MC2", "MC3", "H1", "H2", "H3", "H2_and_H3", "smallest_condition_median")],
        col.names = c("Total N", "MC1", "MC2", "MC3", "H1", "H2", "H3", "H2 and H3", "Smallest condition (median)"),
        digits = 3, row.names = FALSE,
        caption = sprintf("Power at SESOI d = %.2f (%s simulated studies per row)", s, format(n_sims, big.mark = ",")))
}
tab_for(0.30)


## ----plot, fig.height = 3.8---------------------------------------------------
r30  <- subset(results, SESOI == 0.30)
long <- do.call(rbind, lapply(c("MC1", "MC2", "MC3", "H1", "H2", "H3"), function(t)
  data.frame(N = r30$N, test = t, power = r30[[t]])))
ggplot(long, aes(N, power, colour = test)) +
  geom_hline(yintercept = 0.90, linetype = "dashed", colour = "grey40") +
  geom_hline(yintercept = 0.80, linetype = "dotted", colour = "grey40") +
  geom_vline(xintercept = 1000, colour = "grey70") +
  geom_line(linewidth = 0.8) + geom_point(size = 2) +
  scale_colour_manual(values = c(MC1 = "#6B4226", MC2 = "#7D4E6D", MC3 = "#E07B39",
                                 H1 = "#B7472A", H2 = "#708238", H3 = "#D4A017")) +
  scale_x_continuous(breaks = n_tot, labels = format(n_tot, big.mark = ",")) +
  scale_y_continuous(limits = c(0.5, 1), breaks = seq(0.5, 1, 0.1)) +
  labs(x = "Total N", y = "Power", colour = NULL,
       title = "Power at SESOI d = 0.30 (dashed line = .90, dotted line = .80)")


## ----numbers------------------------------------------------------------------
p1000 <- subset(results, SESOI == 0.30 & N == 1000)
f <- function(x) sub("^0", "", sprintf("%.2f", x))


## ----table20------------------------------------------------------------------
tab_for(0.20)


## ----session------------------------------------------------------------------
sessionInfo()

