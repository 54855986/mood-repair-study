# =============================================================================
# Study 1: power analysis by simulation
# Same conditions, tests and decision rules as study1_analysis.qmd and Table 1 of
# the Study 1 manuscript.
# Run from any folder: Rscript study1_power.R (about 1 minute).
# =============================================================================
#
# CONDITIONS
#   control               no feedback, no promise
#   guilt induction only  negative feedback, no promise
#   neutral promise       negative feedback, then the promise of four neutral pictures
#   relief promise        negative feedback, then the promise of four pleasant pictures
#
# ALLOCATION
#   Simple randomization. Each participant has a 1 in 4 chance of each condition, so the
#   condition sizes vary from study to study around N / 4. The simulation draws them
#   the same way, so the power below already includes this variation.
#
# TESTS SIMULATED                                                      comparison
#   MC1  the guilt induction raises experienced guilt                  guilt induction only vs control
#   MC2  after the guilt induction, the relief promise raises
#        anticipated mood                                              relief promise vs guilt induction only
#   MC3  after the guilt induction, the neutral promise does not
#        raise anticipated mood                                        neutral promise vs guilt induction only
#   H1   the guilt induction raises mood repair motivation             guilt induction only vs control
#   H2   after the guilt induction, the relief promise lowers
#        mood repair motivation                                        relief promise vs guilt induction only
#   H3   after the guilt induction, the neutral promise does not
#        lower mood repair motivation                                  neutral promise vs guilt induction only
#
# TRUE PATTERN SIMULATED (the predicted one; outcomes in SD units, so effects are d)
#   condition                control  guilt only  neutral  relief
#   Experienced guilt          0        SESOI      SESOI    SESOI
#   Mood repair motivation     0        SESOI      SESOI    0
#   Anticipated mood           0        0          0        SESOI
#   So MC1 = MC2 = H1 = +SESOI, H2 = -SESOI, and MC3 = H3 = 0.
#   MC1 and MC2 are simulated at the SESOI, which is conservative. The effects found
#   before were much larger (guilt d = 1.10 in our reanalysis of Hurst & Sintov, 2022;
#   anticipated mood 5.20 vs 7.52 on a 1-9 scale in Batson et al., 1989, Study 3).
#
# SIMPLIFICATIONS
#   - Normal outcomes with SD = 1 in every condition.
#   - The three outcomes are simulated independently. Their correlation does not change
#     the power of any single test, nor the joint chance for H2 and H3 (same outcome).
#   - Covariates are left out. They can only shrink the error, so the power for H1 to H3
#     is a little conservative.
#   - Each test compares two conditions with a 95% CI (equal-variance t, the same interval
#     as lm(outcome ~ condition indicator) on those two conditions).
#
# POWER = chance that a test is "supported" when the pattern above is true
#   raises            supported if CI lower limit > 0 and upper limit > SESOI
#   lowers            supported if CI upper limit < 0 and lower limit < -SESOI
#   does not raise    supported if CI upper limit < SESOI
#   does not lower    supported if CI lower limit > -SESOI
#   H2_and_H3 = chance that H2 and H3 are both supported in the same study. They share
#   the guilt induction only condition, so this is lower than the product of the two.
#
# SETTINGS
#   SESOI d = 0.20 and d = 0.30 (chosen: 0.30)
#   total N from 800 to 1,200 (chosen: 1,000)
#   5,000 simulated studies per setting, seed 1
# =============================================================================

set.seed(1)
n_sims <- 5000
sesois <- c(0.20, 0.30)
n_tot  <- c(800, 900, 1000, 1100, 1200)

# Condition codes: 1 control, 2 guilt induction only, 3 neutral promise, 4 relief promise

# 95% CI of the difference "condition a minus condition b" for one outcome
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
  sims <- replicate(n_sims, one_study(N, s))   # 7 rows x n_sims columns
  ok   <- sims[1:6, ] == 1
  p    <- rowMeans(ok)
  data.frame(N = N, SESOI = s, t(round(p, 3)),
             H2_and_H3 = round(mean(ok["H2", ] & ok["H3", ]), 3),
             lowest    = round(min(p), 3),
             smallest_condition_median = median(sims["smallest", ]))
}

results <- do.call(rbind, lapply(sesois, function(s)
  do.call(rbind, lapply(n_tot, function(N) power_at(N, s)))))

cat("\nPower by total N under simple randomization (minimum .80, aim .90)\n")
cat("H2_and_H3 = chance that H2 and H3 are both supported in the same study\n\n")
print(results, row.names = FALSE)

# Save the results in the folder of this script,
# wherever R's working directory happens to be.
script_dir <- tryCatch({
  file_arg <- gsub("~+~", " ", sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)), fixed = TRUE)
  if (length(file_arg) == 1) dirname(normalizePath(file_arg))           # run with Rscript
  else if (!is.null(sys.frame(1)$ofile)) dirname(sys.frame(1)$ofile)   # run with source()
  else dirname(rstudioapi::getSourceEditorContext()$path)              # run in RStudio
}, error = function(e) getwd())
write.csv(results, file.path(script_dir, "study1_power_results.csv"), row.names = FALSE)
cat("\nSaved to", file.path(script_dir, "study1_power_results.csv"), "\n")
