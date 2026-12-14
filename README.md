# Replication and Extension of Hurst and Sintov (2022, Study 2)

This repository contains the materials, the analysis code, and the power analysis of Study 1. Study 1 uses the guilt manipulation of Hurst and Sintov (2022, Study 2). In this manipulation, participants receive negative feedback about the carbon footprint of a company that they voted to support. Study 1 tests whether the guilt manipulation raises mood repair motivation. It also tests whether the relief promise, the promise of very pleasant pictures, lowers mood repair motivation after the guilt manipulation. Study 1 has four conditions (Neutral control, Guilt only, Guilt and Neutral promise, Guilt and Relief promise) and a planned sample of 1,000 participants.

**Status:** The data have not been collected yet. The analysis report runs on simulated data, so its numbers are not findings. The preregistration and the data will be added here.

## Contents

| Folder | File | What it contains |
|---|---|---|
| `study_1/analysis/main_analysis/` | **[`study1_analysis.md`](study_1/analysis/main_analysis/study1_analysis.md)** | **The analysis report, readable on GitHub** |
| | `study1_analysis.qmd` | The analysis code (Quarto). It computes the results and renders the report. It runs on simulated data until `data_file` is set in its first code chunk |
| `study_1/analysis/power_analysis/` | **[`study1_power.md`](study_1/analysis/power_analysis/study1_power.md)** | **The power analysis report, readable on GitHub** |
| | `study1_power.qmd` | The power analysis code (Quarto). It computes the power and renders the report |
| | `study1_power_results.csv` | Results of the power simulation (5,000 simulated studies per total N). The power report reads this file |
| `study_1/analysis/reanalysis_hurst_sintov_study_2/` | **[`reanalysis_hurst_sintov_2022.md`](study_1/analysis/reanalysis_hurst_sintov_study_2/reanalysis_hurst_sintov_2022.md)** | **The reanalysis report of the original data of Hurst and Sintov (2022, Study 2), readable on GitHub** |
| | `reanalysis_hurst_sintov_2022.qmd` | The reanalysis code (Quarto). It computes the results and renders the report. The original data are not included |
| `study_1/supplementary_materials/tables/` | `table1_design.md` | Table 1, the design table (questions, hypotheses, sampling, analyses, interpretations) |
| | `table2_deviations.md` | Table 2, the deviations from Hurst and Sintov (2022, Study 2) |
| `study_1/supplementary_materials/figures/` | `figure_flow.png` | Figure 1, the order of the survey steps in the four conditions |
| | `figure_flow.R` | The R script that draws Figure 1 |
| `study_1/supplementary_materials/appendixes/` | `appendix_a_measured_variables.md` | Appendix A, the exact wording of every measure |
| | `appendix_b_manipulated_variables.md` | Appendix B, the exact wording of the guilt manipulation and of the two promises (neutral and relief) |
| | `appendix_c_text_version_questionnaire_masked.pdf` | Appendix C, the text version of the questionnaire, with the names of the authors and their institution masked for review |
| | `codebook.md` | The codebook, every column of the LimeSurvey data export with its question and answer codes |
| `study_1/supplementary_materials/stimuli_pictures/` | eight `.jpg` files | The four neutral and four pleasant pictures that participants in the two promise conditions saw at the end of the study, from the Open Affective Standardized Image Set (OASIS) |

## Viewing the Results

Open [`study1_analysis.md`](study_1/analysis/main_analysis/study1_analysis.md) (the analysis), [`study1_power.md`](study_1/analysis/power_analysis/study1_power.md) (the power analysis) and [`reanalysis_hurst_sintov_2022.md`](study_1/analysis/reanalysis_hurst_sintov_study_2/reanalysis_hurst_sintov_2022.md) (the reanalysis) on GitHub. Each report shows the text, the tables, and the figures. The code that computes the results is folded under "Show the code". The code that draws the tables and figures is only in the `.qmd` files.

## Running the Code

The analyses run in R (version 4.5 or later) and RStudio, which includes Quarto.

1. Install the R packages `knitr`, `rmarkdown`, and `ggplot2`. The reanalysis also needs `effectsize`.
2. **Analysis and power.** Open `study1_analysis.qmd` or `study1_power.qmd` in RStudio and click **Render**. The power report reads the saved simulation results and renders in a few seconds. To rerun the power simulation (about one minute), set `rerun <- TRUE` in `study1_power.qmd`. To analyse the real data, save the LimeSurvey export (a CSV file with answer codes) in the folder of `study1_analysis.qmd` and set `data_file` to its file name.
3. **Reanalysis.** Hurst and Sintov shared their raw data with us on request. The data are not public, and this repository does not contain them. The report shows only results computed from the data, no individual responses. To rerun the reanalysis, obtain the data file from the authors and set `data_file` in `reanalysis_hurst_sintov_2022.qmd`. The reanalysis also uses PROCESS for R (Hayes). Download it from https://www.processmacro.org and set `process_file` in `reanalysis_hurst_sintov_2022.qmd`. PROCESS is not included here, because its license does not allow redistribution.

## Original Study

Hurst, K. F., & Sintov, N. D. (2022). Guilt consistently motivates pro-environmental outcomes while pride depends on context. *Journal of Environmental Psychology, 80*, 101776. https://doi.org/10.1016/j.jenvp.2022.101776

## Use of AI

This project used Claude (Anthropic), an AI assistant, as a research assistant. Claude drafted R code for the power analysis, the main analysis and the reanalysis. Claude also tested the online survey, compared the survey with the appendices, and drafted and edited text in the appendices, the tables, and the reports. Ewa Duda designed the study, made every decision, and checked all code, results and text. Ewa Duda takes full responsibility for all content of this repository, including every part that Claude drafted. GitHub lists Claude among the contributors, because some commit messages name Claude as a co-author of that commit. This listing does not make Claude an author of the study.

## License

The materials in this repository are licensed under the Creative Commons Attribution-ShareAlike 4.0 International License (CC BY-SA 4.0). This license does not cover the eight pictures in `study_1/supplementary_materials/stimuli_pictures/`. These pictures come from the Open Affective Standardized Image Set (OASIS) of Kurdi et al. (2017).

Kurdi, B., Lozano, S., & Banaji, M. R. (2017). Introducing the Open Affective Standardized Image Set (OASIS). *Behavior Research Methods, 49*(2), 457–470. https://doi.org/10.3758/s13428-016-0715-3

## Contact

Ewa Duda, Department of Sociology, Faculty of Social Sciences, Charles University, Prague (54855986@fsv.cuni.cz)
