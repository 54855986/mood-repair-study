# =============================================================================
# Study 1: analysis script, extracted from study1_analysis.qmd with knitr::purl().
# The .qmd is the master file. Edit the .qmd, then run render_study1.R.
# Run this script alone: Rscript study1_analysis.R (from any folder)
# =============================================================================

# =============================================================================
# Study 1: analysis script, extracted from study1_analysis.qmd with knitr::purl().
# The .qmd is the master file. Edit the .qmd, then run render_study1.R.
# Run this script alone: Rscript study1_analysis.R (from any folder)
# =============================================================================

# =============================================================================
# Study 1: analysis script, extracted from study1_analysis.qmd with knitr::purl().
# The .qmd is the master file. Edit the .qmd, then extract this script again.
# Render the report: open study1_analysis.qmd in RStudio and click Render.
# Run this script alone: Rscript study1_analysis.R (from any folder)
# =============================================================================

## ----setup--------------------------------------------------------------------
# ---- Settings ------------------------------------------------------------------
data_file <- NA      # name of the real data file in the folder of this report, e.g. "study1_data.csv". NA = simulated data
sesoi     <- 0.30    # smallest effect size of interest (Cohen's d)
set.seed(2026)

library(ggplot2)
library(knitr)

# Folder of this report. All files (power results, data, saved results) are read from
# and written to this folder, so the report runs from RStudio, Render and Rscript alike.
file_arg <- gsub("~+~", " ", sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)), fixed = TRUE)
run_alone <- length(file_arg) == 1 && !isTRUE(getOption("knitr.in.progress"))   # run with Rscript
out_dir <- if (run_alone) dirname(normalizePath(file_arg)) else normalizePath(getwd())

# Condition labels, codes 1 to 4
cond_labels <- c("Control", "Guilt induction only", "Neutral promise", "Relief promise")

# Colours (autumn palette) and a plain theme with black text
pal <- c("Control" = "#6B4226", "Guilt induction only" = "#B7472A",
         "Neutral promise" = "#D4A017", "Relief promise" = "#708238")
theme_set(theme_minimal(base_size = 12) +
            theme(text = element_text(colour = "black"), axis.text = element_text(colour = "black"),
                  panel.grid.minor = element_blank()))


## ----power--------------------------------------------------------------------
pw_file <- file.path(out_dir, "study1_power_results.csv")
pw <- read.csv(pw_file)
pw30 <- subset(pw, SESOI == 0.30)
kable(pw30[, c("N", "MC1", "MC2", "MC3", "H1", "H2", "H3", "H2_and_H3", "smallest_condition_median")],
      col.names = c("Total N", "MC1", "MC2", "MC3", "H1", "H2", "H3", "H2 and H3", "Smallest condition (median)"),
      digits = 3, caption = "Power at SESOI d = 0.30 under simple randomization (5,000 simulated studies per row)")


## ----power-plot, fig.height = 3.6---------------------------------------------
long <- do.call(rbind, lapply(c("MC1", "MC2", "MC3", "H1", "H2", "H3"), function(t)
  data.frame(N = pw30$N, test = t, power = pw30[[t]])))
ggplot(long, aes(N, power, colour = test)) +
  geom_hline(yintercept = c(0.80, 0.90), linetype = c("dotted", "dashed"), colour = "grey40") +
  geom_vline(xintercept = 1000, colour = "grey70") +
  geom_line(linewidth = 0.8) + geom_point(size = 2) +
  scale_colour_manual(values = c(MC1 = "#6B4226", MC2 = "#7D4E6D", MC3 = "#E07B39",
                                 H1 = "#B7472A", H2 = "#708238", H3 = "#D4A017")) +
  scale_y_continuous(limits = c(0.5, 1), breaks = seq(0.5, 1, 0.1)) +
  labs(x = "Total N", y = "Power", colour = NULL,
       title = "Every test reaches a power of .90 at N = 1,000")


## ----data---------------------------------------------------------------------
if (is.na(data_file)) {
  # ---- Simulated data ------------------------------------------------------------
  # Built so that every effect the report tests is present, with realistic scales.
  N  <- 1000
  d  <- data.frame(prolific_id = sprintf("P%04d", 1:N),
                   cond = sample(1:4, N, replace = TRUE))             # simple randomization
  g  <- as.numeric(d$cond >= 2)                                       # guilt induction
  e  <- rnorm(N)                                                      # environmental self-identity
  clamp <- function(x, k) pmin(k, pmax(1, round(x)))
  lat_g <- -0.8 + g * (1.4 + 0.35 * e) + rnorm(N, 0, 0.8)             # experienced guilt
  lat_p <- -0.5 * g + 0.2 * e + rnorm(N)                              # experienced pride
  lat_m <- 0.40 * (d$cond %in% 2:3) - 0.05 * (d$cond == 4) + 0.15 * e + rnorm(N)  # motivation
  lat_a <- 0.80 * (d$cond == 4) - 0.20 * g + rnorm(N)       # anticipated mood
  for (i in 1:3) d[[paste0("eid_", i)]]       <- clamp(5.2 + 1.2 * e     + rnorm(N, 0, 0.45), 7)
  for (i in 1:3) d[[paste0("guilt_exp_", i)]] <- clamp(1.9 + 0.9 * lat_g + rnorm(N, 0, 0.40), 5)
  for (i in 1:3) d[[paste0("pride_exp_", i)]] <- clamp(2.6 + 0.8 * lat_p + rnorm(N, 0, 0.45), 5)
  for (i in 1:5) d[[paste0("repair_motiv_", i)]] <- clamp(4.3 + 1.1 * lat_m + rnorm(N, 0, 0.75), 7)
  d$repair_motiv_1 <- 8 - d$repair_motiv_1                            # items 1 and 3 are worded
  d$repair_motiv_3 <- 8 - d$repair_motiv_3                            # in the opposite direction
  for (i in 1:2) d[[paste0("antmood_exp_", i)]] <- clamp(5.8 + 1.4 * lat_a + rnorm(N, 0, 0.5), 9)
  d$gender <- sample(c("man", "woman", "other"), N, TRUE, c(.48, .48, .04))
  d$age    <- round(pmin(80, pmax(18, rnorm(N, 40, 13))))
  d$edu    <- sample(1:6, N, TRUE, c(.02, .15, .22, .10, .33, .18))
  d$pol    <- clamp(4.2 + 0.6 * e + rnorm(N, 0, 1.5), 7)               # 1 = extremely conservative
  d$bot_check <- sample(c("leg", "His leg", "a leg", "legs", "arm", ""), N, TRUE,
                        c(.70, .15, .08, .04, .02, .01))
  d$feedback_perception <- ifelse(g == 1, clamp(2.2 + rnorm(N, 0, 1), 7), NA)  # NA = "N/A" option
} else {
  d <- read.csv(file.path(out_dir, data_file))
}

# ---- Exclusions (preregistered) ------------------------------------------------------
n_raw <- nrow(d)
d <- d[complete.cases(d[, c("cond", grep("^(eid|guilt_exp|pride_exp|repair_motiv|antmood_exp)_", names(d), value = TRUE),
                            "gender", "age", "edu", "pol")]), ]          # incomplete responses
n_complete <- nrow(d)
d <- d[!duplicated(d$prolific_id), ]                                  # keep the first response per Prolific ID
n_final <- nrow(d)
d$condition <- factor(cond_labels[d$cond], levels = cond_labels)


## ----allocation---------------------------------------------------------------
kable(as.data.frame(table(Condition = d$condition)), col.names = c("Condition", "n"),
      caption = "Participants per condition")


## ----scores-------------------------------------------------------------------
alpha <- function(x) { k <- ncol(x); k / (k - 1) * (1 - sum(apply(x, 2, var)) / var(rowSums(x))) }
d$repair_motiv_1r <- 8 - d$repair_motiv_1
d$repair_motiv_3r <- 8 - d$repair_motiv_3
items <- list(eid          = paste0("eid_", 1:3),
              guilt_exp    = paste0("guilt_exp_", 1:3),
              pride_exp    = paste0("pride_exp_", 1:3),
              repair_motiv = c("repair_motiv_1r", "repair_motiv_2", "repair_motiv_3r",
                               "repair_motiv_4", "repair_motiv_5"),
              antmood_exp  = paste0("antmood_exp_", 1:2))
for (s in names(items)) d[[s]] <- rowMeans(d[, items[[s]]])

scale_names <- c(eid = "Environmental self-identity (1-7)", guilt_exp = "Experienced guilt (1-5)",
                 pride_exp = "Experienced pride (1-5)", repair_motiv = "Mood repair motivation (1-7)",
                 antmood_exp = "Anticipated mood (1-9)")
kable(data.frame(Scale = scale_names[names(items)], Items = sapply(items, length),
                 alpha = sapply(items, function(i) alpha(d[, i]))),
      row.names = FALSE, digits = 2, col.names = c("Scale", "Items", "Cronbach's alpha"))


## ----descriptives-------------------------------------------------------------
desc <- aggregate(cbind(eid, guilt_exp, pride_exp, repair_motiv, antmood_exp) ~ condition, data = d,
                  FUN = function(x) sprintf("%.2f (%.2f)", mean(x), sd(x)))
names(desc) <- c("Condition", "EID", "Guilt", "Pride", "Mood repair motivation", "Anticipated mood")
kable(desc, caption = "Mean (SD) by condition")


## ----means-plot, fig.height = 4.2---------------------------------------------
mean_ci <- function(x) { m <- mean(x); h <- qt(.975, length(x) - 1) * sd(x) / sqrt(length(x)); c(m, m - h, m + h) }
outcomes <- c(guilt_exp = "Experienced guilt", antmood_exp = "Anticipated mood",
              repair_motiv = "Mood repair motivation")
md <- do.call(rbind, lapply(names(outcomes), function(o) {
  a <- aggregate(d[[o]], list(condition = d$condition), mean_ci)
  data.frame(outcome = outcomes[o], condition = a$condition, m = a$x[, 1], lo = a$x[, 2], hi = a$x[, 3])
}))
md$outcome <- factor(md$outcome, levels = outcomes)
ggplot(md, aes(condition, m, colour = condition)) +
  geom_pointrange(aes(ymin = lo, ymax = hi), size = 0.5) +
  facet_wrap(~ outcome, scales = "free_y") +
  scale_colour_manual(values = pal, guide = "none") +
  scale_x_discrete(labels = c("Control", "Guilt\nonly", "Neutral\npromise", "Relief\npromise")) +
  labs(x = NULL, y = "Mean with 95% CI", title = "Outcome means by condition")


## ----checks-------------------------------------------------------------------
d$bot_pass <- grepl("\\blegs?\\b", d$bot_check, ignore.case = TRUE)   # passed if the answer names the leg
fp <- aggregate(feedback_perception ~ condition, data = d, FUN = function(x) sprintf("%.2f (%.2f)", mean(x), sd(x)))
kable(data.frame(Condition = levels(d$condition),
                 `Bot check passed (%)` = round(100 * tapply(d$bot_pass, d$condition, mean), 1),
                 `Feedback perception, M (SD)` = fp$feedback_perception[match(levels(d$condition), fp$condition)],
                 check.names = FALSE),
      row.names = FALSE,
      caption = "Bot check and feedback perception (1 = extremely bad, 7 = extremely good). Empty = the N/A option")


## ----models-------------------------------------------------------------------
z <- function(x) as.numeric(scale(x))
d$guilt_exp_z    <- z(d$guilt_exp)       # z-scored across all participants,
d$antmood_exp_z  <- z(d$antmood_exp)     # so every condition coefficient is a Cohen's d
d$repair_motiv_z <- z(d$repair_motiv)
d$eid_z          <- z(d$eid)
d$gender  <- relevel(factor(d$gender), ref = "man")
d$guilt   <- as.numeric(d$cond >= 2)     # 1 = guilt induction (guilt induction only, neutral, relief)
d$relief  <- as.numeric(d$cond == 4)     # 1 = relief promise
d$neutral <- as.numeric(d$cond == 3)     # 1 = neutral promise

pair <- function(a, b) subset(d, cond %in% c(a, b))   # only the two conditions compared
covs <- "+ eid + gender + age + edu + pol"
f    <- function(lhs, x, cov = TRUE) as.formula(paste(lhs, "~", x, if (cov) covs else ""))

# Manipulation checks, no covariates
m_mc1 <- lm(f("guilt_exp_z",   "guilt",   FALSE), data = pair(1, 2))   # guilt induction only vs control
m_mc2 <- lm(f("antmood_exp_z", "relief",  FALSE), data = pair(2, 4))   # relief promise vs guilt induction only
m_mc3 <- lm(f("antmood_exp_z", "neutral", FALSE), data = pair(2, 3))   # neutral promise vs guilt induction only
# Hypotheses, with covariates
m_h1  <- lm(f("repair_motiv_z", "guilt"),   data = pair(1, 2))
m_h2  <- lm(f("repair_motiv_z", "relief"),  data = pair(2, 4))
m_h3  <- lm(f("repair_motiv_z", "neutral"), data = pair(2, 3))
# Sensitivity analysis S1, hypotheses without covariates
s_h1  <- lm(f("repair_motiv_z", "guilt",   FALSE), data = pair(1, 2))
s_h2  <- lm(f("repair_motiv_z", "relief",  FALSE), data = pair(2, 4))
s_h3  <- lm(f("repair_motiv_z", "neutral", FALSE), data = pair(2, 3))
# Exploratory analyses
m_e1  <- lm(f("repair_motiv_z", "relief"),        data = pair(3, 4))   # relief vs neutral promise
m_e2  <- lm(f("antmood_exp_z",  "relief", FALSE), data = pair(3, 4))
m_e3  <- lm(guilt_exp_z ~ guilt * eid_z, data = d)                      # all conditions

# Estimate and 95% CI of one term
est_ci <- function(m, term) c(est = unname(coef(m)[term]), lo = confint(m)[term, 1], hi = confint(m)[term, 2])

# Decision rule (Table 1). For "lowers" and "does not lower" the CI is flipped in sign,
# so the rule for "raises" and "does not raise" applies.
decide <- function(pred, lo, hi) {
  if (pred %in% c("lowers", "does not lower")) { t <- -hi; hi <- -lo; lo <- t }
  if (pred %in% c("does not raise", "does not lower")) {
    if (hi < sesoi) return("supported")
    if (lo > sesoi) return("not supported")
    return("inconclusive")
  }
  if (lo > 0 & hi > sesoi) return("supported")
  if (hi < sesoi)          return("not supported")
  "inconclusive"
}

verdicts <- function(models) {
  tab <- data.frame(
    Test       = c("MC1", "MC2", "MC3", "H1", "H2", "H3"),
    Comparison = c("guilt induction only vs. control", "relief promise vs. guilt induction only",
                   "neutral promise vs. guilt induction only", "guilt induction only vs. control",
                   "relief promise vs. guilt induction only", "neutral promise vs. guilt induction only"),
    Prediction = c("raises", "raises", "does not raise", "raises", "lowers", "does not lower"))
  terms <- c("guilt", "relief", "neutral", "guilt", "relief", "neutral")
  est <- t(mapply(est_ci, models, terms))
  tab$d  <- est[, "est"]; tab$lo <- est[, "lo"]; tab$hi <- est[, "hi"]
  tab$Decision <- mapply(decide, tab$Prediction, tab$lo, tab$hi)
  tab$Interpreted <- c("", "", "",
                       ifelse(tab$Decision[1:3] == "supported", "yes", paste0("no, MC", 1:3, " not supported")))
  tab
}
show <- function(tab) {
  out <- tab
  out$`95% CI` <- sprintf("[%.2f, %.2f]", tab$lo, tab$hi)
  out$d <- sprintf("%.2f", tab$d)
  out[, setdiff(names(out), c("lo", "hi"))]
}

main <- verdicts(list(m_mc1, m_mc2, m_mc3, m_h1, m_h2, m_h3))
sens <- verdicts(list(m_mc1, m_mc2, m_mc3, s_h1, s_h2, s_h3))
sens$`Same conclusion` <- ifelse(sens$Decision == main$Decision, "yes", "no")


## ----mc-----------------------------------------------------------------------
mc <- show(main[1:3, ])
kable(mc[, c("Test", "Comparison", "Prediction", "d", "95% CI", "Decision")], row.names = FALSE,
      caption = "Manipulation checks (Cohen's d, unadjusted models)")


## ----hyp----------------------------------------------------------------------
hy <- show(main[4:6, ])
kable(hy[, c("Test", "Comparison", "Prediction", "d", "95% CI", "Decision", "Interpreted")], row.names = FALSE,
      caption = "Hypotheses (Cohen's d, models with covariates)")


## ----forest, fig.height = 3.8-------------------------------------------------
fd <- main
fd$Test <- factor(fd$Test, levels = rev(fd$Test))
ggplot(fd, aes(d, Test, colour = Decision)) +
  annotate("rect", xmin = -sesoi, xmax = sesoi, ymin = -Inf, ymax = Inf, fill = "grey92") +
  geom_vline(xintercept = 0, colour = "grey40") +
  geom_vline(xintercept = c(-sesoi, sesoi), linetype = "dashed", colour = "grey40") +
  geom_pointrange(aes(xmin = lo, xmax = hi), size = 0.5) +
  scale_colour_manual(values = c("supported" = "#708238", "not supported" = "#B7472A",
                                 "inconclusive" = "#D4A017"), drop = FALSE) +
  labs(x = "Cohen's d with 95% CI (shaded band = smaller than the SESOI)", y = NULL, colour = NULL,
       title = "Manipulation checks and hypotheses")


## ----sens---------------------------------------------------------------------
ss <- show(sens[4:6, ])
kable(ss[, c("Test", "d", "95% CI", "Decision", "Same conclusion")], row.names = FALSE,
      caption = "S1, hypotheses without covariates")


## ----expl---------------------------------------------------------------------
ex <- rbind(est_ci(m_e1, "relief"), est_ci(m_e2, "relief"), est_ci(m_e3, "guilt:eid_z"))
kable(data.frame(Analysis   = c("E1", "E2", "E3"),
                 Comparison = c("relief promise vs. neutral promise", "relief promise vs. neutral promise",
                                "all four conditions"),
                 Outcome    = c("mood repair motivation", "anticipated mood", "experienced guilt"),
                 Term       = c("relief promise (d)", "relief promise (d)",
                                "guilt induction x environmental self-identity (b, both z-scored)"),
                 Estimate   = sprintf("%.2f", ex[, "est"]),
                 `95% CI`   = sprintf("[%.2f, %.2f]", ex[, "lo"], ex[, "hi"]), check.names = FALSE),
      row.names = FALSE, caption = "Exploratory analyses (estimates only)")


## ----e3-plot, fig.height = 3.6------------------------------------------------
ggplot(d, aes(eid, guilt_exp, colour = factor(guilt, labels = c("Control", "Guilt induction")))) +
  geom_jitter(width = 0.08, height = 0.08, alpha = 0.25, size = 1) +
  geom_smooth(method = "lm", se = TRUE, formula = y ~ x) +
  scale_colour_manual(values = c("Control" = "#6B4226", "Guilt induction" = "#B7472A")) +
  labs(x = "Environmental self-identity (1-7)", y = "Experienced guilt (1-5)", colour = NULL,
       title = "E3: guilt by environmental self-identity") +
  theme(legend.position = "top")


## ----save---------------------------------------------------------------------
write.csv(main, file.path(out_dir, "study1_results.csv"), row.names = FALSE)
write.csv(sens, file.path(out_dir, "study1_results_sensitivity.csv"), row.names = FALSE)
write.csv(data.frame(Analysis = c("E1", "E2", "E3"), round(ex, 3)),
          file.path(out_dir, "study1_results_exploratory.csv"), row.names = FALSE)


## ----session------------------------------------------------------------------
sessionInfo()

