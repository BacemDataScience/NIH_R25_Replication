# Beyond Annual Budgets: Real Funding and Continuation Timing in NIH Research Education (R25)

Replication package, release candidate v1.0.0. Frozen NIH award extract dated 2026-12-16.

Authors: Ghazoua Ouerghi, Dhekra Ben Amara (equal first contributors), and Bacem Saada. Final metadata and publication permission should be confirmed by the coauthors.

## Reproduce the analysis

Open `Run_All.R` in RStudio and select Source. Alternatively, from the extracted repository:

```sh
Rscript Run_All.R
```

R 4.5.0 was used for the original analysis. All analytical scripts use base R. No package installation, internet connection, API key or Git account is needed to run the analysis. The wrapper runs the two original R scripts in a fresh directory under `reproduction/`. It verifies the six input CSVs, rebuilds all seven figures and both manuscript tables, writes detailed results and checks the archived numerical results. It leaves the distributed inputs and figures unchanged. Read the path and completion message printed in the console. The ZIP builder may use the optional R package `zip` on Windows.

## Repository contents

| Path | Contents |
| --- | --- |
| `Make_NIH_R25_Figures.R` | Original standalone R analysis and plotting code with frozen CSVs embedded (unaltered). |
| `NIH_R25_Timing_Check.R` | Original R script for the additional fixed-month continuation cohort analysis (unaltered). |
| `Run_All.R` | Runs both original scripts, exports their results and checks the archived numerical outputs. |
| `Create_NIH_R25_Release.R` | Generates a new local GitHub repository folder and a verified ZIP suitable for Zenodo upload. No publication or network API calls. |
| `data/` | Six frozen CSV inputs including the original selected records from NIH RePORTER. |
| `results/` | All supporting numerical outputs, original session and timing, title rules and five added fixed-cohort tables. |
| `tables/` | Both formatted manuscript tables and units. |
| `figures/` | Seven original color panels used in the manuscript, captioned presentation versions and monochrome print panels. |
| `NIH_R25_All_Figures.pdf` | Original seven-page collection of captioned color figures. |
| `sources/` | Citation/source links, original policy evidence matrix, revised manuscript bibliography, five-page archived federal TAGGS excerpt. |
| `Analysis_guide.md` | Input definitions, approach, financial units, limitations and checks. |
| `Display_crosswalk.csv` | Map from tables, figures and the new result paragraphs to underlying output files. |
| `MANIFEST.csv` | File sizes and MD5 of archived files, excluding the manifest itself. |

NIH RePORTER data cover FY2014–2026 and 10,422 R25 award actions after two nested-record exclusions; UE5 records are retained for sensitivity checks. The analysis distinguishes the dates of recorded notices and budget starts. The value of awards with late notices is the full nominal commitment, not observed cash delayed. A positive interval measures late notice relative to the reported budget start. The 290-project cohort includes observed Type 5 records in FY2024–2026 with a constant budget-start month. It is conditional on continued funding. The design is descriptive and cannot isolate the effects of concurrent policy changes.

The source data and original figures are the exact archived files used for the revised manuscript. The additional results in files 33–37 come from the original timing-check script. The generated tables can be checked independently against the record identifiers in the CSVs. Figures regenerated on different systems may have font or PDF metadata differences. The public archive excludes private review worksheets, manuscripts, tracked changes, author emails and title-page details. The policy evidence matrix is a preliminary documentary synthesis without completed independent human coding.

## Data sources

- NIH RePORTER: https://reporter.nih.gov/ and https://api.reporter.nih.gov/v2/projects/search
- CPI-U (BLS via FRED, CPIAUCNS): https://fred.stlouisfed.org/data/CPIAUCNS
- HHS TAGGS December 4, 2026 report, pp. 53–57: https://taggs.hhs.gov/content/Data/HHS_Grants_Terminated.pdf (the live file may change; see archived excerpt).
- GAO and NIH multiyear funding series: see `sources/References.csv` and `Analysis_guide.md`.

Live retrieval can revise records. The analyses deliberately use frozen bytes. See `DATA_RIGHTS.md` for source attribution and proposed publication licenses.

## Release and citation

Version v1.0.0 is a candidate for coauthor review. The GitHub location and Zenodo DOI have not yet been assigned. Use `CITATION.cff` for repository citation and `.zenodo.json` for the GitHub release integration. Choose a single Zenodo archival route. See `RELEASE_GUIDE.md` for detailed instructions. Do not claim a public deposit before it is published and its DOI resolves.

AI tools assisted research design, source identification, data extraction, R code, figures and drafting. The archived data and R outputs allow verification. The authors remain responsible for scientific validation, source accuracy, and interpretation.
