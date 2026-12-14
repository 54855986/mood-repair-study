# Power analysis


**Contents**

1.  [Purpose](#purpose)
2.  [Design and allocation](#design-and-allocation)
3.  [Tests and decision rules](#tests-and-decision-rules)
4.  [Effect sizes](#effect-sizes)
5.  [Simulation of MC1 to MC3 and H1 to
    H3](#simulation-of-mc1-to-mc3-and-h1-to-h3)
6.  [Results](#results)
7.  [Assumptions](#assumptions)
8.  [Software](#software)
9.  [References](#references)

# Purpose

This report shows how we determined the sample size. We estimated the
power of the three manipulation checks (MC1 to MC3) and the three
hypotheses (H1 to H3) by simulation. The exploratory analyses (E1 to E3)
report an estimate and its CI without a decision, so they are not part
of the power analysis. Power is the probability that a test is supported
when the predicted effect is true. Our target was a power of at least
.90 for every test. Our budget allowed about 1,000 participants.

# Design and allocation

The design had four between-subjects conditions. LimeSurvey assigned
each participant to one condition with probability 1/4 (simple
randomization), so the size of each condition varied around N / 4.

| Condition | Guilt manipulation | Promise after the guilt and pride ratings |
|----|----|----|
| Neutral control | none | none |
| Guilt only | negative carbon feedback | none |
| Guilt and Neutral promise | negative carbon feedback | neutral promise (pictures that leave mood unchanged) |
| Guilt and Relief promise | negative carbon feedback | relief promise (pictures that make people feel very good) |

# Tests and decision rules

Each manipulation check and each of H1 to H3 compared two conditions of
about 250 participants each. Each test combined two one-sided tests on
the 95% confidence interval (CI) of the effect, a significance test
against zero and an inferiority test against the smallest effect size of
interest (SESOI; Lakens et al., 2018). Each one-sided test therefore had
an alpha level of .025. For MC1, MC2, H1, and H2, a CI that lies wholly between zero and the SESOI
shows an effect smaller than the SESOI, so the test is not supported.
Every other result is inconclusive. The CIs were not corrected for
multiple tests.

| Test | Prediction | Comparison | Supported if | Not supported if |
|----|----|----|----|----|
| MC1 | The guilt manipulation raises experienced guilt. | Guilt only vs. Neutral control | whole CI above 0 | whole CI below SESOI |
| MC2 | After the guilt manipulation, the relief promise raises anticipated mood. | Guilt and Relief promise vs. Guilt only | whole CI above 0 | whole CI below SESOI |
| MC3 | After the guilt manipulation, the neutral promise does not raise anticipated mood. | Guilt and Neutral promise vs. Guilt only | whole CI below SESOI | whole CI above SESOI |
| H1 | The guilt manipulation raises mood repair motivation. | Guilt only vs. Neutral control | whole CI above 0 | whole CI below SESOI |
| H2 | After the guilt manipulation, the relief promise lowers mood repair motivation. | Guilt and Relief promise vs. Guilt only | whole CI below 0 | whole CI above −SESOI |
| H3 | After the guilt manipulation, the neutral promise does not lower mood repair motivation. | Guilt and Neutral promise vs. Guilt only | whole CI above −SESOI | whole CI below −SESOI |

# Effect sizes

Every effect is a Cohen’s *d*, the raw effect divided by the standard
deviation (SD) of the outcome pooled within the four conditions. The
analysis report computes *d* in the same way.

**MC1 to MC3 and H1 to H3.** No earlier study measured mood repair
motivation after this guilt manipulation, so no prior estimate existed
for H1 to H3. We therefore set a resource-based SESOI. Our budget
allowed about 1,000 participants, so each test compared two conditions
of about 250 participants. We set the SESOI at *d* = 0.30, a round value
that two conditions of 250 participants detect with a power of at least
.90. We simulated every test with its true effect exactly at the SESOI.
This is conservative for MC1, because our reanalysis of Hurst and Sintov
(2022, Study 2) found a much larger effect of the guilt manipulation on
experienced guilt, *d* = 1.30.

<details class="code-fold">
<summary>Show the code</summary>

``` r
invisible(Sys.setlocale("LC_CTYPE", "en_US.UTF-8"))   # prints Greek letters such as beta correctly
library(knitr)
library(ggplot2)
theme_set(theme_minimal(base_size = 12) +
            theme(text = element_text(colour = "black"), axis.text = element_text(colour = "black"),
                  panel.grid.minor = element_blank()))
n_sims   <- 5000                            # simulated studies per setting
n_tot    <- c(800, 900, 1000, 1100, 1200)   # total N compared (chosen: 1,000)
sesoi    <- 0.30                            # SESOI of MC1 to MC3 and H1 to H3 (d)
rerun    <- FALSE                           # TRUE = simulate again (about one minute); FALSE = read the saved results

# Folder of this report: files are read from and written to it,
# whether the report is rendered or its chunks are run in the console
here <- if (isTRUE(getOption("knitr.in.progress"))) getwd() else
  dirname(rstudioapi::getSourceEditorContext()$path)
```

</details>

# Simulation of MC1 to MC3 and H1 to H3

**Data.** Each simulated study assigned N participants to the four
conditions at random. It generated experienced guilt, anticipated mood
and mood repair motivation from normal distributions with an SD of 1 in
every condition. The condition means followed the predicted pattern at
the SESOI.

| Outcome | Neutral control | Guilt only | Guilt and Neutral promise | Guilt and Relief promise |
|----|----|----|----|----|
| Experienced guilt | 0 | +0.30 | +0.30 | +0.30 |
| Mood repair motivation | 0 | +0.30 | +0.30 | 0 |
| Anticipated mood | 0 | 0 | 0 | +0.30 |

So the true effects were +0.30 for MC1, MC2 and H1, −0.30 for H2, and 0
for MC3 and H3.

**Analysis.** Each test compared its two conditions with the 95% CI of
the mean difference and applied its decision rule. This CI equals the CI
of the condition coefficient in an ordinary least squares regression on
the two conditions.

**Simplifications.** The covariates of H1 to H3 were left out.
Covariates can only reduce the error variance, so the power of H1 to H3
is slightly conservative. The three outcomes were independent of each
other, which does not change the power of any single test.

<details class="code-fold">
<summary>Show the code</summary>

``` r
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
```

</details>

# Results

<details class="code-fold">
<summary>Show the code</summary>

``` r
kable(power, digits = 2,
      col.names = c("Total N", "MC1", "MC2", "MC3", "H1", "H2", "H3", "H2 and H3"),
      caption = "Table 1. Power of MC1 to MC3 and H1 to H3 at the SESOI, d = 0.30, by total N (5,000 simulated studies per row)")
```

</details>

| Total N |  MC1 |  MC2 |  MC3 |   H1 |   H2 |   H3 | H2 and H3 |
|--------:|-----:|-----:|-----:|-----:|-----:|-----:|----------:|
|     800 | 0.84 | 0.85 | 0.85 | 0.85 | 0.85 | 0.85 |      0.70 |
|     900 | 0.89 | 0.88 | 0.88 | 0.89 | 0.89 | 0.89 |      0.78 |
|    1000 | 0.92 | 0.92 | 0.92 | 0.92 | 0.92 | 0.92 |      0.84 |
|    1100 | 0.93 | 0.94 | 0.94 | 0.94 | 0.94 | 0.93 |      0.87 |
|    1200 | 0.96 | 0.95 | 0.96 | 0.96 | 0.96 | 0.95 |      0.91 |

Table 1. Power of MC1 to MC3 and H1 to H3 at the SESOI, d = 0.30, by
total N (5,000 simulated studies per row)

<details class="code-fold">
<summary>Show the code</summary>

``` r
tests <- c("MC1", "MC2", "MC3", "H1", "H2", "H3")
long <- do.call(rbind, lapply(tests, function(t) data.frame(N = power$N, test = t, power = power[[t]])))
long$test <- factor(long$test, levels = tests)
ggplot(long, aes(N, power, colour = test)) +
  geom_hline(yintercept = 0.90, linetype = "dashed", colour = "grey40") +
  geom_hline(yintercept = 0.80, linetype = "dotted", colour = "grey40") +
  geom_vline(xintercept = 1000, colour = "grey70") +
  geom_line(linewidth = 0.8) + geom_point(size = 2) +
  scale_colour_manual(values = c(MC1 = "#6B4226", MC2 = "#7D4E6D", MC3 = "#E07B39",
                                 H1 = "#B7472A", H2 = "#708238", H3 = "#D4A017")) +
  scale_x_continuous(breaks = n_tot, labels = format(n_tot, big.mark = ",")) +
  scale_y_continuous(limits = c(0.5, 1), breaks = seq(0.5, 1, 0.1)) +
  labs(x = "Total N", y = "Power", colour = NULL)
```

</details>

![Figure 1. Power of MC1 to MC3 and H1 to H3 at the SESOI, d = 0.30, by
total N. Dashed line = .90, dotted line = .80, grey vertical line = the
planned N of
1,000](study1_power_files/figure-commonmark/power-plot-1.png)

<details class="code-fold">
<summary>Show the code</summary>

``` r
p1000 <- power[power$N == 1000, ]
f <- function(x) sub("^0", "", sprintf("%.2f", x))
```

</details>

A simulation-based power analysis with 5,000 simulated studies per
setting showed that a total sample of N = 1,000, about 250 participants
per condition, gave a power of at least .92 for each manipulation check
and each of H1 to H3 at the SESOI of *d* = 0.30 (Table 1). With 900
participants, the lowest power was .88. H2 and H3 were both supported in
.84 of the studies at N = 1,000. This joint power is lower than each
power alone, because the two tests share the Guilt only condition.

We therefore planned a sample of 1,000 participants.

# Assumptions

The simulations assumed normal outcomes. MC1 to MC3 and H1 to H3 assumed
the same SD in every condition. The simulations assumed no exclusions.
The analysis excludes only incomplete responses and second responses
from the same Prolific ID, so the final sample may be slightly smaller
than 1,000.

# Software

<details class="code-fold">
<summary>Show the code</summary>

``` r
cat(R.version.string, "\n")
```

</details>

    R version 4.5.2 (2025-10-31) 

<details class="code-fold">
<summary>Show the code</summary>

``` r
for (p in c("knitr", "ggplot2")) cat(p, as.character(packageVersion(p)), "\n")
```

</details>

    knitr 1.51 
    ggplot2 4.0.3 

# References

Hurst, K. F., & Sintov, N. D. (2022). Guilt consistently motivates
pro-environmental outcomes while pride depends on context. *Journal of
Environmental Psychology, 80*, Article 101776.
https://doi.org/10.1016/j.jenvp.2022.101776

Lakens, D., Scheel, A. M., & Isager, P. M. (2018). Equivalence testing
for psychological research: A tutorial. *Advances in Methods and
Practices in Psychological Science, 1*(2), 259–269.
https://doi.org/10.1177/2515245918770963
