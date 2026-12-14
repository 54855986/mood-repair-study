# Power analysis


**Contents**

1.  [Purpose](#purpose)
2.  [Design](#design)
3.  [Tests and decision rules](#tests-and-decision-rules)
4.  [Effect sizes](#effect-sizes)
5.  [Simulation](#simulation)
6.  [Results](#results)
7.  [Assumptions](#assumptions)
8.  [Software](#software)
9.  [References](#references)

# Purpose

This report shows how we determined the sample size. We estimated the
power of the three manipulation checks (MC1 to MC3) and the three
hypotheses (H1 to H3) by simulation. The exploratory analyses (E1 to E3)
report an estimate and its 95% confidence interval (CI) without a
decision, so they are not part of the power analysis. Power is the
probability that a test is supported when its prediction is true. Our
target was a power of at least .90 for every test. Our resources allowed
us to recruit 1,000 participants.

# Design

The design had four between-subjects conditions (Table 1). LimeSurvey
assigned each participant to one condition with probability 1/4 (simple
randomization), so the number of participants in each condition varied
around N / 4, which is 250 at N = 1,000.

**Table 1**

*The Four Conditions*

| Condition | Guilt manipulation | Promise after the guilt and pride ratings |
|----|----|----|
| Neutral control | none | none |
| Guilt only | negative carbon feedback | none |
| Guilt and Neutral promise | negative carbon feedback | neutral promise (the promise of neutral pictures) |
| Guilt and Relief promise | negative carbon feedback | relief promise (the promise of very pleasant pictures) |

# Tests and decision rules

Each manipulation check and each of H1 to H3 compared two conditions of
about 250 participants each. We drew each conclusion from the 95% CI of
the effect. Our approach combined an ordinary significance test with a
one-sided equivalence (inferiority) test against the smallest effect
size of interest (SESOI; Lakens et al., 2018). The significance test
asked whether the effect differed from zero in the predicted direction,
and the inferiority test asked whether the effect was smaller than the
SESOI. The two tests together allowed three results, supported, not
supported, and inconclusive. Table 2 gives the rules for these results
for each manipulation check and each hypothesis. Because both one-sided
tests used the 95% CI, each one-sided test had an alpha level of .025,
uncorrected for multiple tests.

**Table 2**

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

# Effect sizes

Every effect is a Cohen’s *d*, the difference between the means of the
two compared conditions divided by the standard deviation (SD) of the
outcome pooled within the four conditions. The analysis report divides
by the same SD.

No earlier study measured mood repair motivation after this guilt
manipulation, so no prior estimate existed for H1 to H3. We therefore
set a resource-based SESOI. Our resources allowed us to recruit 1,000
participants, so each test compared two conditions of about 250
participants. We set the SESOI at *d* = 0.30, a round value that two
conditions of 250 participants detect with a power of at least .90. We
simulated each predicted effect exactly at the SESOI. For MC1, the real
power is therefore higher than the simulated power, because our
reanalysis of Hurst and Sintov (2022, Study 2) found a much larger
effect of the guilt manipulation on experienced guilt, *d* = 1.30.

# Simulation

**Data.** Each simulated study assigned N participants to the four
conditions at random. It generated experienced guilt, anticipated mood,
and mood repair motivation from normal distributions with an SD of 1 in
every condition. The condition means made each predicted effect exactly
as large as the SESOI and each predicted absence of an effect exactly 0
(Table 3). The true effects were therefore +0.30 for MC1, MC2, and H1,
-0.30 for H2, and 0 for MC3 and H3.

**Table 3**

*True Condition Means in the Simulated Studies*

| Outcome | Neutral control | Guilt only | Guilt and Neutral promise | Guilt and Relief promise |
|----|----|----|----|----|
| Experienced guilt | 0 | +0.30 | +0.30 | +0.30 |
| Mood repair motivation | 0 | +0.30 | +0.30 | 0 |
| Anticipated mood | 0 | 0 | 0 | +0.30 |

*Note.* Means in SD units. The SD was 1 in every condition.

**Analysis.** Each simulated test computed the 95% CI of the difference
between the means of its two conditions, with a t test that assumes
equal SDs. It then applied its decision rule (Table 2). This CI equals
the CI of the condition coefficient in an ordinary least squares
regression without covariates. The Assumptions section lists how the
simulations differed from the real study.

<details class="code-fold">
<summary>Show the code</summary>

``` r
invisible(Sys.setlocale("LC_CTYPE", "en_US.UTF-8"))   # prints Greek letters such as beta correctly
library(knitr)
library(ggplot2)
# APA 7 style: sans-serif text in black, axis lines, no grid, no background, legend above the plot
theme_set(theme_classic(base_size = 13, base_family = "sans") +
            theme(text = element_text(colour = "black"), axis.text = element_text(colour = "black", size = 11),
                  axis.line = element_line(colour = "black"), axis.ticks = element_line(colour = "black"),
                  strip.background = element_blank(), strip.text = element_text(colour = "black", size = 12),
                  legend.position = "top", legend.title = element_blank(),
                  panel.spacing = unit(1.5, "lines"), plot.margin = margin(12, 16, 8, 8)))

# Settings
n_sims   <- 5000                            # simulated studies per setting
n_tot    <- c(800, 900, 1000, 1100, 1200)   # total N compared (chosen: 1,000)
sesoi    <- 0.30                            # SESOI of MC1 to MC3 and H1 to H3 (d)
rerun    <- FALSE                           # TRUE = simulate again (about one minute); FALSE = read the saved results

# Folder of this report: files are read from and written to it,
# whether the report is rendered or its chunks are run in the console
here <- if (isTRUE(getOption("knitr.in.progress"))) getwd() else
  dirname(rstudioapi::getSourceEditorContext()$path)

# Conditions: 1 Neutral control, 2 Guilt only, 3 Guilt and Neutral promise, 4 Guilt and Relief promise
# 95% CI of the difference "condition a minus condition b" (equal-variance t test)
ci <- function(y, cond, a, b) t.test(y[cond == a], y[cond == b], var.equal = TRUE)$conf.int

# Supported (TRUE) or not (FALSE), for each kind of prediction.
# For MC1, MC2, H1 and H2 (raises, lowers), a CI wholly between 0 and the SESOI counts as "not supported", so it is excluded from "supported".
raises     <- function(ci, s) ci[1] > 0 & !(ci[2] < s)    # whole CI above 0
lowers     <- function(ci, s) ci[2] < 0 & !(ci[1] > -s)   # whole CI below 0
not_raise  <- function(ci, s) ci[2] < s                   # whole CI below the SESOI
not_lower  <- function(ci, s) ci[1] > -s                  # whole CI above -SESOI

# One simulated study: TRUE = supported, for each of the six tests
one_study <- function(N, s) {
  cond  <- sample(1:4, N, replace = TRUE)   # simple randomization
  guilt <- c(0, s, s, s)[cond] + rnorm(N)   # experienced guilt
  motiv <- c(0, s, s, 0)[cond] + rnorm(N)   # mood repair motivation
  mood  <- c(0, 0, 0, s)[cond] + rnorm(N)   # anticipated mood
  c(MC1 = raises(ci(guilt, cond, 2, 1), s),
    MC2 = raises(ci(mood, cond, 4, 2), s),
    MC3 = not_raise(ci(mood, cond, 3, 2), s),
    H1  = raises(ci(motiv, cond, 2, 1), s),
    H2  = lowers(ci(motiv, cond, 4, 2), s),
    H3  = not_lower(ci(motiv, cond, 3, 2), s))
}

# Power = share of simulated studies in which each test is supported
power_at <- function(N) {
  ok <- replicate(n_sims, one_study(N, sesoi))
  data.frame(N = N, t(rowMeans(ok)), H2_and_H3 = mean(ok["H2", ] & ok["H3", ]))
}

file_main <- file.path(here, "study1_power_results.csv")
if (rerun || !file.exists(file_main)) {
  set.seed(1)
  write.csv(do.call(rbind, lapply(n_tot, power_at)), file_main, row.names = FALSE)
}
power <- read.csv(file_main)

# Numbers for the results text
tests <- c("MC1", "MC2", "MC3", "H1", "H2", "H3")
p1000 <- power[power$N == 1000, ]
f <- function(x) sub("^0", "", sprintf("%.2f", x))   # .92 instead of 0.92
```

</details>

# Results

With a total sample of N = 1,000, about 250 participants per condition,
each manipulation check and each of H1 to H3 had a power of at least .92
at the SESOI of *d* = 0.30 (Table 4 and Figure 1). With 900
participants, the lowest power was .88, below the target of .90. At N =
1,000, H2 and H3 were both supported in .84 of the simulated studies.
This joint power is lower than the power of each test alone, because
both tests must be supported in the same simulated study.

We therefore planned a sample of 1,000 participants.

**Table 4**

*Power by Total N*

| Total N |  MC1 |  MC2 |  MC3 |   H1 |   H2 |   H3 | H2 and H3 |
|--------:|-----:|-----:|-----:|-----:|-----:|-----:|----------:|
|     800 | 0.84 | 0.85 | 0.85 | 0.85 | 0.85 | 0.85 |      0.70 |
|     900 | 0.89 | 0.88 | 0.88 | 0.89 | 0.89 | 0.89 |      0.78 |
|    1000 | 0.92 | 0.92 | 0.92 | 0.92 | 0.92 | 0.92 |      0.84 |
|    1100 | 0.93 | 0.94 | 0.94 | 0.94 | 0.94 | 0.93 |      0.87 |
|    1200 | 0.96 | 0.95 | 0.96 | 0.96 | 0.96 | 0.95 |      0.91 |

*Note.* Power at the SESOI, *d* = 0.30, from 5,000 simulated studies per
row. H2 and H3 = both supported in the same simulated study.

**Figure 1**

*Power by Total N*

![](study1_power_files/figure-commonmark/power-plot-1.png)

*Note.* One panel per test. Power at the SESOI, *d* = 0.30, from 5,000
simulated studies per point. Dashed line = power of .90, the target.
Grey vertical line = the planned N of 1,000.

# Assumptions

The simulations differed from the real study in five ways.

**Normal distributions.** The simulations drew experienced guilt,
anticipated mood, and mood repair motivation from normal distributions.
The real scores are means of rating items with a lowest and a highest
possible value, so their distributions can only be close to normal.

**Equal SDs.** The simulations gave each outcome an SD of 1 in every
condition. In the real data, the SD of an outcome may differ between
conditions. The real power can then differ from the simulated power.

**No covariates.** The simulations left out the five covariates of H1 to
H3. If the covariates are related to mood repair motivation, they reduce
the error variance, so the real power of H1 to H3 is higher than the
simulated power. If the covariates are unrelated to mood repair
motivation, the power stays almost the same.

**Independent outcomes.** The simulations drew the three outcomes
independently of each other. In the real data, the outcomes may be
correlated. Such a correlation does not change the power of any single
test, because each test uses only one outcome.

**No exclusions.** The simulations assumed that no participant was
excluded. The analysis excludes incomplete responses and second
responses from the same Prolific ID, so the final sample may be smaller
than 1,000. The real power is then lower than the simulated power at N =
1,000.

# Software

We used R version 4.5.2 (2025-10-31) with the packages knitr 1.51 and
ggplot2 4.0.3.

# References

Hurst, K. F., & Sintov, N. D. (2022). Guilt consistently motivates
pro-environmental outcomes while pride depends on context. *Journal of
Environmental Psychology, 80*, Article 101776.
https://doi.org/10.1016/j.jenvp.2022.101776

Lakens, D., Scheel, A. M., & Isager, P. M. (2018). Equivalence testing
for psychological research: A tutorial. *Advances in Methods and
Practices in Psychological Science, 1*(2), 259–269.
https://doi.org/10.1177/2515245918770963
