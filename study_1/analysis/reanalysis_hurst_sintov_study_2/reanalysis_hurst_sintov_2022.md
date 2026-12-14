# Reanalysis of Hurst and Sintov (2022, Study 2)


**Contents**

1.  [Purpose](#purpose)
2.  [Data](#data)
3.  [Settings](#settings)
4.  [Participants](#participants)
5.  [Reproduction of Table 4 of Hurst and
    Sintov](#reproduction-of-table-4-of-hurst-and-sintov)
6.  [Control vs. experienced negative
    feedback](#control-vs-experienced-negative-feedback)
7.  [Prior effect sizes](#prior-effect-sizes)
8.  [Saved results](#saved-results)
9.  [Software](#software)

# Purpose

This report reanalyses the original data of Hurst and Sintov (2022,
Study 2). It has three aims. The first aim is to check that our coding
of their data reproduces their published mediation results (their Table
4, p. 9). The second aim is to estimate the effects of experienced
negative feedback, the guilt manipulation that our studies use, compared
with the control condition. The third aim is to compute the two prior
effect sizes that Table 1 of our manuscript reports for MC1 and E3.

# Data

Hurst and Sintov shared their raw data with us on request. The data are
not public, and this repository does not contain them. The report shows
only results computed from the data, such as counts, percentages and
model estimates. It shows no individual responses.

Readers who want to rerun the code need the raw data file from Hurst and
Sintov (`Raw data.csv`). They set `data_file` in the Settings chunk to
the location of that file. The code also needs PROCESS for R (Hayes,
2022), which is not included because its license does not allow
redistribution. PROCESS is available from https://www.processmacro.org.
Readers set `process_file` to the location of `process.R`.

# Settings

<details class="code-fold">
<summary>Show the code</summary>

``` r
invisible(Sys.setlocale("LC_CTYPE", "en_US.UTF-8"))   # prints Greek letters such as beta correctly
library(knitr)
library(effectsize)

# Location of the raw data of Hurst and Sintov and of PROCESS for R, relative to this report.
# Neither file is public. Change both paths to where the files are saved.
data_file    <- "../../../05_analysis/study_2/reanalysis/Hurst_and_Sintov_2022/original_materials/Raw data.csv"
process_file <- "../../../05_analysis/study_2/PROCESS/process.R"

# Folder of this report: files are read from and written to it,
# whether the report is rendered or its chunks are run in the console
here <- if (isTRUE(getOption("knitr.in.progress"))) getwd() else
  dirname(rstudioapi::getSourceEditorContext()$path)

if (!file.exists(file.path(here, data_file)))
  stop("The raw data of Hurst and Sintov were not found. Set data_file in the Settings chunk.")
if (!file.exists(file.path(here, process_file)))
  stop("PROCESS for R was not found. Download it from processmacro.org and set process_file.")
source(file.path(here, process_file))
```

</details>


    **************** PROCESS Procedure for R Version 5.0 ****************** 
     
               Written by Andrew F. Hayes, Ph.D.  www.afhayes.com              
       Documentation available in Hayes (2022). www.guilford.com/p/hayes3   
     
    *********************************************************************** 
     
    PROCESS is now ready for use.
    Copyright 2013-2025 by Andrew F. Hayes ALL RIGHTS RESERVED
    Workshop schedule at haskayne.ucalgary.ca/CCRAM 
    Information about PROCESS available at processmacro.org/faq.html 

<details class="code-fold">
<summary>Show the code</summary>

``` r
f2  <- function(x) sprintf("%.2f", x)
ci  <- function(est, lo, hi) sprintf("%s [%s, %s]", f2(est), f2(lo), f2(hi))
apa <- function(est, lo, hi, sym = "*d*") sprintf("%s = %s, 95%% CI [%s, %s]", sym, f2(est), f2(lo), f2(hi))
```

</details>

# Participants

Hurst and Sintov randomly assigned participants to five conditions
(Table 1). They marked participants who failed their attention and bot
checks in the variable `Exclude`. We kept only the participants they
kept (`Exclude` = 0) and, in each model, the participants with complete
data on the model’s variables.

<details class="code-fold">
<summary>Show the code</summary>

``` r
raw <- read.csv(file.path(here, data_file), check.names = FALSE)
n_raw <- nrow(raw)
raw <- raw[raw$Exclude == 0, ]

cond_names <- c("Control", "Experienced negative feedback", "Experienced positive feedback",
                "Anticipated negative feedback", "Anticipated positive feedback")
all5 <- na.omit(data.frame(
  cond      = raw$Cond,       # 0 to 4, in the order of cond_names
  guilt     = raw$Guilt,      # experienced guilt, 1 to 5
  pride     = raw$Pride,      # experienced pride, 1 to 5
  donate    = raw$Choice_2,   # 1 = donated, 0 = kept the money
  eid       = raw$EI_Scale,   # environmental self-identity
  gender    = raw$Gend,
  age       = raw$Age,
  politics  = raw$Pol,
  education = raw$Edu))
all5$condf <- factor(all5$cond)
covs  <- c("eid", "gender", "age", "politics", "education")
f_cov <- paste(covs, collapse = " + ")

kable(data.frame(Condition = cond_names,
                 n = as.vector(table(all5$cond)),
                 `Donated (%)` = sprintf("%.1f", 100 * tapply(all5$donate, all5$cond, mean)),
                 `Experienced guilt, M (SD)` = tapply(all5$guilt, all5$cond, function(x) sprintf("%.2f (%.2f)", mean(x), sd(x))),
                 check.names = FALSE, row.names = NULL),
      caption = "Table 1. Participants kept by Hurst and Sintov, with complete data, by condition")
```

</details>

| Condition                     |   n | Donated (%) | Experienced guilt, M (SD) |
|:------------------------------|----:|:------------|:--------------------------|
| Control                       | 193 | 43.0        | 1.45 (0.75)               |
| Experienced negative feedback | 195 | 32.8        | 2.77 (1.22)               |
| Experienced positive feedback | 195 | 43.1        | 1.16 (0.52)               |
| Anticipated negative feedback | 195 | 41.5        | 3.04 (1.17)               |
| Anticipated positive feedback | 193 | 48.7        | 1.32 (0.68)               |

Table 1. Participants kept by Hurst and Sintov, with complete data, by
condition

The data file held 1007 responses. Hurst and Sintov kept 974, and 971 of
these had complete data on every variable of the models (Table 1). Our
studies use two of the five conditions, control and experienced negative
feedback.

# Reproduction of Table 4 of Hurst and Sintov

Hurst and Sintov estimated one mediation model with all five conditions
(PROCESS model 4, pp. 8–9). The four feedback conditions were dummy
coded against control. Experienced guilt and experienced pride were
parallel mediators. Donation was the outcome. Environmental
self-identity, gender, age, political orientation and education were
covariates. The 95% CIs of the indirect effects came from 5,000
percentile bootstrap samples. We estimated the same model. All
coefficients are unstandardized, as in their Table 4. The paths to
donation are in log-odds.

<details class="code-fold">
<summary>Show the code</summary>

``` r
m_guilt <- lm(as.formula(paste("guilt ~ condf +", f_cov)), data = all5)
m_pride <- lm(as.formula(paste("pride ~ condf +", f_cov)), data = all5)
m_don   <- glm(as.formula(paste("donate ~ condf + guilt + pride +", f_cov)), family = binomial, data = all5)
boot_all <- process(data = all5, y = "donate", x = "cond", m = c("guilt", "pride"), mcx = 1, cov = covs,
                    model = 4, boot = 5000, seed = 2000000, save = 1, progress = 0, outscreen = 0)

arm <- c(1, 3, 2, 4)                                  # the order of the rows in Table 4 of Hurst and Sintov
med <- c("guilt", "guilt", "pride", "pride")
a  <- ifelse(med == "guilt", coef(m_guilt)[paste0("condf", arm)], coef(m_pride)[paste0("condf", arm)])
b  <- coef(m_don)[med]
cd <- coef(m_don)[paste0("condf", arm)]
ab_ci <- t(sapply(1:4, function(i)
  quantile(boot_all[, paste0(med[i], "_X", arm[i])] * boot_all[, paste0("donate_", med[i])], c(.025, .975))))

t4 <- data.frame(
  Feedback = cond_names[arm + 1], Mediator = med,
  `a, H&S` = c("1.32", "1.58", "0.36", "0.45"), `a, ours` = f2(a),
  `b, H&S` = c("0.33", "0.33", "0.20", "0.20"), `b, ours` = f2(b),
  `c', H&S` = c("-0.68", "0.37 (sign missing in print)", "0.01", "0.13"), `c', ours` = f2(cd),
  `ab, H&S` = c("0.43 [0.21, 0.69]", "0.51 [0.25, 0.81]", "0.07 [0.01, 0.15]", "0.09 [0.02, 0.18]"),
  `ab, ours` = ci(a * b, ab_ci[, 1], ab_ci[, 2]),
  check.names = FALSE, row.names = NULL)
kable(t4, caption = paste("Table 2. Table 4 of Hurst and Sintov (2022, p. 9) and our reproduction.",
                          "a = feedback to mediator, b = mediator to donation, c' = direct effect, ab = indirect effect [95% CI]"))
```

</details>

| Feedback | Mediator | a, H&S | a, ours | b, H&S | b, ours | c’, H&S | c’, ours | ab, H&S | ab, ours |
|:---|:---|:---|:---|:---|:---|:---|:---|:---|:---|
| Experienced negative feedback | guilt | 1.32 | 1.31 | 0.33 | 0.33 | -0.68 | -0.67 | 0.43 \[0.21, 0.69\] | 0.43 \[0.21, 0.69\] |
| Anticipated negative feedback | guilt | 1.58 | 1.56 | 0.33 | 0.33 | 0.37 (sign missing in print) | -0.36 | 0.51 \[0.25, 0.81\] | 0.52 \[0.25, 0.81\] |
| Experienced positive feedback | pride | 0.36 | 0.36 | 0.20 | 0.20 | 0.01 | 0.02 | 0.07 \[0.01, 0.15\] | 0.07 \[0.02, 0.16\] |
| Anticipated positive feedback | pride | 0.45 | 0.44 | 0.20 | 0.20 | 0.13 | 0.14 | 0.09 \[0.02, 0.18\] | 0.09 \[0.02, 0.18\] |

Table 2. Table 4 of Hurst and Sintov (2022, p. 9) and our reproduction.
a = feedback to mediator, b = mediator to donation, c’ = direct effect,
ab = indirect effect \[95% CI\]

Our estimates differed from the printed estimates by at most 0.02. Our
coding of the data therefore matched the coding of Hurst and Sintov. In
the printed Table 4, the direct effect of anticipated negative feedback
lacks its minus sign. Our estimate of this effect was -0.36.

# Control vs. experienced negative feedback

Our studies compare control with experienced negative feedback. We
therefore estimated the effects of experienced negative feedback in
these two conditions alone, with the same five covariates. Experienced
guilt, experienced pride and the continuous covariates were z-scored
across the two conditions. The effects on donation were converted from
log-odds to Cohen’s *d* (`effectsize::oddsratio_to_d(log = TRUE)`). The
indirect effect through experienced guilt came from PROCESS model 4 with
experienced guilt and experienced pride as parallel mediators and 5,000
bootstrap samples. It is reported in log-odds.

<details class="code-fold">
<summary>Show the code</summary>

``` r
two <- all5[all5$cond %in% c(0, 1), ]
two$feedback <- two$cond                              # 1 = experienced negative feedback, 0 = control
for (v in c("guilt", "pride", "eid", "age", "politics", "education"))
  two[[paste0(v, "_z")]] <- as.numeric(scale(two[[v]]))
covs_z <- "eid_z + gender + age_z + politics_z + education_z"

m1 <- lm(as.formula(paste("guilt_z ~ feedback +", covs_z)), data = two)
m2 <- glm(as.formula(paste("donate ~ feedback +", covs_z)), family = binomial, data = two)
m3 <- glm(as.formula(paste("donate ~ feedback + guilt_z + pride_z +", covs_z)), family = binomial, data = two)
lo_d <- function(x) oddsratio_to_d(x, log = TRUE)

boot_two <- process(data = two, y = "donate", x = "feedback", m = c("guilt", "pride"), cov = covs,
                    model = 4, boot = 5000, seed = 2000000, save = 1, progress = 0, outscreen = 0)
a2 <- coef(lm(as.formula(paste("guilt ~ feedback +", f_cov)), data = two))[["feedback"]]
b2 <- coef(glm(as.formula(paste("donate ~ feedback + guilt + pride +", f_cov)), family = binomial, data = two))[["guilt"]]
ab2_ci <- quantile(boot_two$guilt_feedback * boot_two$donate_guilt, c(.025, .975))

res_two <- data.frame(
  Effect = c("Experienced negative feedback on experienced guilt",
             "Experienced negative feedback on donation",
             "Experienced guilt on donation (adjusted for feedback and pride)",
             "Indirect effect of experienced negative feedback on donation through experienced guilt"),
  Scale = c("d", "d", "d", "log-odds"),
  est = c(coef(m1)[["feedback"]], lo_d(coef(m2)[["feedback"]]), lo_d(coef(m3)[["guilt_z"]]), a2 * b2),
  lo  = c(confint(m1)["feedback", 1], lo_d(confint.default(m2)["feedback", 1]),
          lo_d(confint.default(m3)["guilt_z", 1]), ab2_ci[[1]]),
  hi  = c(confint(m1)["feedback", 2], lo_d(confint.default(m2)["feedback", 2]),
          lo_d(confint.default(m3)["guilt_z", 2]), ab2_ci[[2]]))
don <- 100 * tapply(two$donate, two$feedback, mean)

kable(data.frame(res_two[, 1:2], `Estimate [95% CI]` = ci(res_two$est, res_two$lo, res_two$hi), check.names = FALSE),
      caption = sprintf("Table 3. Control vs. experienced negative feedback, N = %d, five covariates", nrow(two)))
```

</details>

| Effect | Scale | Estimate \[95% CI\] |
|:---|:---|:---|
| Experienced negative feedback on experienced guilt | d | 1.10 \[0.93, 1.26\] |
| Experienced negative feedback on donation | d | -0.27 \[-0.51, -0.02\] |
| Experienced guilt on donation (adjusted for feedback and pride) | d | 0.27 \[0.11, 0.43\] |
| Indirect effect of experienced negative feedback on donation through experienced guilt | log-odds | 0.53 \[0.21, 0.91\] |

Table 3. Control vs. experienced negative feedback, N = 388, five
covariates

In the control condition, 43.0% of participants donated. After
experienced negative feedback, 32.8% donated. With the five covariates,
experienced negative feedback lowered donation, *d* = -0.27, 95% CI
\[-0.51, -0.02\]. This drop in donation after the guilt manipulation is
the phenomenon that our studies replicate. Experienced negative feedback
raised experienced guilt, *d* = 1.10, 95% CI \[0.93, 1.26\].
Participants with more experienced guilt donated more often, *d* = 0.27,
95% CI \[0.11, 0.43\]. This association comes from measured guilt, not
from manipulated guilt, so it is not by itself the causal effect of
guilt on donation. The indirect effect through experienced guilt was
positive, *ab* = 0.53, 95% CI \[0.21, 0.91\] in log-odds. The indirect
effect and the total effect therefore pointed in opposite directions.

# Prior effect sizes

Table 1 of our manuscript reports two prior effect sizes from these
data, one for MC1 and one for E3. Both use the scale of our analysis.
Experienced guilt was divided by its standard deviation pooled within
the two conditions, so that each coefficient is a Cohen’s *d*.
Environmental self-identity (EID) was z-scored. Both models had no
covariates, as in our models of MC1 and E3.

- **MC1.** The effect of experienced negative feedback on experienced
  guilt.
- **E3.** The interaction of experienced negative feedback with EID on
  experienced guilt. The coefficient β is the change in the effect of
  the feedback, in *d*, per SD of EID.

<details class="code-fold">
<summary>Show the code</summary>

``` r
two$guilt_d <- two$guilt / sigma(lm(guilt ~ factor(feedback), data = two))   # pooled within-group SD
two$eid_zs  <- as.numeric(scale(two$eid))
m_mc1 <- lm(guilt_d ~ feedback, data = two)
m_e3  <- lm(guilt_d ~ feedback * eid_zs, data = two)
priors <- data.frame(
  Test = c("MC1", "E3"),
  Effect = c("Experienced negative feedback on experienced guilt (d)",
             "Experienced negative feedback x EID on experienced guilt (β)"),
  est = c(coef(m_mc1)[["feedback"]], coef(m_e3)[["feedback:eid_zs"]]),
  lo  = c(confint(m_mc1)["feedback", 1], confint(m_e3)["feedback:eid_zs", 1]),
  hi  = c(confint(m_mc1)["feedback", 2], confint(m_e3)["feedback:eid_zs", 2]))
kable(data.frame(priors[, 1:2], `Estimate [95% CI]` = ci(priors$est, priors$lo, priors$hi), check.names = FALSE),
      caption = sprintf("Table 4. Prior effect sizes, N = %d, no covariates", nrow(two)))
```

</details>

| Test | Effect | Estimate \[95% CI\] |
|:---|:---|:---|
| MC1 | Experienced negative feedback on experienced guilt (d) | 1.30 \[1.10, 1.50\] |
| E3 | Experienced negative feedback x EID on experienced guilt (β) | 0.34 \[0.15, 0.54\] |

Table 4. Prior effect sizes, N = 388, no covariates

**MC1.** Experienced negative feedback raised experienced guilt by *d* =
1.30, 95% CI \[1.10, 1.50\]. This value is larger than the value in
Table 3 because the two tables use different standard deviations. Table
3 divides by the standard deviation across both conditions, which
includes the difference between the conditions. Table 4 divides by the
standard deviation within the conditions.

**E3.** Per SD of EID, the effect of experienced negative feedback on
experienced guilt changed by β = 0.34, 95% CI \[0.15, 0.54\].
Participants with a stronger environmental self-identity reacted to the
feedback with more experienced guilt.

# Saved results

<details class="code-fold">
<summary>Show the code</summary>

``` r
out <- rbind(data.frame(Section = "Two conditions", Effect = res_two$Effect, Scale = res_two$Scale,
                        estimate = res_two$est, ci_low = res_two$lo, ci_high = res_two$hi),
             data.frame(Section = "Priors", Effect = priors$Effect,
                        Scale = c("d", "beta"), estimate = priors$est, ci_low = priors$lo, ci_high = priors$hi))
out[, 4:6] <- round(out[, 4:6], 2)
write.csv(out, file.path(here, "reanalysis_results.csv"), row.names = FALSE)
```

</details>

The estimates of Tables 3 and 4 were saved in `reanalysis_results.csv`.
The file holds results only, no individual data.

# Software

<details class="code-fold">
<summary>Show the code</summary>

``` r
kable(data.frame(Software = c("R", "effectsize", "knitr", "PROCESS for R"),
                 Version = c(paste(R.version$major, R.version$minor, sep = "."),
                             as.character(packageVersion("effectsize")),
                             as.character(packageVersion("knitr")), "see process.R")),
      caption = "Table 5. Software")
```

</details>

| Software      | Version       |
|:--------------|:--------------|
| R             | 4.5.2         |
| effectsize    | 1.0.2         |
| knitr         | 1.51          |
| PROCESS for R | see process.R |

Table 5. Software

**References**

Hayes, A. F. (2022). *Introduction to mediation, moderation, and
conditional process analysis: A regression-based approach* (3rd ed.).
Guilford Press.

Hurst, K. F., & Sintov, N. D. (2022). Guilt consistently motivates
pro-environmental outcomes while pride depends on context. *Journal of
Environmental Psychology, 80*, 101776.
https://doi.org/10.1016/j.jenvp.2022.101776
