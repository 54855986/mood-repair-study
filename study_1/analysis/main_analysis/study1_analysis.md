# Study 1: Analysis


**Contents**

1.  [Purpose](#purpose)
2.  [Settings](#settings)
3.  [Participants and exclusions](#participants-and-exclusions)
4.  [Measures and reliability](#measures-and-reliability)
5.  [Descriptive statistics](#descriptive-statistics)
6.  [Analysis strategy](#analysis-strategy)
7.  [Manipulation checks](#manipulation-checks)
8.  [Hypotheses](#hypotheses)
9.  [Sensitivity analyses](#sensitivity-analyses)
10. [Exploratory analyses](#exploratory-analyses)
11. [Saved results](#saved-results)
12. [Software](#software)

# Purpose

This report contains the complete analysis of Study 1. It tests three
manipulation checks (MC1 to MC3) and four hypotheses (H1 to H4), and it
runs two sensitivity analyses (S1 and S2) and two exploratory analyses
(E1 and E2). Table 1 of the manuscript lists every test with its
decision rule. The sample size is justified in the power report
(`study1_power.md`).

# Settings

<details class="code-fold">
<summary>Show the code</summary>

``` r
library(knitr)
data_file <- NA      # name of the data file in this folder, e.g. "study1_data.csv". NA = simulated data
sesoi     <- 0.30    # SESOI of MC1 to MC3 and H1 to H3 (d)
sesoi_h4  <- 0.22    # SESOI of H4 (b)
set.seed(2026)
cond_labels <- c("Control", "Guilt induction only", "Neutral promise", "Relief promise")

# Folder of this report: files are read from and written to it,
# whether the report is rendered or its chunks are run in the console
here <- if (isTRUE(getOption("knitr.in.progress"))) getwd() else
  dirname(rstudioapi::getSourceEditorContext()$path)

# Text helpers for the results sentences
f2  <- function(x) sprintf("%.2f", x)
apa <- function(est, lo, hi, sym = "d") sprintf("*%s* = %s, 95%% CI [%s, %s]", sym, f2(est), f2(lo), f2(hi))
```

</details>

**Simulated data.** This report runs on simulated data. The numbers only
show that the code works and how the results will be reported. They are
not findings. To analyse the real data, set data_file in the Settings
chunk and render again.

# Participants and exclusions

We excluded incomplete responses and second responses from the same
Prolific ID. Participants who failed the bot check stayed in the sample.
Only the sensitivity analysis S1 leaves them out.

<details class="code-fold">
<summary>Show the code</summary>

``` r
if (is.na(data_file)) {
  # Simulated data in the format of the survey export (codes 1 to 4 = the four conditions)
  N <- 1000
  d <- data.frame(id = 1:N, prolific_id = sprintf("P%04d", 1:N), cond = sample(1:4, N, replace = TRUE))
  g <- as.numeric(d$cond >= 2); e <- rnorm(N)
  item <- function(lat, m, s, k, err) pmin(k, pmax(1, round(m + s * lat + rnorm(N, 0, err))))
  lat_g <- -0.8 + g * (1.4 + 0.35 * e) + rnorm(N, 0, 0.8)
  lat_m <- 0.40 * (d$cond %in% 2:3) - 0.05 * (d$cond == 4) + 0.15 * e + rnorm(N)
  lat_a <- 0.80 * (d$cond == 4) - 0.20 * g + rnorm(N)
  for (i in 1:3) d[[paste0("eid_", i)]]          <- item(e, 5.2, 1.2, 7, 0.45)
  for (i in 1:3) d[[paste0("guilt_exp_", i)]]    <- item(lat_g, 1.9, 0.9, 5, 0.40)
  for (i in 1:3) d[[paste0("pride_exp_", i)]]    <- item(-0.5 * g + rnorm(N), 2.6, 0.8, 5, 0.45)
  for (i in 1:5) d[[paste0("repair_motiv_", i)]] <- item(lat_m, 4.3, 1.1, 7, 0.75)
  d$repair_motiv_1 <- 8 - d$repair_motiv_1   # items 1 and 3 are worded in the opposite direction
  d$repair_motiv_3 <- 8 - d$repair_motiv_3
  for (i in 1:2) d[[paste0("antmood_exp_", i)]]  <- item(lat_a, 5.8, 1.4, 9, 0.5)
  d$gender <- sample(c("man", "woman", "other"), N, TRUE, c(.48, .48, .04))
  d$age    <- round(pmin(80, pmax(18, rnorm(N, 40, 13))))
  d$edu    <- sample(1:6, N, TRUE, c(.02, .15, .22, .10, .33, .18))
  d$pol    <- item(e, 4.2, 0.6, 7, 1.5)
  d$bot_check <- sample(c("leg", "His leg", "legs", "arm", ""), N, TRUE, c(.75, .15, .06, .03, .01))
  d$feedback_perception <- ifelse(g == 1, item(rnorm(N), 2.2, 1, 7, 0), NA)   # NA = the N/A option
} else {
  d <- read.csv(file.path(here, data_file))
}

# Exclusions: incomplete responses, then second responses from the same Prolific ID
n_raw <- nrow(d)
needed <- c("cond", grep("^(eid|guilt_exp|pride_exp|repair_motiv|antmood_exp)_", names(d), value = TRUE),
            "gender", "age", "edu", "pol")
d <- d[complete.cases(d[, needed]), ]
n_complete <- nrow(d)
d <- d[order(d$id), ]                     # LimeSurvey response ID, in order of arrival
d <- d[!duplicated(d$prolific_id), ]     # keeps the first response per Prolific ID
d$condition <- factor(cond_labels[d$cond], levels = cond_labels)
d$bot_pass  <- grepl("\\blegs?\\b", d$bot_check, ignore.case = TRUE)   # passed if the answer names the leg

kable(data.frame(Condition = cond_labels,
                 n = as.vector(table(d$condition)),
                 `Women (%)` = round(100 * tapply(d$gender == "woman", d$condition, mean)),
                 `Age, M (SD)` = tapply(d$age, d$condition, function(x) sprintf("%.1f (%.1f)", mean(x), sd(x))),
                 `Bot check passed (%)` = round(100 * tapply(d$bot_pass, d$condition, mean)),
                 check.names = FALSE, row.names = NULL),
      caption = "Table 1. Participants by condition")
```

</details>

| Condition            |   n | Women (%) | Age, M (SD) | Bot check passed (%) |
|:---------------------|----:|----------:|:------------|---------------------:|
| Control              | 259 |        46 | 40.7 (11.6) |                   97 |
| Guilt induction only | 269 |        43 | 39.8 (11.6) |                   98 |
| Neutral promise      | 214 |        48 | 41.5 (12.5) |                   94 |
| Relief promise       | 258 |        43 | 40.3 (12.9) |                   95 |

Table 1. Participants by condition

The data held 1000 responses. We excluded 0 incomplete responses and 0
second responses from the same Prolific ID, which left 1000 participants
(Table 1). Of these, 963 passed the bot check.

# Measures and reliability

Each score is the mean of its items. The first and third mood repair
motivation items are reverse scored. Environmental self-identity (EID)
was rated from 1 to 7, experienced guilt from 1 to 5, mood repair
motivation from 1 to 7, anticipated mood from 1 to 9, and feedback
perception from 1 (*extremely bad*) to 7 (*extremely good*).

<details class="code-fold">
<summary>Show the code</summary>

``` r
d$repair_motiv_1 <- 8 - d$repair_motiv_1   # reverse scored
d$repair_motiv_3 <- 8 - d$repair_motiv_3
items <- list(eid          = paste0("eid_", 1:3),
              guilt_exp    = paste0("guilt_exp_", 1:3),
              repair_motiv = paste0("repair_motiv_", 1:5),
              antmood_exp  = paste0("antmood_exp_", 1:2))
for (s in names(items)) d[[s]] <- rowMeans(d[, items[[s]]])

alpha <- function(x) { k <- ncol(x); k / (k - 1) * (1 - sum(apply(x, 2, var)) / var(rowSums(x))) }
kable(data.frame(Scale = c("Environmental self-identity", "Experienced guilt", "Mood repair motivation", "Anticipated mood"),
                 Items = lengths(items), alpha = sapply(items, function(i) alpha(d[, i])), row.names = NULL),
      digits = 2, col.names = c("Scale", "Items", "Cronbach's alpha"), caption = "Table 2. Reliability")
```

</details>

| Scale                       | Items | Cronbach’s alpha |
|:----------------------------|------:|-----------------:|
| Environmental self-identity |     3 |             0.93 |
| Experienced guilt           |     3 |             0.90 |
| Mood repair motivation      |     5 |             0.91 |
| Anticipated mood            |     2 |             0.92 |

Table 2. Reliability

# Descriptive statistics

<details class="code-fold">
<summary>Show the code</summary>

``` r
m_sd <- function(x) if (all(is.na(x))) "N/A" else sprintf("%.2f (%.2f)", mean(x, na.rm = TRUE), sd(x, na.rm = TRUE))
vars <- c(eid = "EID", guilt_exp = "Experienced guilt", repair_motiv = "Mood repair motivation",
          antmood_exp = "Anticipated mood", feedback_perception = "Feedback perception")
desc <- sapply(names(vars), function(v) tapply(d[[v]], d$condition, m_sd))
kable(data.frame(Condition = cond_labels, desc, row.names = NULL, check.names = FALSE),
      col.names = c("Condition", vars), caption = "Table 3. Mean (SD) by condition")
```

</details>

| Condition | EID | Experienced guilt | Mood repair motivation | Anticipated mood | Feedback perception |
|:---|:---|:---|:---|:---|:---|
| Control | 5.07 (1.20) | 1.40 (0.49) | 4.21 (1.15) | 5.85 (1.44) | N/A |
| Guilt induction only | 5.10 (1.07) | 2.52 (0.71) | 4.68 (1.15) | 5.60 (1.37) | 2.27 (0.92) |
| Neutral promise | 5.20 (1.16) | 2.38 (0.83) | 4.66 (1.09) | 5.50 (1.40) | 2.29 (0.97) |
| Relief promise | 5.22 (1.12) | 2.47 (0.79) | 4.15 (1.16) | 6.71 (1.47) | 2.26 (0.98) |

Table 3. Mean (SD) by condition

# Analysis strategy

**Models.** Each manipulation check, each of H1 to H3, and each
exploratory analysis compared two conditions with an ordinary least
squares regression of the outcome on a variable coded 1 for the
manipulated condition and 0 for the comparison condition. The models of
H1 to H3 and E1 included environmental self-identity, gender, age,
education and political orientation as covariates. H4 used all
participants and regressed experienced guilt on the guilt induction
(coded 1 for the three conditions with the guilt induction and 0 for
control), z-scored EID and their interaction, without covariates.

**Effect sizes.** Each outcome was divided by its standard deviation
pooled within the four conditions. Every coefficient and its 95%
confidence interval (CI) is therefore a Cohen’s *d*. In H4, *b* is the
change in the effect of the guilt induction, in *d*, per SD of EID.

**Decision rules.** Each test was judged by the position of its 95% CI
relative to zero and to the smallest effect size of interest (SESOI),
*d* = 0.30 for MC1 to MC3 and H1 to H3 and *b* = 0.22 for H4. The CIs
were not corrected for multiple tests. Each of H1 to H3 was interpreted
only if its manipulation check was supported (MC1 for H1, MC2 for H2,
MC3 for H3). The exploratory analyses report the estimate and its CI
without a decision.

| Prediction | Supported | Not supported | Inconclusive |
|----|----|----|----|
| raises (MC1, MC2, H1, H4) | whole CI above 0 and upper limit above SESOI | whole CI below SESOI | otherwise |
| lowers (H2) | whole CI below 0 and lower limit below −SESOI | whole CI above −SESOI | otherwise |
| does not raise (MC3) | whole CI below SESOI | whole CI above SESOI | otherwise |
| does not lower (H3) | whole CI above −SESOI | whole CI below −SESOI | otherwise |

<details class="code-fold">
<summary>Show the code</summary>

``` r
# Divide each outcome by its pooled within-group SD (the residual SD of outcome ~ condition)
for (v in c("guilt_exp", "antmood_exp", "repair_motiv"))
  d[[paste0(v, "_d")]] <- d[[v]] / sigma(lm(d[[v]] ~ d$condition))
d$eid_z   <- as.numeric(scale(d$eid))
d$gender  <- relevel(factor(d$gender), ref = "man")
d$guilt   <- as.numeric(d$cond >= 2)   # guilt induction (conditions 2 to 4)
d$relief  <- as.numeric(d$cond == 4)
d$neutral <- as.numeric(d$cond == 3)

# One two-condition model: estimate and 95% CI of the condition term
covs <- "+ eid + gender + age + edu + pol"
fit <- function(y, x, a, b, cov = FALSE, data = d) {
  m <- lm(as.formula(paste(y, "~", x, if (cov) covs)), data = subset(data, cond %in% c(a, b)))
  c(d = coef(m)[[x]], lo = confint(m)[x, 1], hi = confint(m)[x, 2])
}

# Decision rules. "lowers" and "does not lower" are mirrored to "raises" and "does not raise".
decide <- function(pred, lo, hi, s) {
  if (pred %in% c("lowers", "does not lower")) { t <- -hi; hi <- -lo; lo <- t }
  if (pred %in% c("does not raise", "does not lower"))
    return(if (hi < s) "supported" else if (lo > s) "not supported" else "inconclusive")
  if (lo > 0 & hi > s) "supported" else if (hi < s) "not supported" else "inconclusive"
}

# The six two-condition tests (conditions: 1 control, 2 guilt induction only, 3 neutral, 4 relief)
tests <- data.frame(
  Test       = c("MC1", "MC2", "MC3", "H1", "H2", "H3"),
  Outcome    = c("guilt_exp_d", "antmood_exp_d", "antmood_exp_d", rep("repair_motiv_d", 3)),
  Term       = c("guilt", "relief", "neutral", "guilt", "relief", "neutral"),
  a          = c(2, 4, 3, 2, 4, 3), b = c(1, 2, 2, 1, 2, 2),
  Covariates = c(FALSE, FALSE, FALSE, TRUE, TRUE, TRUE),
  Prediction = c("raises", "raises", "does not raise", "raises", "lowers", "does not lower"))

run <- function(data = d, cov = tests$Covariates) {
  est <- t(mapply(function(y, x, a, b, cv) fit(y, x, a, b, cv, data),
                  tests$Outcome, tests$Term, tests$a, tests$b, cov))
  out <- data.frame(Test = tests$Test, Prediction = tests$Prediction, est, row.names = NULL)
  out$Decision <- mapply(decide, out$Prediction, out$lo, out$hi, sesoi)
  out
}
show <- function(x) {   # estimate and CI as text for the tables
  x$d <- f2(x$d); x$lo <- sprintf("[%s, %s]", f2(x$lo), f2(as.numeric(x$hi)))
  names(x)[names(x) == "lo"] <- "95% CI"
  x[, names(x) != "hi"]
}

main <- run()
main$Interpreted <- c("", "", "", ifelse(main$Decision[1:3] == "supported", "yes", "no"))

# H4: all participants, unadjusted
m_h4 <- lm(guilt_exp_d ~ guilt * eid_z, data = d)
h4 <- data.frame(Test = "H4", Prediction = "raises", d = coef(m_h4)[["guilt:eid_z"]],
                 lo = confint(m_h4)["guilt:eid_z", 1], hi = confint(m_h4)["guilt:eid_z", 2])
h4$Decision <- decide("raises", h4$lo, h4$hi, sesoi_h4)

# Sensitivity: S1 without bot-check failures, S2 without covariates
s1 <- run(data = subset(d, bot_pass))[4:6, ]
s2 <- run(cov = rep(FALSE, 6))[4:6, ]
sens <- rbind(cbind(Analysis = "S1", s1), cbind(Analysis = "S2", s2))
sens$`Same as main` <- ifelse(sens$Decision == rep(main$Decision[4:6], 2), "yes", "no")

# Exploratory: relief promise vs. neutral promise
expl <- rbind(E1 = fit("repair_motiv_d", "relief", 4, 3, cov = TRUE),
              E2 = fit("antmood_exp_d",  "relief", 4, 3))

r <- function(t) main[main$Test == t, ]   # one row of the main results
```

</details>

# Manipulation checks

<details class="code-fold">
<summary>Show the code</summary>

``` r
kable(show(main[1:3, c("Test", "Prediction", "d", "lo", "hi", "Decision")]), row.names = FALSE,
      caption = "Table 4. Manipulation checks (Cohen's d, unadjusted models)")
```

</details>

| Test | Prediction     | d     | 95% CI          | Decision  |
|:-----|:---------------|:------|:----------------|:----------|
| MC1  | raises         | 1.57  | \[1.42, 1.71\]  | supported |
| MC2  | raises         | 0.78  | \[0.61, 0.95\]  | supported |
| MC3  | does not raise | -0.07 | \[-0.24, 0.11\] | supported |

Table 4. Manipulation checks (Cohen’s d, unadjusted models)

**MC1.** Compared with control, the guilt induction changed experienced
guilt by *d* = 1.57, 95% CI \[1.42, 1.71\]. MC1 was supported.

**MC2.** After the guilt induction, the relief promise changed
anticipated mood by *d* = 0.78, 95% CI \[0.61, 0.95\]. MC2 was
supported.

**MC3.** After the guilt induction, the neutral promise changed
anticipated mood by *d* = -0.07, 95% CI \[-0.24, 0.11\]. MC3 was
supported.

**Feedback perception.** Feedback perception was a descriptive
manipulation check of the feedback. In the three conditions with the
guilt induction, participants rated the carbon footprint of the company
at *M* = 2.27, *SD* = 0.95, on the scale from 1 (*extremely bad*) to 7
(*extremely good*) (Table 3).

# Hypotheses

<details class="code-fold">
<summary>Show the code</summary>

``` r
kable(show(main[4:6, ]), row.names = FALSE,
      caption = "Table 5. H1 to H3 (Cohen's d, models with covariates). Interpreted = its manipulation check was supported")
```

</details>

| Test | Prediction     | d     | 95% CI           | Decision  | Interpreted |
|:-----|:---------------|:------|:-----------------|:----------|:------------|
| H1   | raises         | 0.40  | \[0.23, 0.57\]   | supported | yes         |
| H2   | lowers         | -0.48 | \[-0.65, -0.31\] | supported | yes         |
| H3   | does not lower | -0.01 | \[-0.19, 0.17\]  | supported | yes         |

Table 5. H1 to H3 (Cohen’s d, models with covariates). Interpreted = its
manipulation check was supported

**H1.** Compared with control, the guilt induction changed mood repair
motivation by *d* = 0.40, 95% CI \[0.23, 0.57\]. H1 was supported.

**H2.** After the guilt induction, the relief promise changed mood
repair motivation by *d* = -0.48, 95% CI \[-0.65, -0.31\]. H2 was
supported.

**H3.** After the guilt induction, the neutral promise changed mood
repair motivation by *d* = -0.01, 95% CI \[-0.19, 0.17\]. H3 was
supported.

<details class="code-fold">
<summary>Show the code</summary>

``` r
kable(show(h4), row.names = FALSE, col.names = c("Test", "Prediction", "b", "95% CI", "Decision"),
      caption = "Table 6. H4, interaction of the guilt induction with EID (b, unadjusted model)")
```

</details>

| Test | Prediction | b    | 95% CI         | Decision  |
|:-----|:-----------|:-----|:---------------|:----------|
| H4   | raises     | 0.37 | \[0.24, 0.50\] | supported |

Table 6. H4, interaction of the guilt induction with EID (b, unadjusted
model)

**H4.** Per SD of environmental self-identity, the effect of the guilt
induction on experienced guilt changed by *b* = 0.37, 95% CI \[0.24,
0.50\]. H4 was supported.

# Sensitivity analyses

S1 repeated H1 to H3 in the 963 participants who passed the bot check.
S2 repeated H1 to H3 in all participants without covariates. Both used
the same pooled within-group SD as the main models.

<details class="code-fold">
<summary>Show the code</summary>

``` r
kable(show(sens), row.names = FALSE,
      caption = "Table 7. Sensitivity analyses of H1 to H3 (Cohen's d)")
```

</details>

| Analysis | Test | Prediction     | d     | 95% CI           | Decision  | Same as main |
|:---------|:-----|:---------------|:------|:-----------------|:----------|:-------------|
| S1       | H1   | raises         | 0.40  | \[0.23, 0.58\]   | supported | yes          |
| S1       | H2   | lowers         | -0.47 | \[-0.65, -0.29\] | supported | yes          |
| S1       | H3   | does not lower | -0.04 | \[-0.22, 0.14\]  | supported | yes          |
| S2       | H1   | raises         | 0.41  | \[0.23, 0.58\]   | supported | yes          |
| S2       | H2   | lowers         | -0.46 | \[-0.64, -0.29\] | supported | yes          |
| S2       | H3   | does not lower | -0.02 | \[-0.19, 0.16\]  | supported | yes          |

Table 7. Sensitivity analyses of H1 to H3 (Cohen’s d)

S1 reached the same decision as the main analysis for 3 of 3 hypotheses,
and S2 for 3 of 3.

# Exploratory analyses

E1 and E2 compared the relief promise with the neutral promise, which
holds the promise of pictures constant. They report the estimate and its
CI without a decision.

<details class="code-fold">
<summary>Show the code</summary>

``` r
kable(data.frame(Analysis = rownames(expl),
                 Outcome = c("mood repair motivation (with covariates)", "anticipated mood"),
                 d = f2(expl[, "d"]),
                 `95% CI` = sprintf("[%s, %s]", f2(expl[, "lo"]), f2(expl[, "hi"])), check.names = FALSE),
      row.names = FALSE, caption = "Table 8. Exploratory analyses, relief promise vs. neutral promise (Cohen's d)")
```

</details>

| Analysis | Outcome                                  | d     | 95% CI           |
|:---------|:-----------------------------------------|:------|:-----------------|
| E1       | mood repair motivation (with covariates) | -0.46 | \[-0.64, -0.28\] |
| E2       | anticipated mood                         | 0.85  | \[0.66, 1.03\]   |

Table 8. Exploratory analyses, relief promise vs. neutral promise
(Cohen’s d)

**E1.** Compared with the neutral promise, the relief promise changed
mood repair motivation by *d* = -0.46, 95% CI \[-0.64, -0.28\].

**E2.** Compared with the neutral promise, the relief promise changed
anticipated mood by *d* = 0.85, 95% CI \[0.66, 1.03\].

# Saved results

<details class="code-fold">
<summary>Show the code</summary>

``` r
write.csv(rbind(main[, 1:6], h4), file.path(here, "study1_results.csv"), row.names = FALSE)   # H4: column d holds b
write.csv(sens, file.path(here, "study1_results_sensitivity.csv"), row.names = FALSE)
write.csv(data.frame(Analysis = rownames(expl), expl), file.path(here, "study1_results_exploratory.csv"), row.names = FALSE)
```

</details>

The results are saved in `study1_results.csv`,
`study1_results_sensitivity.csv` and `study1_results_exploratory.csv` in
the folder of this report.

# Software

<details class="code-fold">
<summary>Show the code</summary>

``` r
sessionInfo()
```

</details>

    R version 4.5.2 (2025-10-31)
    Platform: aarch64-apple-darwin20
    Running under: macOS Sequoia 15.3.2

    Matrix products: default
    BLAS:   /System/Library/Frameworks/Accelerate.framework/Versions/A/Frameworks/vecLib.framework/Versions/A/libBLAS.dylib 
    LAPACK: /Library/Frameworks/R.framework/Versions/4.5-arm64/Resources/lib/libRlapack.dylib;  LAPACK version 3.12.1

    locale:
    [1] C

    time zone: Europe/Prague
    tzcode source: internal

    attached base packages:
    [1] stats     graphics  grDevices utils     datasets  methods   base     

    other attached packages:
    [1] knitr_1.51

    loaded via a namespace (and not attached):
     [1] compiler_4.5.2  fastmap_1.2.0   cli_3.6.6       tools_4.5.2    
     [5] htmltools_0.5.9 otel_0.2.0      yaml_2.3.12     rmarkdown_2.30 
     [9] jsonlite_2.0.0  xfun_0.56       digest_0.6.39   rlang_1.2.0    
    [13] evaluate_1.0.5 
