# Replication and Extension of Hurst and Sintov (2022, Study 2)

This repository contains the analysis code, the power simulation, and the results of a study that used the guilt manipulation of Hurst and Sintov (2022, Study 2), in which participants receive negative feedback about the carbon footprint of a company they voted to support. It tested whether the guilt manipulation raises the motivation to repair one's mood and whether the promise of feeling better soon weakens that motivation. Four conditions (neutral control, Guilt only, Guilt and Neutral promise, Guilt and Relief promise), N = 1,000.

**Status:** in preparation. The reports run on simulated data. The preregistration and the data will be added here.

## Contents

| Folder | File | What it contains |
|---|---|---|
| `study_1/analysis/main_analysis/` | **[`study1_analysis.md`](study_1/analysis/main_analysis/study1_analysis.md)** | **The analysis report, readable on GitHub** |
| | `study1_analysis.qmd` | The analysis code (Quarto). It computes the results and renders the report. It runs on simulated data until a data file is set |
| | `study1_results*.csv` | Results of the analysis (main, sensitivity, exploratory) |
| `study_1/analysis/power_analysis/` | **[`study1_power.md`](study_1/analysis/power_analysis/study1_power.md)** | **The power analysis report, readable on GitHub** |
| | `study1_power.qmd` | The power analysis code (Quarto). It computes the power and renders the report |
| | `study1_power_results.csv` | Results of the power simulation (5,000 simulated studies per setting) |
| `study_1/analysis/reanalysis_hurst_sintov_study_2/` | **[`reanalysis_hurst_sintov_2022.md`](study_1/analysis/reanalysis_hurst_sintov_study_2/reanalysis_hurst_sintov_2022.md)** | **The reanalysis report of the original data of Hurst and Sintov (2022, Study 2), readable on GitHub** |
| | `reanalysis_hurst_sintov_2022.qmd` | The reanalysis code (Quarto). It computes the results and renders the report. The original data are not included |
| | `reanalysis_results.csv` | Results of the reanalysis |
| `study_1/supplementary_materials/tables/` | `table1_design.md` | Table 1, the design table (questions, hypotheses, sampling, analyses, interpretations) |
| | `table2_deviations.md` | Table 2, the deviations from Hurst and Sintov (2022, Study 2) |
| `study_1/supplementary_materials/figures/` | `figure_flow.png` | Figure 1, the order of the survey steps in the four conditions |
| | `figure_flow.R` | The R script that draws Figure 1 |
| `study_1/supplementary_materials/appendixes/` | `appendix_a_measured_variables.md` | Appendix A, the exact wording of every measure |
| | `appendix_b_manipulated_variables.md` | Appendix B, the exact wording of the guilt manipulation and the promise |
| | `appendix_c_text_version_questionnaire_masked.pdf` | Appendix C, the text version of the questionnaire, with the names of the authors and their institution masked for review |
| | `codebook.md` | The codebook, every column of the LimeSurvey data export with its question and answer codes |
| `study_1/supplementary_materials/stimuli_pictures/` | eight `.jpg` files | The pictures of the picture task, from the Open Affective Standardized Image Set (OASIS) |

## Viewing the Results

Open [`study1_analysis.md`](study_1/analysis/main_analysis/study1_analysis.md) (the analysis), [`study1_power.md`](study_1/analysis/power_analysis/study1_power.md) (the power analysis) and [`reanalysis_hurst_sintov_2022.md`](study_1/analysis/reanalysis_hurst_sintov_study_2/reanalysis_hurst_sintov_2022.md) (the reanalysis) on GitHub. Each report shows the text and the tables. The code is folded under "Show the code".

## Running the Code

The analyses run in R (version 4.5 or later).

1. Install the R packages `knitr`, `rmarkdown`, and `ggplot2`. The reanalysis also needs `effectsize`.
2. **Analysis and power.** Open `study1_analysis.qmd` or `study1_power.qmd` in RStudio and click **Render**. The power report reads the saved simulation results and renders in a few seconds. To rerun the power simulation, set `rerun <- TRUE` in `study1_power.qmd`.
3. **Reanalysis.** Hurst and Sintov shared their raw data with us on request. The data are not public, and this repository does not contain them. The report shows only results computed from the data, no individual responses. To rerun the reanalysis, obtain the data file from the authors and set `data_file` in `reanalysis_hurst_sintov_2022.qmd`. The reanalysis also uses PROCESS for R (Hayes). Download it from https://www.processmacro.org and set `process_file`. PROCESS is not included here, because its license does not allow redistribution.

## Original Study

Hurst, K. F., & Sintov, N. D. (2022). Guilt consistently motivates pro-environmental outcomes while pride depends on context. *Journal of Environmental Psychology, 80*, 101776. https://doi.org/10.1016/j.jenvp.2022.101776

## Use of AI

This project used Claude (Anthropic), an AI assistant, as a research assistant. Claude drafted R code for the power analysis, the main analysis and the reanalysis. Claude also tested the online survey, compared the survey with the appendices, and drafted and edited text in the appendices and tables. Ewa Duda designed the study, made every decision, and checked all code, results and text. Ewa Duda takes full responsibility for all content of this repository, including every part that Claude drafted. Claude appears as a contributor because some commits list Claude as a co-author.

## License

The materials in this repository are licensed under the Creative Commons Attribution-ShareAlike 4.0 International License (CC BY-SA 4.0). This license does not cover the eight pictures in `study_1/supplementary_materials/stimuli_pictures/`. These pictures come from the Open Affective Standardized Image Set (OASIS) of Kurdi et al. (2017).

Kurdi, B., Lozano, S., & Banaji, M. R. (2017). Introducing the Open Affective Standardized Image Set (OASIS). *Behavior Research Methods, 49*(2), 457–470. https://doi.org/10.3758/s13428-016-0715-3

## Contact

Ewa Duda, Department of Sociology, Faculty of Social Sciences, Charles University, Prague (54855986@fsv.cuni.cz)
