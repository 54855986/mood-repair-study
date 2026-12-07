# Replication and Extension of Hurst and Sintov (2022, Study 2)

This repository contains the analysis code, the power simulation, and the results of Study 1. Study 1 used the guilt induction of Hurst and Sintov (2022, Study 2), in which participants receive negative feedback about the carbon footprint of a company they voted to support. It tested whether the guilt induction raises the motivation to repair one's mood and whether the promise of feeling better soon weakens that motivation. Four conditions (control, guilt induction only, neutral promise, relief promise), N = 1,000.

**Status:** in preparation. The reports run on simulated data. The preregistration, materials, and data will be added here.

## Contents

| Folder | File | What it contains |
|---|---|---|
| `study_1/` | **`study1_analysis.md`** | **The rendered report, readable on GitHub** (figures in `study1_analysis_files/`) |
| | `study1_analysis.qmd` | The report source (Quarto). Runs on simulated data until a data file is set |
| | `study1_analysis.html` | The rendered report as one web page, to download and open in a browser |
| | `study1_analysis.R` | The same analysis as a plain R script, extracted from the report |
| | **`study1_power.md`** | **The rendered power analysis, readable on GitHub** (figure in `study1_power_files/`) |
| | `study1_power.qmd` | The power analysis source (Quarto), with its `.html` and `.R` versions |
| | `study1_power_results.csv` | Results of the power simulation (5,000 simulated studies per setting), read by both reports |
| | `study1_results*.csv` | Results of the analysis (main, sensitivity, exploratory) |
| `study_1/tables/` | `table1_design.md` | Table 1, the design table (questions, hypotheses, sampling, analyses, interpretations) |
| | `table2_deviations.md` | Table 2, the deviations from Hurst and Sintov (2022, Study 2) |
| `study_1/figures/` | `figure_flow.png` | Figure 1, the order of the survey steps in the four conditions |
| | `figure_flow.R` | The R script that draws Figure 1 |
| `study_1/reanalysis/` | `reanalysis_hurst_sintov_2022.R` | Reanalysis of the original data of Hurst and Sintov (2022, Study 2) |
| | `reanalysis_results.csv` | Results of the reanalysis |

## Viewing the Results

Open [`study1_analysis.md`](study1_analysis.md) (the analysis) and [`study1_power.md`](study1_power.md) (the power analysis) on GitHub. The same reports are also in `study_1/`. It shows the text, the tables, and the figures. The code is in the `.qmd` and `.R` files. The `.html` version also shows the code. Download it and open it in a browser.

## Running the Code

The analyses run in R (version 4.5 or later).

1. Install the R packages `ggplot2`, `knitr`, and `rmarkdown`. The reanalysis also needs `effectsize`.
2. **Study 1.** Open `study_1/study1_analysis.qmd` in RStudio and click **Render** for the `.html` version. For the GitHub version, run `quarto render study1_analysis.qmd --to gfm` in the `study_1` folder. The report reads the saved power results and renders in a few seconds. To rerun the power simulation, set `rerun <- TRUE` in `study1_power.qmd` and render it (about one minute).
3. **Reanalysis.** The reanalysis uses PROCESS for R (Hayes). Download it from https://www.processmacro.org. PROCESS is not included here, because its license does not allow redistribution.

## Original Study

Hurst, K. F., & Sintov, N. D. (2022). Guilt consistently motivates pro-environmental outcomes while pride depends on context. *Journal of Environmental Psychology, 80*, 101776. https://doi.org/10.1016/j.jenvp.2022.101776

## License

The materials in this repository are licensed under the Creative Commons Attribution-ShareAlike 4.0 International License (CC BY-SA 4.0).

## Contact

Ewa Duda, Department of Sociology, Faculty of Social Sciences, Charles University, Prague (54855986@fsv.cuni.cz)
