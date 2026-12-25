# Clinical SAS Pipeline: Raw Data to SDTM, ADaM, TFLs & QC

An end-to-end clinical trial statistical programming project built in **Base SAS** and **PROC SQL** for a fictional two-arm Phase II study (**DRUGX-001**: Drug X 10 mg vs. Placebo, 32 screened subjects).

> **Note:** All datasets are synthetic. Adverse event terms are illustrative and not MedDRA coded. Datasets contain a foundational subset of CDISC SDTM/ADaM variables for portfolio demonstration.

## Pipeline Workflow
`data/raw/*.csv` → **SDTM** (`DM`, `AE`) → **ADaM** (`ADSL`, `ADAE`) → **TFLs** (Tables, Listing, Figure) → **Independent QC** (`PROC COMPARE`)

| Program | Purpose | Key SAS Procedures / Concepts |
| :--- | :--- | :--- |
| `00_setup.sas` | Paths, options, and permanent libraries | `%LET`, `LIBNAME`, `OPTIONS` |
| `01_sdtm_dm.sas` | SDTM Demographics (`DM`) domain | `INFILE`, `PROC SORT`, `MERGE`, `YRDIF`, ISO 8601 |
| `02_sdtm_ae.sas` | SDTM Adverse Events (`AE`) domain | `MERGE`, Study Day (`AESTDY`), `FIRST.USUBJID` |
| `03_adam_adsl.sas` | ADaM Subject-Level (`ADSL`) dataset | `IF/ELSE`, `INPUT`, `ITTFL`, `SAFFL`, `TRTDURD` |
| `04_adam_adae.sas` | ADaM Adverse Events (`ADAE`) dataset | `MERGE`, Treatment-Emergent Flag (`TRTEMFL`) |
| `05_tables.sas` | Demographics & TEAE tables, SAE listing, SOC figure | `PROC MEANS`, `PROC FREQ`, `PROC SQL`, `PROC REPORT`, `PROC SGPLOT` |
| `06_qc_adsl.sas` | Independent QC validation of `ADSL` | `PROC SQL` (`CASE WHEN`), `PROC COMPARE` |
| `run_all.sas` | Master script executing all programs in sequence | `%INCLUDE` |

Mapping specifications are stored in `specs/` (`sdtm_specs.csv`, `adam_specs.csv`), and pre-calculated verification counts are in `docs/expected_results.md`.

## How to Run (SAS OnDemand for Academics)
1. In SAS Studio, create the folder `clinical-sas-sdtm-adam-tfl` with subfolders `data/raw`, `programs`, and `output`.
2. Upload the CSV files into `data/raw` and the `.sas` scripts into `programs`.
3. Update the `uXXXXXXXX` path in `programs/00_setup.sas` and `programs/run_all.sas` to match your SAS Studio home directory (right-click folder → **Properties** → **Location**).
4. Run `programs/run_all.sas`, verify 0 `ERROR`s / `WARNING`s in the Log, and inspect the `.rtf` outputs generated in `output/`.
