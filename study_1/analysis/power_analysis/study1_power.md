# Study 1: Power analysis


**Contents**

1.  [Purpose](#purpose)
2.  [Design and allocation](#design-and-allocation)
3.  [Tests and decision rules](#tests-and-decision-rules)
4.  [Effect sizes](#effect-sizes)
5.  [Simulation of MC1 to MC3 and H1 to
    H3](#simulation-of-mc1-to-mc3-and-h1-to-h3)
6.  [Simulation of H4](#simulation-of-h4)
7.  [Results](#results)
8.  [Assumptions](#assumptions)
9.  [Software](#software)

# Purpose

This report shows how we determined the sample size of Study 1. We
estimated the power of the three manipulation checks (MC1 to MC3) and
the four hypotheses (H1 to H4) by simulation. Power is the probability
that a test is supported when the predicted effect is true. Our target
was a power of at least .90 for every test. Our budget allowed about
1,000 participants.

# Design and allocation

Study 1 had four between-subjects conditions. LimeSurvey assigned each
participant to one condition with probability 1/4 (simple
randomization), so the size of each condition varied around N / 4.

| Condition | Feedback on the vote | Promise after the guilt and pride ratings |
|----|----|----|
| Control | none | none |
| Guilt induction only | negative carbon feedback | none |
| Neutral promise | negative carbon feedback | pictures that leave mood unchanged |
| Relief promise | negative carbon feedback | pictures that make people feel very good |

# Tests and decision rules

Each manipulation check and each of H1 to H3 compared two conditions. H4
used all participants. Each test was judged by the position of its 95%
confidence interval (CI) relative to zero and to the smallest effect
size of interest (SESOI). The CIs were not corrected for multiple tests.

| Test | Prediction | Comparison | Supported if |
|----|----|----|----|
| MC1 | The guilt induction raises experienced guilt. | guilt induction only vs. control | CI above 0 and upper limit above SESOI |
| MC2 | After the guilt induction, the relief promise raises anticipated mood. | relief promise vs. guilt induction only | CI above 0 and upper limit above SESOI |
| MC3 | After the guilt induction, the neutral promise does not raise anticipated mood. | neutral promise vs. guilt induction only | upper limit below SESOI |
| H1 | The guilt induction raises mood repair motivation. | guilt induction only vs. control | CI above 0 and upper limit above SESOI |
| H2 | After the guilt induction, the relief promise lowers mood repair motivation. | relief promise vs. guilt induction only | CI below 0 and lower limit below −SESOI |
| H3 | After the guilt induction, the neutral promise does not lower mood repair motivation. | neutral promise vs. guilt induction only | lower limit above −SESOI |
| H4 | Environmental self-identity strengthens the effect of the guilt induction on experienced guilt. | all four conditions | CI above 0 and upper limit above SESOI |

# Effect sizes

Every effect is a Cohen’s *d*, the raw effect divided by the standard
deviation (SD) of the outcome pooled within the four conditions. The
analysis report computes *d* in the same way.

**MC1 to MC3 and H1 to H3.** The SESOI was *d* = 0.30. No earlier study
measured mood repair motivation after this guilt induction, so no prior
estimate existed for H1 to H3. We therefore set the SESOI to the
smallest effect that our budget of about 1,000 participants detects with
a power of at least .90. We simulated every test with its true effect
exactly at the SESOI. This is conservative for MC1, because our
reanalysis of Hurst and Sintov (2022, Study 2) found a much larger
effect of the guilt induction on experienced guilt, *d* = 1.30.

**H4.** H4 tests the interaction of the guilt induction with
environmental self-identity (EID). The interaction *b* is the change in
the effect of the guilt induction, in *d*, per SD of EID. Our reanalysis
of Hurst and Sintov (2022, Study 2) found *b* = 0.34, 95% CI \[0.15,
0.54\]. The SESOI was *b* = 0.22, the smallest interaction that 1,000
participants detect with a power of at least .90, the same rule as for
H1 to H3.

<details class="code-fold">
<summary>Show the code</summary>

``` r
library(knitr)
n_sims   <- 5000                            # simulated studies per setting
n_tot    <- c(800, 900, 1000, 1100, 1200)   # total N compared (chosen: 1,000)
sesoi    <- 0.30                            # SESOI of MC1 to MC3 and H1 to H3 (d)
sesoi_h4 <- 0.22                            # SESOI of H4 (b)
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

| Outcome | Control | Guilt induction only | Neutral promise | Relief promise |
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
# Conditions: 1 control, 2 guilt induction only, 3 neutral promise, 4 relief promise
# 95% CI of the difference "condition a minus condition b" (equal-variance t test)
ci <- function(y, cond, a, b) t.test(y[cond == a], y[cond == b], var.equal = TRUE)$conf.int

# One simulated study: TRUE = supported, for each of the six tests
one_study <- function(N, s) {
  cond  <- sample(1:4, N, replace = TRUE)   # simple randomization
  guilt <- c(0, s, s, s)[cond] + rnorm(N)   # experienced guilt
  motiv <- c(0, s, s, 0)[cond] + rnorm(N)   # mood repair motivation
  mood  <- c(0, 0, 0, s)[cond] + rnorm(N)   # anticipated mood
  mc1 <- ci(guilt, cond, 2, 1); mc2 <- ci(mood, cond, 4, 2); mc3 <- ci(mood, cond, 3, 2)
  h1  <- ci(motiv, cond, 2, 1); h2  <- ci(motiv, cond, 4, 2); h3  <- ci(motiv, cond, 3, 2)
  c(MC1 = mc1[1] > 0 & mc1[2] > s,   # raises
    MC2 = mc2[1] > 0 & mc2[2] > s,   # raises
    MC3 = mc3[2] < s,                # does not raise
    H1  = h1[1] > 0 & h1[2] > s,     # raises
    H2  = h2[2] < 0 & h2[1] < -s,    # lowers
    H3  = h3[1] > -s)                # does not lower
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

# Simulation of H4

**Data.** The simulation used the values of Hurst and Sintov (2022,
Study 2) for control and experienced negative feedback, on the raw 1 to
5 scale of experienced guilt. EID was normal and independent of the
condition. The unequal residual SDs of the two groups were kept. In the
four conditions of Study 1, about 75% of the participants received the
guilt induction, and these values give an expected *b* of 0.31.

| Group           | Mean guilt | Slope on EID (per SD) | Residual SD |
|-----------------|------------|-----------------------|-------------|
| Control         | 1.45       | 0.01                  | 0.75        |
| Guilt induction | 2.77       | 0.36                  | 1.17        |

**Analysis.** Each simulated study divided experienced guilt by its SD
pooled within the four conditions, z-scored EID, and regressed guilt on
the guilt induction (three conditions = 1, control = 0), EID and their
interaction. It applied the decision rule of H4 to the 95% CI of the
interaction. We simulated three true effects: the expected interaction,
an interaction exactly at the SESOI, and no interaction.

<details class="code-fold">
<summary>Show the code</summary>

``` r
mu0 <- 1.45; diff <- 1.32               # control mean and raw effect of the induction
sd0 <- 0.75; sd1 <- 1.17                # residual SD, control and induced
s0  <- 0.01; s1  <- 0.36                # slope of guilt on EID (per SD), control and induced

# True b for an induced slope s (pooled within-group SD with 25% control and 75% induced)
b_true    <- function(s) (s - s0) / sqrt(0.25 * (s0^2 + sd0^2) + 0.75 * (s^2 + sd1^2))
slope_for <- function(b) uniroot(function(s) b_true(s) - b, c(0, 3))$root

# One simulated study: decision for H4
h4_study <- function(s, N = 1000) {
  cond  <- sample(1:4, N, replace = TRUE)
  ind   <- as.numeric(cond >= 2)                      # guilt induction (conditions 2 to 4)
  eid   <- rnorm(N)
  guilt <- mu0 + diff * ind + ifelse(ind == 1, s, s0) * eid +
           rnorm(N, 0, ifelse(ind == 1, sd1, sd0))
  y  <- guilt / sigma(lm(guilt ~ factor(cond)))       # divided by the pooled within-group SD
  ez <- as.numeric(scale(eid))
  ci <- confint(lm(y ~ ind * ez))["ind:ez", ]
  if (ci[1] > 0 & ci[2] > sesoi_h4) "supported" else if (ci[2] < sesoi_h4) "not supported" else "inconclusive"
}

file_h4 <- file.path(here, "study1_power_h4_results.csv")
if (rerun || !file.exists(file_h4)) {
  set.seed(4)
  scen <- c(expected = s1, SESOI = slope_for(sesoi_h4), none = s0)
  h4 <- do.call(rbind, lapply(names(scen), function(k) {
    out <- factor(replicate(n_sims, h4_study(scen[[k]])),
                  levels = c("supported", "not supported", "inconclusive"))
    data.frame(effect = k, b = b_true(scen[[k]]), t(as.vector(table(out)) / n_sims))
  }))
  names(h4)[3:5] <- c("supported", "not_supported", "inconclusive")
  write.csv(h4, file_h4, row.names = FALSE)
}
h4 <- read.csv(file_h4)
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
kable(h4, digits = 2,
      col.names = c("True effect", "True b", "Supported", "Not supported", "Inconclusive"),
      caption = "Table 2. Decisions for H4 at N = 1,000 and SESOI b = 0.22 (5,000 simulated studies per row)")
```

</details>

| True effect | True b | Supported | Not supported | Inconclusive |
|:------------|-------:|----------:|--------------:|-------------:|
| expected    |   0.31 |      1.00 |          0.00 |         0.00 |
| SESOI       |   0.22 |      0.92 |          0.01 |         0.07 |
| none        |   0.00 |      0.01 |          0.90 |         0.09 |

Table 2. Decisions for H4 at N = 1,000 and SESOI b = 0.22 (5,000
simulated studies per row)

<details class="code-fold">
<summary>Show the code</summary>

``` r
p1000 <- power[power$N == 1000, ]
f <- function(x) sub("^0", "", sprintf("%.2f", x))
```

</details>

A simulation-based power analysis with 5,000 simulated studies per
setting showed that a total sample of N = 1,000 gave a power of at least
.92 for each manipulation check and each of H1 to H3 at the SESOI of *d*
= 0.30 (Table 1). With 900 participants, the lowest power was .88. H2
and H3 were both supported in .84 of the studies at N = 1,000. This
joint power is lower than each power alone, because the two tests share
the guilt induction only condition.

For H4, N = 1,000 gave a power of .92 at the SESOI of *b* = 0.22 and of
1.00 at the expected interaction of *b* = 0.31 (Table 2). Without an
interaction, H4 was correctly not supported in .90 of the studies and
wrongly supported in .01.

We therefore planned a sample of 1,000 participants.

# Assumptions

The simulations assumed normal outcomes. MC1 to MC3 and H1 to H3 assumed
the same SD in every condition. H4 kept the unequal SDs of Hurst and
Sintov. The simulations assumed no exclusions. The analysis excludes
only incomplete responses and second responses from the same Prolific
ID, so the final sample may be slightly smaller than 1,000.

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
