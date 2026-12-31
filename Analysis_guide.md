# Analysis guide

Use README.md and Run_All.R for replication instructions. The numbers below are filename prefixes in the results folder. Dollar amounts are in US dollars. Blank estimates for empty subgroups are unavailable.

## Verify the findings

| Question | Files in results/ | Reading the output |
| --- | --- | --- |
| Which records were excluded? | 00, 29 | Two nested FY2019 amounts of $131,234 and $18,197 sum to the recorded parent supplement. Type 4N stays separate from Type 5. |
| How did real funding change? | 02, 03, 04, 07, 08 | For each period, divide total real dollars by all project-years. Percentage changes in the manuscript use unrounded numbers. |
| Did pandemic-era funding expand? | 07, 10, 28 | The mean number of funded projects rose 8.9% while real dollars per project-year fell 9.2%. Only 17 records carry a COVID response flag. |
| Did a few busy months account for the pattern? | 09, 10, 25 | Results 09 and 10 date Type 1 awards by notice. Result 25 dates Type 5 groups by budget start month. Fiscal years begin in October of the preceding calendar year. |
| Which projects changed the financial total? | 11, 12, 13, 30 | FY2025 real change equals −$68.24M from projects that left, −$4.63M among shared projects, and +$32.16M from arrivals. Some arrivals are returning projects. |
| Was this only a change in recipients? | 14, 15, 16, 17, 24 | The FY2024–25 paired change is 100 × (130 − 28) / 426 = 23.94 percentage points. The three-year sample with stable budget months includes 290 projects. |
| What do late decisions mean financially? | 02, 18 | late_usd is the full nominal value of awards with notices over 30 days after budget start. Result 18 estimates a hypothetical pro rata amount under 30-, 60- and 90-day caps. No drawdown, borrowing or loss is observed. |
| How important was the informatics definition? | 01, 05, 26, 27, title_rules.txt | Compare three title rules and the NIH-defined NLM competition. Check the two missed titles among the 12 new FY2022 grants. |
| How sensitive is the study to the record set? | 06, 21, 22 | UE5, flagged records, specific competitions, and supplements are varied independently. Agency workforce counts and broad NIH totals serve as context. |
| Can the termination list reconstruct an earlier edition? | 31 | For February 28 to April 8, 2025 the first row records the R25 figures from Liu et al. (2025), table 2. The second row recalculates the totals from the archived HHS pages using those action dates. Only the published count can be compared directly without harmonizing balance concepts. |
| How does purchasing power change? | 32 | Result 32 gives the unrounded change underlying table 2 in the inflation-adjusted mean annual funding total, split symmetrically between project count and funding per project. P is the annual count, M is dollars per funded project-year and F is the annual real total. The suffixes 0 and 1 denote the earlier and later periods. |
| Can the run be audited? | 23, sessionInfo.txt | Elapsed time by stage, total, R version, platform and base package details. |

## Manuscript crosswalk

| Display | R output numbers |
| --- | --- |
| Table 1, annual awards | 02 |
| Table 2, change in real funding | 32 |
| Figure 1, investment and funded projects | 02 |
| Figure 2, monthly new awards | 09 and 10 |
| Figure 3, paired changes in timing | 02, 15 and 16 |
| Figure 4, late continuations by budget month | 25 |
| Figure 5, project turnover | 11 |
| Figure 6, workforce and termination balances | 12, 13 and 22 |
| Figure 7, title-based informatics estimates | 01, 05, 26 and 27 |

Numbering retains the original analysis identifiers. The unrelated historical pilot tables 19 and 20 are omitted. Color plots are supplied separately from the print versions in figures/print. Word provides the titles and notes for the latter.

## Read the inputs

- data/nih_education.csv contains 10,638 records and selected fields from RePORTER. There are 10,424 R25 records before exclusions and 214 UE5 records used only for sensitivity analysis. The surviving 10,422 R25 rows represent 2,110 distinct core project numbers, $2,516,823,931 nominal. Each record links to RePORTER.
- **fy** is the reported fiscal year. **appl_id** identifies an award record, **core** links a project through time, **project** is the full grant number and **sub_id** signals a subproject. **activity** is the mechanism. **type** is the award type, read as text. Type 1 is new, Type 2 a renewal, Type 3 a supplement and Type 5 a noncompeting continuation. All other types remain in annual totals.
- **notice** is the recorded date of the award notice. **start** and **end** are the budget period dates. Gap equals notice minus start in days. A positive value means the notice came after the recorded start. Only one Type 5 core-year in the series has a different fiscal year for budget start and award, in FY2019. The recent budget-window analysis is unaffected.
- **usd** is the total award amount. **direct** and **indirect** are the reported components where available. Do not add components to the total. **myf** is the multiyear flag and **covid** lists response flags where recorded. **ic** is the administering institute or center, **org_id** and **org** identify the recipient, **foa** the opportunity, **title** the project title and **url** the record. Titles have normalized whitespace.
- data/query_counts.csv gives page-verified totals from the project API. Queries specify agencies = NIH, activity_codes = R25 by fiscal year, or UE5 for all years together. The page size is 500, sorted by application ID. The endpoint is https://api.reporter.nih.gov/v2/projects/search. The data dictionary is https://api.reporter.nih.gov/documents/Data%20Elements%20for%20RePORTER%20Project%20API_V2.pdf.
- data/price_index.csv contains unadjusted US CPI-U values for September of each year, series CPIAUCNS. Each amount is multiplied by 336.940 and divided by that year's September index. The series measures broad consumer prices. Source table at https://fred.stlouisfed.org/data/CPIAUCNS and September 2026 release at https://www.bls.gov/news.release/archives/cpi_10142026.htm.
- data/taggs_r25.csv comes from HHS TAGGS, December 4, 2026 printed edition, pages 53–57. A dash is preserved as blank. In all 19 such balance cells, the difference between obligations and expenditures is zero. The report is periodically overwritten. sources/TAGGS_2026-12-04_pp53-57.pdf contains the five source pages, including adjacent rows from other mechanisms. SHA-256 of the original 71-page PDF was 5921a4df3963bc0488535d8e36fd36224577afad52f77dd6346f4b2e1528d30d. A later notice is a linkage flag. It cannot establish the legal status of an earlier action.
- data/workforce.csv transcribes the four NIH counts in GAO-26-108719 table 43 and GAO-26-108583 table 37. The figure reports the 8.4% change between FY2024 Q4 and FY2025 Q3, calculated within the same report. The field change_since_first_pct in result 22 uses a fixed baseline, so its final two entries cross reports and warrant caution. These figures do not identify NIH grants staff or a count of layoffs.
- data/nih_totals.csv transcribes the NIH December 2, 2026 multiyear funding table. Its exclusions include COVID supplemental awards, subprojects, contracts, intra-agency agreements, loan repayment awards and intramural research. Do not treat it as a control series.

## Policy evidence and interpretation

The reference list with active URLs is in sources/References.csv. The preliminary 14-row synthesis is in sources/Policy_evidence.csv. The 14-document policy matrix is a targeted synthesis. Citations for the scholarly comparisons and policy background appear separately in References.csv. No independent human coding, consensus, or interrater statistic has been claimed.


## Updating the extract

- The main R replication does not need Python, an internet connection or an API key.
- The API query specification is documented above. A new live extract may differ from this frozen snapshot. Reconcile revisions by application ID before changing the analysis.
- The archived five-page TAGGS excerpt and the transcribed table are provided for checking source rows. The R scripts verify the recorded balances and links.
- For another fiscal year, extend the CPI and agency sources, update the year and figure definitions, rerun the audit and document changes. The current program intentionally verifies a specific snapshot.
- MANIFEST.csv covers the distributed files except itself. Its MD5 values verify file identity. Regenerated PDFs, elapsed times and sessions can change even when estimates agree.

## Additional fixed-month analysis in the revised manuscript

- 33_fixed_cohort_30day.csv: fixed 290-project cohort, annual and budget-start windows. Nominal award values are full commitments.
- 34_same_month_pairs.csv: adjacent fiscal years, projects with the same budget start month in both years. Each pair has its own sample.
- 35_fixed_cohort_thresholds.csv: all 14-, 30-, 60-, and 90-day thresholds.
- 36_fixed_cohort_records.csv: 870 underlying continuation actions with their application IDs and reported dates.
- 37_original_pair_check.csv: original FY2024–2025 paired contrast.

Run NIH_R25_Timing_Check.R or Run_All.R. The fixed cohort is conditional on observed continuation in all three years. No inference about cash payments, funding losses or the causal effect of a policy is supported.
