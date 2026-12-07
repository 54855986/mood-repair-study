# Study 1: Power Analysis


# Purpose

This report estimates the power of the three manipulation checks (MC1 to
MC3) and the three hypotheses (H1 to H3) of Study 1. Power is the chance
that a test is supported when the predicted pattern of effects is true.
The simulation used the allocation, the comparisons, and the decision
rules of the analysis report (`study1_analysis.qmd`).

# Design

Study 1 had four conditions. LimeSurvey assigned each participant to one
of them with equal probability (simple randomization), so the condition
sizes varied around N / 4.

| Condition | Feedback on the vote | Promise after the guilt and pride ratings |
|----|----|----|
| Control | none | none |
| Guilt induction only | negative carbon feedback | none |
| Neutral promise | negative carbon feedback | four neutral pictures at the end of the survey |
| Relief promise | negative carbon feedback | four pleasant pictures at the end of the survey |

| Test | Prediction | Comparison |
|----|----|----|
| MC1 | The guilt induction raises experienced guilt. | guilt induction only vs. control |
| MC2 | After the guilt induction, the relief promise raises anticipated mood. | relief promise vs. guilt induction only |
| MC3 | After the guilt induction, the neutral promise does not raise anticipated mood. | neutral promise vs. guilt induction only |
| H1 | The guilt induction raises mood repair motivation. | guilt induction only vs. control |
| H2 | After the guilt induction, the relief promise lowers mood repair motivation. | relief promise vs. guilt induction only |
| H3 | After the guilt induction, the neutral promise does not lower mood repair motivation. | neutral promise vs. guilt induction only |

# Simulation

Each simulated study drew N participants, assigned each of them to a
condition with probability 1/4, and generated the three outcomes in
standard-deviation units, so every effect is a Cohen’s *d*. The true
pattern was the predicted one, with every predicted effect exactly at
the smallest effect size of interest (SESOI).

| Outcome | Control | Guilt induction only | Neutral promise | Relief promise |
|----|----|----|----|----|
| Experienced guilt | 0 | SESOI | SESOI | SESOI |
| Mood repair motivation | 0 | SESOI | SESOI | 0 |
| Anticipated mood | 0 | 0 | 0 | SESOI |

So the true effects were MC1 = MC2 = H1 = +SESOI, H2 = −SESOI, and MC3 =
H3 = 0. Simulating MC1 and MC2 at the SESOI is conservative, because
earlier studies found much larger effects. Our reanalysis of Hurst and
Sintov (2022, Study 2) found *d* = 1.10 for the guilt induction, and
Batson et al. (1989, Study 3) reported anticipated mood of 5.20 and 7.52
on a 1 to 9 scale (page not yet verified).

Each test compared two conditions with a 95% confidence interval (CI)
and applied the decision rule of the analysis.

| Prediction            | Supported if                                        |
|-----------------------|-----------------------------------------------------|
| raises (MC1, MC2, H1) | CI lower limit above 0 and upper limit above SESOI  |
| lowers (H2)           | CI upper limit below 0 and lower limit below −SESOI |
| does not raise (MC3)  | CI upper limit below SESOI                          |
| does not lower (H3)   | CI lower limit above −SESOI                         |

The simulation made three simplifications. The outcomes were normal with
SD = 1 in every condition. The three outcomes were independent, which
leaves the power of each test unchanged. The covariates were left out,
and because they can only shrink the error, the power for H1 to H3 is
slightly conservative.

# Results

| Total N | MC1 | MC2 | MC3 | H1 | H2 | H3 | H2 and H3 | Smallest condition (median) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 800 | 0.846 | 0.852 | 0.851 | 0.857 | 0.855 | 0.846 | 0.703 | 187 |
| 900 | 0.884 | 0.890 | 0.887 | 0.892 | 0.891 | 0.888 | 0.779 | 211 |
| 1000 | 0.910 | 0.919 | 0.914 | 0.917 | 0.918 | 0.915 | 0.834 | 235 |
| 1100 | 0.939 | 0.943 | 0.942 | 0.941 | 0.943 | 0.940 | 0.883 | 259 |
| 1200 | 0.957 | 0.957 | 0.957 | 0.952 | 0.957 | 0.957 | 0.914 | 284 |

Power at SESOI d = 0.30 (5,000 simulated studies per row)

![](study_1/study1_power_files/figure-commonmark/plot-1.png)

At the planned N = 1,000 and SESOI *d* = 0.30, every manipulation check
and hypothesis had a power between .91 and .92, above the target of .90.
The smallest condition held 235 participants in the median simulated
study. The chance that H2 and H3 were both supported in the same study
was .83, lower than either power alone, because the two tests share the
guilt induction only condition.

A SESOI of *d* = 0.20 would have needed a much larger sample.

| Total N | MC1 | MC2 | MC3 | H1 | H2 | H3 | H2 and H3 | Smallest condition (median) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 800 | 0.515 | 0.504 | 0.520 | 0.515 | 0.515 | 0.512 | 0.176 | 186 |
| 900 | 0.561 | 0.566 | 0.556 | 0.567 | 0.563 | 0.558 | 0.231 | 211 |
| 1000 | 0.600 | 0.613 | 0.613 | 0.596 | 0.604 | 0.606 | 0.291 | 235 |
| 1100 | 0.642 | 0.633 | 0.656 | 0.650 | 0.659 | 0.639 | 0.350 | 259 |
| 1200 | 0.685 | 0.681 | 0.682 | 0.686 | 0.696 | 0.668 | 0.407 | 283 |

Power at SESOI d = 0.20 (5,000 simulated studies per row)

# Session information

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
    [1] knitr_1.51    ggplot2_4.0.3

    loaded via a namespace (and not attached):
     [1] vctrs_0.7.1        cli_3.6.6          rlang_1.2.0        xfun_0.56         
     [5] otel_0.2.0         generics_0.1.4     S7_0.2.1           jsonlite_2.0.0    
     [9] glue_1.8.0         htmltools_0.5.9    scales_1.4.0       rmarkdown_2.30    
    [13] grid_4.5.2         tibble_3.3.1       evaluate_1.0.5     fastmap_1.2.0     
    [17] yaml_2.3.12        lifecycle_1.0.5    compiler_4.5.2     dplyr_1.2.1       
    [21] RColorBrewer_1.1-3 pkgconfig_2.0.3    farver_2.1.2       digest_0.6.39     
    [25] R6_2.6.1           tidyselect_1.2.1   pillar_1.11.1      magrittr_2.0.4    
    [29] withr_3.0.2        tools_4.5.2        gtable_0.3.6      
