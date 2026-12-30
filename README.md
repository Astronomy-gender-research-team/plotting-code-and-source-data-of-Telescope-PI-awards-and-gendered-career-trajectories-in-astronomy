# Reproducing the astronomy figures

The R scripts and original Origin artwork reproduce Figures 1–4 and Extended Data Figures 1–6 from the 53 Excel workbooks in the accompanying Source Data release. They use the reported estimates and confidence intervals directly. The workflow starts after model fitting and matching.

## Setup

Use R with Cairo and TIFF support. The scripts were tested with R 4.5.3, ggplot2 4.0.2, gridExtra 2.3, readxl 1.4.5 and scales 1.4.0. The grid package ships with R.

Install the five additional packages in R if needed.

```r
install.packages(c("ggplot2", "gridExtra", "readxl", "scales", "png"))
```

The repository includes 53 workbooks in `source data/` alongside `run_all.R`. Keep the original spelling and capitalization. Rendered files are excluded from Git.

```text
run_all.R
R/
  common.R
  fig1.R ... fig4.R
  EDfig1.R ... EDfig6.R
source data/
  fig1a.xlsx
  ...
  EDfig6h.xlsx
```

## Run

From the repository root, run all figures with

```sh
Rscript --vanilla run_all.R
```

To generate only selected figures, pass their identifiers.

```sh
Rscript --vanilla run_all.R fig1 fig4 EDfig6
```

In an interactive R session, use `source("run_all.R", encoding = "UTF-8")` for the full set.

Each figure produces one single-page PDF and one 600 dpi LZW-compressed TIFF in `figure/`. A full run produces 20 files. Running again replaces the selected outputs. Input workbooks are only read.

## Workbook map

Each panel uses the first sheet of the workbook with the same identifier. For example, panel **f** of Extended Data Figure 6 reads `EDfig6f.xlsx`. The entry script checks the expected row count for each panel. Shared plotting functions and category checks are in `R/common.R`.

| Script | Panels | Content |
| --- | --- | --- |
| `fig1.R` | a–d | Active astronomers, career stages, transitions and exit probabilities |
| `fig2.R` | a–c | First PI-award rates, rate differences and programme size |
| `fig3.R` | a–f | Citation rate and publication output around the first award |
| `fig4.R` | a–c | Changes in exit probability around the first award |
| `EDfig1.R` | a–e | Entry cohorts, destinations and exit odds ratios |
| `EDfig2.R` | a–h | Career stages and exit probabilities by domain |
| `EDfig3.R` | a–f | First awards, programme-size distributions and repeat awards |
| `EDfig4.R` | a–d | Programme size and balancing specifications |
| `EDfig5.R` | a–f | Changes by authorship role |
| `EDfig6.R` | a–h | Changes by astronomy domain |

## Plotting conventions

- Columns ending in `_pct` contain percentages. Figure 2a–b uses rates per 100 eligible astronomer-years. Figure 2c uses percentile points. Figure 4 uses percentage points throughout.
- Figure 1c was created in Origin. The source workbook is source data/fig1c.xlsx. The editable project is retained separately. The script uses Origin/fig1c.png, a full-resolution lossless conversion of the original TIFF. R checks the workbook and places the existing artwork. To change panel c, update the Sankey diagram in Origin, export the graph without the panel letter and replace the PNG before running the script.
- Figures 3 and 4 include the reference year −1. The two reported post-award windows are years 1–5 and 6–10.
- Extended Data Figure 2 derives the text annotations from the reported predictions. Extended Data Figure 3 computes violin densities and box plots from the supplied observations.
- Long programme labels in Extended Data Figure 4 wrap across two lines. Text spacing can vary with the graphics device and available fonts.


