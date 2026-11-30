# Replication of Acemoglu, Johnson, Robinson and Yared (2008), "Income and Democracy"


## Paper

Acemoglu, D., S. Johnson, J. A. Robinson and P. Yared (2008). "Income and Democracy."
*American Economic Review*, 98(3), 808–842. https://doi.org/10.1257/aer.98.3.808

Original replication package (data and Stata code):
https://openicpsr.org/openicpsr/project/113251/version/V1/view

## How to reproduce the results

1. Install Stata 19.
2. Download or clone this repository.
3. Open `main.do` in Stata. If you did not open it by double-clicking, set the
   path to the repository folder in the `cd` line at the top.
4. Run `main.do`. It installs the required package `estout` if missing and runs
   all scripts in order. Runtime: under one minute.

`main.do` creates the folder `output/` and writes all tables and figures there.

## Folder structure

```
ajry2008-income-democracy-replication/
├── README.md
├── main.do                       Master file: runs everything in order
├── code/
│   ├── 01_table_replication.do   Table 1 of the report
│   └── 02_figures.do             Figures 1 and 2 of the report
└── data/
    └── Income-and-Democracy-Data-AER-adjustment-data.xlsx
```

## Which script produces which output

| Report | Script | Output file | Original paper |
|---|---|---|---|
| Table 1 | `code/01_table_replication.do` | `output/tables/ajry_iv_checks_table.tex` | Table 2 (cols 1–2), Table 5 (cols 5, 7, 9), Table 6 (cols 5, 7) |
| Figure 1 | `code/02_figures.do` | `output/figures/ajry_figure1.pdf` | Figure 1 |
| Figure 2 | `code/02_figures.do` | `output/figures/ajry_figure6.pdf` | Figure 6 |

## Data

`data/Income-and-Democracy-Data-AER-adjustment-data.xlsx` is the data file
"Income and Democracy Data AER Adjustments.xls" from the original replication package.
We converted it from .xls to .xlsx and removed the authors' Stata commands that were
embedded in the worksheets as text boxes; the data values are unchanged.
The sheets used are `5 Year Panel` (Table 1), `F1` (Figure 1) and `500 Year Panel` (Figure 2).

Copyright 2008 American Economic Association. The data are licensed under the
Creative Commons Attribution 4.0 International License
(https://creativecommons.org/licenses/by/4.0/).

## Differences from the original code

- IV regressions use `ivregress 2sls ..., small` instead of the outdated `ivreg`;
  the option `small` reproduces the authors' finite-sample standard errors.
- First stages are estimated explicitly so they can be shown in Panel B of Table 1.
- Figure 2 is built from the `500 Year Panel` sheet so that the reported standard
  error is clustered as in the paper.

All coefficients, standard errors and sample sizes in Table 1 match the published results.
