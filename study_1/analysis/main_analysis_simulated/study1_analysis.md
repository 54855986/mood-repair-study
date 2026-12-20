# Analysis


**Contents**

1.  [Purpose](#purpose)
2.  [Participants and exclusions](#participants-and-exclusions)
3.  [Measures and reliability](#measures-and-reliability)
4.  [Descriptive statistics](#descriptive-statistics)
5.  [Analysis strategy](#analysis-strategy)
6.  [Manipulation checks](#manipulation-checks)
7.  [Hypotheses](#hypotheses)
8.  [Sensitivity analyses](#sensitivity-analyses)
9.  [Exploratory analyses](#exploratory-analyses)
10. [Saved results](#saved-results)
11. [Software](#software)
12. [References](#references)

# Purpose

This report contains the complete analysis. It tests three manipulation
checks (MC1 to MC3) and three hypotheses (H1 to H3), and it runs two
sensitivity analyses (S1 and S2) and three exploratory analyses (E1 to
E3). Table 1 of the manuscript lists every test with its decision rule.
The sample size is justified in the power report
([`study1_power.md`](../power_analysis/study1_power.md)).

<details class="code-fold">
<summary>Show the code</summary>

``` r
invisible(Sys.setlocale("LC_CTYPE", "en_US.UTF-8"))   # prints Greek letters such as beta correctly
library(knitr)
library(ggplot2)
data_file   <- NA      # name of the data file in this folder, e.g. "study1_data.csv". NA = simulated data
survey_year <- 2026    # year of data collection, for age from the year of birth (import step)
sesoi       <- 0.30    # SESOI of MC1 to MC3 and H1 to H3 (d)
set.seed(2026)
cond_labels <- c("Neutral control", "Guilt only", "Guilt and Neutral promise", "Guilt and Relief promise")

# Figures: one colour per condition and a plain theme with black text
pal <- c("Neutral control" = "#6B4226", "Guilt only" = "#B7472A",
         "Guilt and Neutral promise" = "#D4A017", "Guilt and Relief promise" = "#708238")
# APA 7 style: sans-serif text in black, axis lines, no grid, no background, legend above the plot
theme_set(theme_classic(base_size = 13, base_family = "sans") +
            theme(text = element_text(colour = "black"), axis.text = element_text(colour = "black", size = 11),
                  axis.line = element_line(colour = "black"), axis.ticks = element_line(colour = "black"),
                  strip.background = element_blank(), strip.text = element_text(colour = "black", size = 12),
                  legend.position = "top", legend.title = element_blank(),
                  panel.spacing = unit(1.5, "lines"), plot.margin = margin(12, 16, 8, 8)))

# Folder of this report: files are read from and written to it,
# whether the report is rendered or its chunks are run in the console
here <- if (isTRUE(getOption("knitr.in.progress"))) getwd() else
  dirname(rstudioapi::getSourceEditorContext()$path)

# Text helpers for the results sentences
f2  <- function(x) sprintf("%.2f", x)
apa <- function(est, lo, hi, sym = "*d*") sprintf("%s = %s, 95%% CI [%s, %s]", sym, f2(est), f2(lo), f2(hi))
```

</details>

**Simulated data.** This report runs on simulated data. The numbers only
show that the code works and how the results will be reported. They are
not findings. To analyse the real data, set data_file in the first code
chunk and render again.

# Participants and exclusions

We excluded incomplete responses and second responses from the same
Prolific ID. A response counted as incomplete if it had a missing value
on the condition, on any item of environmental self-identity,
experienced guilt, experienced pride, mood repair motivation or
anticipated mood, or on gender, age, education or political orientation.
A participant passed the bot check if the answer named the leg (the word
leg or legs, in any capitals). Participants who failed the bot check
stayed in the sample. Only the sensitivity analysis S1 leaves them out.

The code below is the preparation step. The preparation step reads the
data, excludes the incomplete responses and the second responses, and
then deletes the Prolific ID. The analyses therefore run on data without
the Prolific ID. With real data, the preparation step starts with the
import step. The import step reads the LimeSurvey export and gives each
column the name and the coding that this report uses. The codebook
(`codebook.md` in the supplementary materials) describes the export and
lists every column.

<details class="code-fold">
<summary>Show the code</summary>

``` r
# Import step: reads the LimeSurvey export and returns the columns that this report uses
read_export <- function(file) {
  raw <- read.csv(file, check.names = FALSE, fileEncoding = "UTF-8-BOM",
                  colClasses = c(Q1 = "character", Q2 = "character", Q3 = "character", Q4 = "character"))
  # LimeSurvey writes subquestions as Q9[EID1]. Rename them to Q9_EID1, as in the codebook.
  names(raw) <- gsub("\\[(.*)\\]$", "_\\1", names(raw))
  used <- c("id", "cond1", "Q1", "Q2", "Q3", "Q4", "Q5", "Q8", paste0("Q9_EID", 1:3),
            paste0(rep(c("Q16_", "Q17_"), each = 6), c("G1", "G2", "G3", "P1", "P2", "P3")),
            paste0("MoodRepair_", 1:5), paste0("AMC_", 1:2), "Q26")
  missing <- setdiff(used, names(raw))
  if (length(missing) > 0) stop("The export has no column ", paste(missing, collapse = ", "))
  num <- function(x) suppressWarnings(as.numeric(x))   # answer codes as numbers. Empty = NA

  x <- data.frame(id = raw$id, prolific_id = trimws(raw$Q1), cond = num(raw$cond1))
  for (i in 1:3) x[[paste0("eid_", i)]] <- num(raw[[paste0("Q9_EID", i)]])
  # Guilt and pride: the Neutral control condition (cond 1) answered Q17, the three guilt conditions answered Q16
  for (i in 1:3) x[[paste0("guilt_exp_", i)]] <- num(ifelse(x$cond == 1, raw[[paste0("Q17_G", i)]], raw[[paste0("Q16_G", i)]]))
  for (i in 1:3) x[[paste0("pride_exp_", i)]] <- num(ifelse(x$cond == 1, raw[[paste0("Q17_P", i)]], raw[[paste0("Q16_P", i)]]))
  for (i in 1:5) x[[paste0("repair_motiv_", i)]] <- num(raw[[paste0("MoodRepair_", i)]])   # as answered. Items 1 and 3 are reversed under Measures
  for (i in 1:2) x[[paste0("antmood_exp_", i)]]  <- num(raw[[paste0("AMC_", i)]])
  x$gender <- unname(c("1" = "man", "2" = "woman", "-oth-" = "other")[raw$Q2])   # -oth- = the option Other
  x$age    <- survey_year - (2009 - num(sub("AO", "", raw$Q4)))   # year of birth: AO01 = 2008, AO02 = 2007, ... AO82 = 1927
  x$edu    <- num(raw$Q8)   # 1 to 6
  x$pol    <- num(raw$Q5)   # 1 = extremely conservative, 7 = extremely liberal
  x$bot_check <- raw$Q3
  x$feedback_perception <- ifelse(num(raw$Q26) == 9999, NA, num(raw$Q26))   # 9999 = the N/A option
  if (all(is.na(x$eid_1))) stop("The ratings are not numbers. Export the responses as answer codes, not as answer texts.")
  x
}

if (is.na(data_file)) {
  # Simulated data with the columns that the import step returns (codes 1 to 4 = the four conditions)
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
  d <- read_export(file.path(here, data_file))
}

# Exclusions: incomplete responses, then second responses from the same Prolific ID
n_raw <- nrow(d)
needed <- c("cond", grep("^(eid|guilt_exp|pride_exp|repair_motiv|antmood_exp)_", names(d), value = TRUE),
            "gender", "age", "edu", "pol")
d <- d[complete.cases(d[, needed]), ]
n_complete <- nrow(d)
d <- d[order(d$id), ]                     # LimeSurvey response ID, in order of arrival
d <- d[!duplicated(d$prolific_id), ]     # keeps the first response per Prolific ID
d$prolific_id <- NULL                     # deletes the Prolific ID. The analyses below run without it
d$condition <- factor(cond_labels[d$cond], levels = cond_labels)
d$bot_pass  <- grepl("\\blegs?\\b", d$bot_check, ignore.case = TRUE)   # passed if the answer names the leg
```

</details>

The data held 1000 responses. We excluded 0 incomplete responses and 0
second responses from the same Prolific ID, which left 1000 participants
(Table 1). Of these, 963 passed the bot check.

**Table 1**

*Participants by Condition*

| Condition                 |   n | Women (%) | Age, M (SD) | Bot check passed (%) |
|:--------------------------|----:|----------:|:------------|---------------------:|
| Neutral control           | 259 |        46 | 40.7 (11.6) |                   97 |
| Guilt only                | 269 |        43 | 39.8 (11.6) |                   98 |
| Guilt and Neutral promise | 214 |        48 | 41.5 (12.5) |                   94 |
| Guilt and Relief promise  | 258 |        43 | 40.3 (12.9) |                   95 |

# Measures and reliability

Each score is the mean of its items. The first and third mood repair
motivation items are reverse scored. Environmental self-identity (EID)
was rated from 1 to 7, experienced guilt from 1 to 5, mood repair
motivation from 1 to 7, anticipated mood from 1 to 9, and feedback
perception from 1 (*extremely bad*) to 7 (*extremely good*). Feedback
perception is a single item with an N/A option, and an N/A answer counts
as a missing value. Table 2 shows the reliability of each scale.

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

alpha <- function(x) { k <- ncol(x); k / (k - 1) * (1 - sum(apply(x, 2, var)) / var(rowSums(x))) }   # Cronbach's alpha
```

</details>

**Table 2**

*Reliability of the Scales*

| Scale                       | Items | Cronbach’s alpha |
|:----------------------------|------:|-----------------:|
| Environmental self-identity |     3 |             0.93 |
| Experienced guilt           |     3 |             0.90 |
| Mood repair motivation      |     5 |             0.91 |
| Anticipated mood            |     2 |             0.92 |

# Descriptive statistics

Table 3 shows the mean and SD of each measure by condition. Figure 1
shows the means of the three outcomes with their 95% confidence
intervals (CIs).

**Table 3**

*Mean (SD) of Each Measure by Condition*

| Condition | EID | Experienced guilt | Mood repair motivation | Anticipated mood | Feedback perception |
|:---|:---|:---|:---|:---|:---|
| Neutral control | 5.07 (1.20) | 1.40 (0.49) | 4.21 (1.15) | 5.85 (1.44) | N/A |
| Guilt only | 5.10 (1.07) | 2.52 (0.71) | 4.68 (1.15) | 5.60 (1.37) | 2.27 (0.92) |
| Guilt and Neutral promise | 5.20 (1.16) | 2.38 (0.83) | 4.66 (1.09) | 5.50 (1.40) | 2.29 (0.97) |
| Guilt and Relief promise | 5.22 (1.12) | 2.47 (0.79) | 4.15 (1.16) | 6.71 (1.47) | 2.26 (0.98) |

*Note.* EID = environmental self-identity.

**Figure 1**

*Mean of Each Outcome by Condition*

![](study1_analysis_files/figure-commonmark/means-plot-1.png)

*Note.* Error bars = 95% CI.

# Analysis strategy

**Groups of tests.** The manipulation checks (MC1 to MC3) tested whether
each manipulation changed the variable that it was meant to change. MC1
tested the effect of the guilt manipulation on experienced guilt, MC2
the effect of the relief promise on anticipated mood, and MC3 the effect
of the neutral promise on anticipated mood. The hypotheses (H1 to H3)
tested the effects of the same manipulations on mood repair motivation.
Each hypothesis had its own manipulation check, MC1 for H1, MC2 for H2,
and MC3 for H3. The sensitivity analyses (S1 and S2) tested whether the
decisions on H1 to H3 depended on the participants who failed the bot
check or on the covariates. The exploratory analyses (E1 to E3)
estimated three further effects without a decision. E1 and E2 compared
the Guilt and Relief promise condition with the Guilt and Neutral
promise condition. E3 estimated whether EID strengthened the effect of
the guilt manipulation on experienced guilt.

**Models.** Each manipulation check, each of H1 to H3, and each of E1
and E2 compared two conditions with an ordinary least squares
regression. The regression predicted the outcome from a condition
variable coded 1 for the manipulated condition and 0 for the comparison
condition. Table 4 names the two conditions of each manipulation check
and each hypothesis. The models of H1 to H3 and E1 included five
covariates. EID, age in years, education (six ordered levels coded 1 to
6), and political orientation (1 = *extremely conservative*, 7 =
*extremely liberal*) entered as numeric variables. Gender entered as two
dummy variables, woman and other, with man as the reference category. E3
used all participants. It regressed experienced guilt on the guilt
manipulation (1 = the three conditions with the guilt manipulation, 0 =
the Neutral control condition), z-scored EID, and their interaction,
without covariates.

**Effect sizes.** Each outcome was divided by its standard deviation
(SD) pooled within the four conditions. Every condition variable stayed
coded 0 and 1, so the coefficient of each condition variable and its 95%
CI is a Cohen’s *d*. In E3, EID was z-scored across all participants.
The interaction coefficient β is therefore the change in the Cohen’s *d*
of the guilt manipulation per SD of EID.

**Decision rules.** We drew each conclusion from the 95% CI of the
effect. Our approach combined an ordinary significance test with a
one-sided equivalence (inferiority) test against the smallest effect
size of interest (SESOI) of *d* = 0.30 (Lakens et al., 2018). The
significance test asked whether the effect differed from zero in the
predicted direction, and the inferiority test asked whether the effect
was smaller than the SESOI. The two tests together allowed three
results, supported, not supported, and inconclusive. Table 4 gives the
rules for these results for each manipulation check and each hypothesis.
Because both one-sided tests used the 95% CI, each one-sided test had an
alpha level of .025, uncorrected for multiple tests. Each of H1 to H3
was interpreted only if its manipulation check was supported, because
the test of each hypothesis assumes that its manipulation had the
predicted effect on experienced guilt or anticipated mood.

**Table 4**

*Tests and Decision Rules*

| Test | Prediction | Comparison | Supported if | Not supported if |
|----|----|----|----|----|
| MC1 | The guilt manipulation raises experienced guilt. | Guilt only vs. Neutral control | whole CI above 0 | whole CI below SESOI |
| MC2 | After the guilt manipulation, the relief promise raises anticipated mood. | Guilt and Relief promise vs. Guilt only | whole CI above 0 | whole CI below SESOI |
| MC3 | After the guilt manipulation, the neutral promise does not raise anticipated mood. | Guilt and Neutral promise vs. Guilt only | whole CI below SESOI | whole CI above SESOI |
| H1 | The guilt manipulation raises mood repair motivation. | Guilt only vs. Neutral control | whole CI above 0 | whole CI below SESOI |
| H2 | After the guilt manipulation, the relief promise lowers mood repair motivation. | Guilt and Relief promise vs. Guilt only | whole CI below 0 | whole CI above -SESOI |
| H3 | After the guilt manipulation, the neutral promise does not lower mood repair motivation. | Guilt and Neutral promise vs. Guilt only | whole CI above -SESOI | whole CI below -SESOI |

*Note.* CI = 95% confidence interval. SESOI = smallest effect size of
interest, *d* = 0.30.

A CI that meets neither rule is inconclusive. For MC1, MC2, H1, and H2,
a CI that lies wholly between zero and the SESOI (for H2, between -SESOI
and zero) meets both rules. Such a CI shows an effect smaller than the
SESOI, so the test is not supported.

<details class="code-fold">
<summary>Show the code</summary>

``` r
# Divide each outcome by its pooled within-group SD (the residual SD of outcome ~ condition)
for (v in c("guilt_exp", "antmood_exp", "repair_motiv"))
  d[[paste0(v, "_d")]] <- d[[v]] / sigma(lm(d[[v]] ~ d$condition))
d$eid_z   <- as.numeric(scale(d$eid))
d$gender  <- relevel(factor(d$gender), ref = "man")   # two dummy variables, woman and other
d$guilt   <- as.numeric(d$cond >= 2)   # guilt manipulation (conditions 2 to 4)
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
  if (hi < s) "not supported" else if (lo > 0) "supported" else "inconclusive"   # a CI between 0 and the SESOI is "not supported"
}

# The six two-condition tests (conditions: 1 Neutral control, 2 Guilt only, 3 Guilt and Neutral promise, 4 Guilt and Relief promise)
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

# Sensitivity: S1 without bot-check failures, S2 without covariates
s1 <- run(data = subset(d, bot_pass))[4:6, ]
s2 <- run(cov = rep(FALSE, 6))[4:6, ]
sens <- rbind(cbind(Analysis = "S1", s1), cbind(Analysis = "S2", s2))
sens$`Same as main` <- ifelse(sens$Decision == rep(main$Decision[4:6], 2), "yes", "no")

# Exploratory: E1 and E2 = Guilt and Relief promise vs. Guilt and Neutral promise
expl <- rbind(E1 = fit("repair_motiv_d", "relief", 4, 3, cov = TRUE),
              E2 = fit("antmood_exp_d",  "relief", 4, 3))
# E3: all participants, unadjusted. Interaction beta of the guilt manipulation (0/1) with z-scored EID
m_e3 <- lm(guilt_exp_d ~ guilt * eid_z, data = d)
expl <- rbind(expl, E3 = c(d = coef(m_e3)[["guilt:eid_z"]],
                           lo = confint(m_e3)["guilt:eid_z", 1], hi = confint(m_e3)["guilt:eid_z", 2]))

# Manipulation check of the feedback: mean rating in each of the three guilt conditions.
# Success = every mean below the scale midpoint of 4.
fp <- tapply(d$feedback_perception, d$cond, mean, na.rm = TRUE)[c("2", "3", "4")]
fp_ok <- all(fp < 4)

r <- function(t) main[main$Test == t, ]   # one row of the main results
```

</details>

# Manipulation checks

Table 5 shows the results of MC1 to MC3.

**Table 5**

*Manipulation Checks*

| Test | Prediction     | d     | 95% CI          | Decision  |
|:-----|:---------------|:------|:----------------|:----------|
| MC1  | raises         | 1.57  | \[1.42, 1.71\]  | supported |
| MC2  | raises         | 0.78  | \[0.61, 0.95\]  | supported |
| MC3  | does not raise | -0.07 | \[-0.24, 0.11\] | supported |

*Note.* Cohen’s *d* from models without covariates. CI = confidence
interval.

**MC1.** Compared with the Neutral control condition, the guilt
manipulation changed experienced guilt by *d* = 1.57, 95% CI \[1.42,
1.71\]. MC1 was supported.

**MC2.** Compared with the Guilt only condition, the relief promise
changed anticipated mood by *d* = 0.78, 95% CI \[0.61, 0.95\]. MC2 was
supported.

**MC3.** Compared with the Guilt only condition, the neutral promise
changed anticipated mood by *d* = -0.07, 95% CI \[-0.24, 0.11\]. MC3 was
supported.

**Feedback perception.** The manipulation check of the feedback counted
as successful if the mean rating of the carbon footprint was below the
scale midpoint of 4 in each of the three conditions with the guilt
manipulation. The means were 2.27 in the Guilt only condition, 2.29 in
the Guilt and Neutral promise condition, and 2.26 in the Guilt and
Relief promise condition, on the scale from 1 (*extremely bad*) to 7
(*extremely good*) (Table 3). The check was successful.

# Hypotheses

Table 6 shows the results of H1 to H3.

**Table 6**

*Hypotheses H1 to H3*

| Test | Prediction     | d     | 95% CI           | Decision  | Interpreted |
|:-----|:---------------|:------|:-----------------|:----------|:------------|
| H1   | raises         | 0.40  | \[0.23, 0.57\]   | supported | yes         |
| H2   | lowers         | -0.48 | \[-0.65, -0.31\] | supported | yes         |
| H3   | does not lower | -0.01 | \[-0.19, 0.17\]  | supported | yes         |

*Note.* Cohen’s *d* from models with covariates. CI = confidence
interval. Interpreted = yes if the manipulation check of the hypothesis
was supported.

**H1.** Compared with the Neutral control condition, the guilt
manipulation changed mood repair motivation by *d* = 0.40, 95% CI
\[0.23, 0.57\]. H1 was supported.

**H2.** Compared with the Guilt only condition, the relief promise
changed mood repair motivation by *d* = -0.48, 95% CI \[-0.65, -0.31\].
H2 was supported.

**H3.** Compared with the Guilt only condition, the neutral promise
changed mood repair motivation by *d* = -0.01, 95% CI \[-0.19, 0.17\].
H3 was supported.

Figure 2 shows the manipulation checks and H1 to H3 together.

**Figure 2**

*Manipulation Checks and Hypotheses H1 to H3*

![](study1_analysis_files/figure-commonmark/forest-1.png)

*Note.* Cohen’s *d* with 95% CI. The shaded band lies between -SESOI and
+SESOI (*d* = -0.30 and 0.30). The label at the end of each row gives
the decision.

# Sensitivity analyses

S1 repeated H1 to H3 in the 963 participants who passed the bot check.
S2 repeated H1 to H3 in all participants, in models without covariates.
Both used the same SD, pooled within the four conditions, as the main
models. Table 7 shows the results.

**Table 7**

*Sensitivity Analyses of H1 to H3*

| Analysis | Test | Prediction     | d     | 95% CI           | Decision  | Same as main |
|:---------|:-----|:---------------|:------|:-----------------|:----------|:-------------|
| S1       | H1   | raises         | 0.40  | \[0.23, 0.58\]   | supported | yes          |
| S1       | H2   | lowers         | -0.47 | \[-0.65, -0.29\] | supported | yes          |
| S1       | H3   | does not lower | -0.04 | \[-0.22, 0.14\]  | supported | yes          |
| S2       | H1   | raises         | 0.41  | \[0.23, 0.58\]   | supported | yes          |
| S2       | H2   | lowers         | -0.46 | \[-0.64, -0.29\] | supported | yes          |
| S2       | H3   | does not lower | -0.02 | \[-0.19, 0.16\]  | supported | yes          |

*Note.* Cohen’s *d*. CI = confidence interval. S1 = participants who
passed the bot check, models with covariates. S2 = all participants,
models without covariates. Same as main = the decision equals the
decision of the main analysis (Table 6).

S1 reached the same decision as the main analysis for 3 of 3 hypotheses,
and S2 for 3 of 3.

# Exploratory analyses

E1 and E2 compared the Guilt and Relief promise condition with the Guilt
and Neutral promise condition. Both conditions received a promise of
pictures, so the two conditions differ only in the kind of pictures
promised. E3 estimated, in all participants, whether environmental
self-identity strengthened the effect of the guilt manipulation on
experienced guilt. All three report the estimate and its CI without a
decision. Table 8 shows the estimates.

**Table 8**

*Exploratory Analyses*

| Analysis | Outcome | Effect size | Estimate | 95% CI |
|:---|:---|:---|:---|:---|
| E1 | mood repair motivation (with covariates) | d | -0.46 | \[-0.64, -0.28\] |
| E2 | anticipated mood | d | 0.85 | \[0.66, 1.03\] |
| E3 | experienced guilt (all participants) | β | 0.37 | \[0.24, 0.50\] |

*Note.* E1 and E2 compared the Guilt and Relief promise condition with
the Guilt and Neutral promise condition (Cohen’s *d*). E3 is the
interaction of the guilt manipulation with EID (β). CI = confidence
interval.

**E1.** Compared with the Guilt and Neutral promise condition, the
relief promise changed mood repair motivation by *d* = -0.46, 95% CI
\[-0.64, -0.28\].

**E2.** Compared with the Guilt and Neutral promise condition, the
relief promise changed anticipated mood by *d* = 0.85, 95% CI \[0.66,
1.03\].

**E3.** Per SD of environmental self-identity, the effect of the guilt
manipulation on experienced guilt changed by β = 0.37, 95% CI \[0.24,
0.50\].

Figure 3 shows the data of E3.

**Figure 3**

*Experienced Guilt by Environmental Self-Identity (E3)*

![](study1_analysis_files/figure-commonmark/e3-plot-1.png)

*Note.* Neutral control condition vs. the three conditions with the
guilt manipulation. Each point is one participant, jittered slightly so
that equal scores do not hide each other. Lines = linear fit with 95% CI
(shaded).

# Saved results

The results are saved in `study1_results.csv`,
`study1_results_sensitivity.csv` and `study1_results_exploratory.csv` in
the folder of this report.

<details class="code-fold">
<summary>Show the code</summary>

``` r
write.csv(main[, 1:6], file.path(here, "study1_results.csv"), row.names = FALSE)
write.csv(sens, file.path(here, "study1_results_sensitivity.csv"), row.names = FALSE)
write.csv(data.frame(Analysis = rownames(expl), expl), file.path(here, "study1_results_exploratory.csv"), row.names = FALSE)   # E3: column d holds beta
```

</details>

# Software

We used R version 4.5.2 (2025-10-31) with the packages knitr 1.51 and
ggplot2 4.0.3.

# References

Lakens, D., Scheel, A. M., & Isager, P. M. (2018). Equivalence testing
for psychological research: A tutorial. *Advances in Methods and
Practices in Psychological Science, 1*(2), 259–269.
https://doi.org/10.1177/2515245918770963
