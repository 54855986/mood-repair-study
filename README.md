# Replication and Extension of Hurst and Sintov (2022, Study 2)

This repository contains the analysis code, the power simulations, and the results of two studies. Both use the guilt induction of Hurst and Sintov (2022, Study 2), in which participants receive negative feedback about the carbon footprint of a company they voted to support.

- **Study 1** tested whether the guilt induction raises the motivation to repair one's mood and whether the promise of feeling better soon weakens that motivation. Four conditions (control, guilt induction only, neutral promise, relief promise), N = 1,000.
- **Study 2** is a preregistered very close replication and extension of Hurst and Sintov (2022, Study 2).

**Status:** in preparation. The reports run on simulated data. The preregistrations, materials, and data will be added here.

## Contents

| Folder | File | What it contains |
|---|---|---|
| `study_1/` | `study1_analysis.qmd` | Analysis report (Quarto). Runs on simulated data until a data file is set |
| | `study1_analysis.html` | The rendered report, readable in any browser |
| | `study1_analysis.R` | The same analysis as a plain R script, extracted from the report |
| | `study1_power.R` | Power simulation (5,000 simulated studies per setting) |
| | `study1_power_results.csv` | Results of the power simulation, read by the report |
| | `study1_results*.csv` | Results of the analysis (main, sensitivity, exploratory) |
| `study_1/tables/` | `table1_design.md` | Table 1, the design table (questions, hypotheses, sampling, analyses, interpretations) |
| | `table2_deviations.md` | Table 2, the deviations from Hurst and Sintov (2022, Study 2) |
| `study_1/figures/` | `figure_flow.png` | Figure 1, the order of the survey steps in the four conditions |
| | `figure_flow.R` | The R script that draws Figure 1 |
| `study_2/reanalysis/` | | Reanalysis of the original data of Hurst and Sintov (2022, Study 2) |
| `study_2/power_analysis/` | | Power simulation for Study 2 |
| `study_2/preregistered_analysis/` | | Preregistered analysis for Study 2, tested on simulated data |

## Viewing the Results

Open `study_1/study1_analysis.html` in a browser. It contains the text, the code, the tables, and the figures.

## Running the Code

The analyses run in R (version 4.5 or later).

1. Install the R packages `ggplot2`, `knitr`, and `rmarkdown`. Study 2 also needs `effectsize`, `MASS`, and `patchwork`.
2. **Study 1.** Open `study_1/study1_analysis.qmd` in RStudio and click **Render**. The report reads the saved power results and renders in a few seconds. To rerun the power simulation, run `study1_power.R` first (about one minute).
3. **Study 2.** The Study 2 scripts use PROCESS for R (Hayes). Download it from https://www.processmacro.org. PROCESS is not included here, because its license does not allow redistribution.

## Original Study

Hurst, K. F., & Sintov, N. D. (2022). Guilt consistently motivates pro-environmental outcomes while pride depends on context. *Journal of Environmental Psychology, 80*, 101776. https://doi.org/10.1016/j.jenvp.2022.101776

## License

The materials in this repository are licensed under the Creative Commons Attribution-ShareAlike 4.0 International License (CC BY-SA 4.0).

## Contact

Ewa Duda, Department of Sociology, Faculty of Social Sciences, Charles University, Prague (54855986@fsv.cuni.cz)
