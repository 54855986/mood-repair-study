# Study 1: Analysis Report


> [!WARNING]
>
> ### Simulated data
>
> This report runs on simulated data. The numbers show that the code
> works and how the results will be reported. They are not findings. To
> analyse the real data, set `data_file` in the first code chunk to the
> name of the data file and render again.

# Purpose and design

Study 1 tested whether experienced guilt raises the motivation to repair
one’s mood, and whether the promise of feeling better soon weakens that
motivation. The study used a between-subjects design with two factors.
The first factor was the guilt induction (control or guilt induction).
The second factor was the promise (no promise, neutral promise, or
relief promise), nested within the guilt induction. LimeSurvey assigned
each participant to one of the four conditions with equal probability,
so each condition held about 250 of the 1,000 participants.

| Condition | Feedback on the vote | Promise after the guilt and pride ratings |
|----|----|----|
| Control | none | none |
| Guilt induction only | negative carbon feedback | none |
| Neutral promise | negative carbon feedback | four neutral pictures at the end of the survey |
| Relief promise | negative carbon feedback | four pleasant pictures at the end of the survey |

Each manipulation check and each hypothesis compares two conditions that
differ in one manipulation. The guilt induction only condition is the
comparison condition for both promises.

| Test | Prediction | Comparison | Outcome | Covariates |
|----|----|----|----|----|
| MC1 | The guilt induction raises experienced guilt. | guilt induction only vs. control | experienced guilt | none |
| MC2 | After the guilt induction, the relief promise raises anticipated mood. | relief promise vs. guilt induction only | anticipated mood | none |
| MC3 | After the guilt induction, the neutral promise does not raise anticipated mood. | neutral promise vs. guilt induction only | anticipated mood | none |
| H1 | The guilt induction raises mood repair motivation. | guilt induction only vs. control | mood repair motivation | yes |
| H2 | After the guilt induction, the relief promise lowers mood repair motivation. | relief promise vs. guilt induction only | mood repair motivation | yes |
| H3 | After the guilt induction, the neutral promise does not lower mood repair motivation. | neutral promise vs. guilt induction only | mood repair motivation | yes |
| E1 | After the guilt induction, the relief promise lowers mood repair motivation compared with the neutral promise. | relief promise vs. neutral promise | mood repair motivation | yes |
| E2 | After the guilt induction, the relief promise raises anticipated mood compared with the neutral promise. | relief promise vs. neutral promise | anticipated mood | none |
| E3 | Environmental self-identity strengthens the effect of the guilt induction on experienced guilt. | all four conditions | experienced guilt | none |
| S1 | H1 to H3 hold without covariates. | as H1 to H3 | mood repair motivation | none |

The covariates are environmental self-identity, gender, age, education,
and political orientation. All were measured before any manipulation.

# Decision rules

Every outcome is z-scored across all participants, so the coefficient of
the condition indicator is a Cohen’s *d*. Each verdict comes from the
position of the 95% confidence interval (CI) relative to zero and to the
smallest effect size of interest (SESOI), *d* = 0.30.

| Prediction | Supported | Not supported | Inconclusive |
|----|----|----|----|
| raises (MC1, MC2, H1) | whole CI above 0 and upper limit above 0.30 | whole CI below 0.30 | otherwise |
| lowers (H2) | whole CI below 0 and lower limit below -0.30 | whole CI above -0.30 | otherwise |
| does not raise (MC3) | whole CI below 0.30 | whole CI above 0.30 | otherwise |
| does not lower (H3) | whole CI above -0.30 | whole CI below -0.30 | otherwise |

Each hypothesis is interpreted only if its manipulation check is
supported (MC1 for H1, MC2 for H2, MC3 for H3). The exploratory analyses
report the estimate and its 95% CI without a verdict. The CIs are not
corrected for multiple tests.

# Power analysis

The power analysis simulated 5,000 studies per setting with the
allocation of the real study, simple randomization of every participant
to one of the four conditions. Each simulated study had the predicted
pattern of effects at exactly the SESOI, *d* = 0.30, which is
conservative for the manipulation checks. Power is the chance that a
test is supported when the predicted pattern is true. The script is
`study1_power.R` and it saves its results in `study1_power_results.csv`,
which this section reads.

|  | Total N | MC1 | MC2 | MC3 | H1 | H2 | H3 | H2 and H3 | Smallest condition (median) |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 6 | 800 | 0.846 | 0.852 | 0.851 | 0.857 | 0.855 | 0.846 | 0.703 | 187 |
| 7 | 900 | 0.884 | 0.890 | 0.887 | 0.892 | 0.891 | 0.888 | 0.779 | 211 |
| 8 | 1000 | 0.910 | 0.919 | 0.914 | 0.917 | 0.918 | 0.915 | 0.834 | 235 |
| 9 | 1100 | 0.939 | 0.943 | 0.942 | 0.941 | 0.943 | 0.940 | 0.883 | 259 |
| 10 | 1200 | 0.957 | 0.957 | 0.957 | 0.952 | 0.957 | 0.957 | 0.914 | 284 |

Power at SESOI d = 0.30 under simple randomization (5,000 simulated
studies per row)

![](study_1/study1_analysis_files/figure-commonmark/power-plot-1.png)

At the planned N = 1,000, every manipulation check and hypothesis has a
power of at least .91. The chance that H2 and H3 are both supported in
the same study is .83, lower than each power alone because the two tests
share the guilt induction only condition.

# Data

The data held 1000 responses. We excluded 0 incomplete responses and 0
second responses from the same Prolific ID, which left 1000
participants. Participants who failed the bot check stayed in the
sample.

| Condition            |   n |
|:---------------------|----:|
| Control              | 259 |
| Guilt induction only | 269 |
| Neutral promise      | 214 |
| Relief promise       | 258 |

Participants per condition

## Scores and reliability

Each score is the mean of its items. The first and third mood repair
motivation items are reverse scored.

| Scale                             | Items | Cronbach’s alpha |
|:----------------------------------|------:|-----------------:|
| Environmental self-identity (1-7) |     3 |             0.93 |
| Experienced guilt (1-5)           |     3 |             0.90 |
| Experienced pride (1-5)           |     3 |             0.87 |
| Mood repair motivation (1-7)      |     5 |             0.90 |
| Anticipated mood (1-9)            |     2 |             0.93 |

## Descriptive statistics

| Condition | EID | Guilt | Pride | Mood repair motivation | Anticipated mood |
|:---|:---|:---|:---|:---|:---|
| Control | 5.06 (1.19) | 1.40 (0.50) | 2.53 (0.84) | 4.36 (1.11) | 5.89 (1.41) |
| Guilt induction only | 5.11 (1.09) | 2.52 (0.71) | 2.21 (0.83) | 4.81 (1.03) | 5.35 (1.48) |
| Neutral promise | 5.20 (1.15) | 2.39 (0.82) | 2.19 (0.75) | 4.73 (1.11) | 5.56 (1.39) |
| Relief promise | 5.23 (1.12) | 2.45 (0.78) | 2.18 (0.81) | 4.33 (1.21) | 6.65 (1.41) |

Mean (SD) by condition

![](study_1/study1_analysis_files/figure-commonmark/means-plot-1.png)

## Bot check and feedback perception

These two items are reported as descriptives only. No participant was
excluded on them.

| Condition            | Bot check passed (%) | Feedback perception, M (SD) |
|:---------------------|---------------------:|:----------------------------|
| Control              |                 97.7 | NA                          |
| Guilt induction only |                 95.9 | 2.27 (0.93)                 |
| Neutral promise      |                 97.2 | 2.21 (0.94)                 |
| Relief promise       |                 98.1 | 2.29 (1.02)                 |

Bot check and feedback perception (1 = extremely bad, 7 = extremely
good). Empty = the N/A option

# Models

Each model is an ordinary least squares regression fitted only on the
two conditions it compares. The outcome is z-scored across all
participants, so the coefficient of the condition indicator is a Cohen’s
*d*. The models for H1 to H3 and E1 include the covariates.

# Manipulation checks

The guilt induction should raise experienced guilt (MC1). After the
guilt induction, the relief promise should raise anticipated mood (MC2)
and the neutral promise should leave it unchanged (MC3).

| Test | Comparison | Prediction | d | 95% CI | Decision |
|:---|:---|:---|:---|:---|:---|
| MC1 | guilt induction only vs. control | raises | 1.33 | \[1.20, 1.45\] | supported |
| MC2 | relief promise vs. guilt induction only | raises | 0.87 | \[0.70, 1.03\] | supported |
| MC3 | neutral promise vs. guilt induction only | does not raise | 0.14 | \[-0.03, 0.32\] | inconclusive |

Manipulation checks (Cohen’s d, unadjusted models)

# Hypotheses

Each hypothesis is interpreted only if its manipulation check was
supported.

| Test | Comparison | Prediction | d | 95% CI | Decision | Interpreted |
|:---|:---|:---|:---|:---|:---|:---|
| H1 | guilt induction only vs. control | raises | 0.39 | \[0.23, 0.55\] | supported | yes |
| H2 | relief promise vs. guilt induction only | lowers | -0.43 | \[-0.60, -0.26\] | supported | yes |
| H3 | neutral promise vs. guilt induction only | does not lower | -0.09 | \[-0.26, 0.07\] | supported | no, MC3 not supported |

Hypotheses (Cohen’s d, models with covariates)

![](study_1/study1_analysis_files/figure-commonmark/forest-1.png)

# Sensitivity analysis

S1 repeats H1 to H3 without covariates and shows whether any conclusion
depends on them.

| Test | d     | 95% CI           | Decision  | Same conclusion |
|:-----|:------|:-----------------|:----------|:----------------|
| H1   | 0.40  | \[0.24, 0.56\]   | supported | yes             |
| H2   | -0.42 | \[-0.59, -0.25\] | supported | yes             |
| H3   | -0.07 | \[-0.24, 0.10\]  | supported | yes             |

S1, hypotheses without covariates

# Exploratory analyses

The exploratory analyses report the estimate and its 95% CI without a
verdict. E1 and E2 compare the two promise conditions directly, which
holds the promise of pictures constant. E3 asks whether people with a
stronger environmental self-identity feel guiltier after the guilt
induction. Our reanalysis of Hurst and Sintov (2022, Study 2) found an
interaction of *b* = 0.29, 95% CI \[0.12, 0.45\], with both variables
z-scored.

| Analysis | Comparison | Outcome | Term | Estimate | 95% CI |
|:---|:---|:---|:---|:---|:---|
| E1 | relief promise vs. neutral promise | mood repair motivation | relief promise (d) | -0.35 | \[-0.54, -0.17\] |
| E2 | relief promise vs. neutral promise | anticipated mood | relief promise (d) | 0.72 | \[0.55, 0.89\] |
| E3 | all four conditions | experienced guilt | guilt induction x environmental self-identity (b, both z-scored) | 0.30 | \[0.19, 0.41\] |

Exploratory analyses (estimates only)

![](study_1/study1_analysis_files/figure-commonmark/e3-plot-1.png)

# Saved results

The results are saved in `study1_results.csv`,
`study1_results_sensitivity.csv`, and `study1_results_exploratory.csv`
in the folder of this report.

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
     [1] vctrs_0.7.1        nlme_3.1-168       cli_3.6.6          rlang_1.2.0       
     [5] xfun_0.56          otel_0.2.0         generics_0.1.4     S7_0.2.1          
     [9] jsonlite_2.0.0     labeling_0.4.3     glue_1.8.0         htmltools_0.5.9   
    [13] scales_1.4.0       rmarkdown_2.30     grid_4.5.2         tibble_3.3.1      
    [17] evaluate_1.0.5     fastmap_1.2.0      yaml_2.3.12        lifecycle_1.0.5   
    [21] compiler_4.5.2     dplyr_1.2.1        RColorBrewer_1.1-3 pkgconfig_2.0.3   
    [25] mgcv_1.9-3         lattice_0.22-7     farver_2.1.2       digest_0.6.39     
    [29] R6_2.6.1           tidyselect_1.2.1   splines_4.5.2      pillar_1.11.1     
    [33] magrittr_2.0.4     Matrix_1.7-4       withr_3.0.2        tools_4.5.2       
    [37] gtable_0.3.6      
