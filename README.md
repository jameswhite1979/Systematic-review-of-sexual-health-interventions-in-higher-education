# Sexual health interventions for higher education students: data and analysis code

Data and code for the systematic review and meta-analysis of interventions to increase the uptake of sexual health services and condom use among higher education students.

## Files

| File | Contents |
|---|---|
| `analysis.R` | All statistical analyses (meta-analyses, sensitivity and subgroup analyses, small-study tests, absolute effects, sign tests and the bound on screening sensitivity), the supplementary subgroup forest plots (figures S3 to S7 and S18), funnel plots (figures S8 to S10) and the PRISMA flow diagram (figure 1) |
| `figures.py` | Publication forest plots (figures 2 and 3) and the effect direction plot (figure 4), drawn from the results saved by `analysis.R` |
| `data/meta_analysis_data.csv` | Study-level data for every meta-analysis |
| `data/direction_of_effect_data.csv` | Direction of effect for results not included in a meta-analysis |
| `data/prisma_counts.json` | Counts for the PRISMA flow diagram |
| `prompts/` | Example prompts given to the language model agents, one per role |

## How to reproduce the results

1. Install R (version 4.5.2 was used) and the packages `metafor` (5.0-1) and `jsonlite` (2.0.0).
2. From this folder, run `Rscript analysis.R`. Results are written to `output/`.
3. For figures 2 to 4, install Python 3 with `matplotlib`, then run `python figures.py`.

`analysis.R` writes:

- `output/results.json`: every analysis in full
- `output/results_summary.csv`: one row per analysis set and analysis (primary, sensitivity and time-window analyses)
- `output/leave_one_out.csv`, `output/subgroup_tests.csv`, `output/subgroup_levels.csv`, `output/absolute_effects.csv`
- `output/direction_of_effect_summary.csv`: sign tests and Wilson confidence intervals
- `output/design_interaction.csv`: test for a difference between randomised and non-randomised studies (descriptive)
- `output/screening_validation.csv`: upper 95% bound on records wrongly excluded at title and abstract screening, and the lower 95% bound on screening sensitivity
- `output/figures/`: forest, funnel, subgroup and PRISMA figures
- `output/session_info.txt`: R and package versions

## Changes since the first release (25 November 2026)

These changes were made while finalising the manuscript (8 December 2026).

- **Folder layout.** The data files are now in `data/`, where `analysis.R` and `figures.py` read them. The results written by `analysis.R` and `figures.py` are now included in `output/`.
- **`data/meta_analysis_data.csv`.** Three columns were added: `country`, `income_group` (for the subgroup analysis by World Bank income group) and `objective_measure` (for sensitivity analysis 6). The unadjusted participant numbers (`int_n_unadjusted`, `ctrl_n_unadjusted`, `n_total_unadjusted`) were corrected in 25 rows so that they give the numbers analysed before adjustment for clustering. The vaccination denominators for S0059 were corrected from 332 and 332 to 330 and 331.
- **`analysis.R`.** In the subgroup forest plots, a subgroup level is pooled only when it has at least three studies, using the same rule as the primary model (ad hoc correction of the confidence interval when tau² is zero). Levels with two studies are shown as not pooled. The funnel plots now have axis labels.
- **`figures.py`.** Figure 4 now draws the results that combine booking an appointment with vaccination or testing (flag `booked`). These results were already counted in the sign tests.
- **README.** Sections on the prompts and the new data columns were added, and `output/design_interaction.csv` was listed.

## Methods in brief

Randomised and non-randomised studies were analysed separately. The primary model was random-effects meta-analysis with restricted maximum likelihood (REML) estimation of tau² and Hartung-Knapp-Sidik-Jonkman confidence intervals. Dichotomous outcomes were pooled as risk ratios (RR) and continuous outcomes as standardised mean differences (SMD, Hedges' g). Effects reported only as estimates were included by the generic inverse-variance method. Where clustering was ignored, counts were divided by the design effect 1 + (m − 1) × ICC, with ICC = 0.02 (0.05 in a sensitivity analysis). Full details, including the sensitivity analyses numbered in the code, are in supplementary file section S1.6.

## Analysis sets

| `analysis_set` | Outcome | Design | Measure |
|---|---|---|---|
| `OUT1_used_RCT`, `OUT1_used_NRS` | STI/HIV testing (test used) | randomised / non-randomised | RR |
| `OUT1_acquired_RCT` | STI/HIV test acquired (one trial, not pooled) | randomised | RR |
| `OUT2_used_RCT`, `OUT2_used_NRS` | Contraception use | randomised / non-randomised | RR |
| `OUT3_RCT`, `OUT3_NRS` | Vaccination uptake | randomised / non-randomised | RR |
| `OUT5_RR_RCT`, `OUT5_RR_NRS` | Condom use, dichotomous measures | randomised / non-randomised | RR |
| `OUT5_SMD_RCT`, `OUT5_SMD_NRS` | Condom use, continuous measures | randomised / non-randomised | SMD |
| `OTHER_acquired_RCT` | Condoms obtained (bought, requested or taken) | randomised | RR |

## Prompts

The `prompts/` folder holds one prompt for each language model agent role (screening, tie-break, full-text assessment, adjudication, extraction, reconciliation, marking, derivations, risk of bias, GRADE and statistical advice). Each is a prompt as it was sent to the agent, taken from the last task of that role. Material specific to that task is replaced by a placeholder in double braces, such as `{{RECORDS}}` or `{{STUDY_ID}}`. This covers the records screened, the study and record identifiers, extracted rows and the risk-of-bias tool text. Local folder paths are shortened to `<review folder>`, `<staging folder>` and `<workflow folder>`. Everything else, including the frozen eligibility rules, extraction form and analysis plan, is verbatim.

## Data dictionary

### `data/meta_analysis_data.csv`

One row per study comparison and data version. The rows with `data_version = primary` are the data of the primary analyses. Other versions hold alternative values used only in named sensitivity analyses.

| Column | Description |
|---|---|
| `analysis_set` | Analysis set (see above) |
| `outcome`, `outcome_name` | Outcome code and name |
| `design` | `RCT` (randomised) or `NRS` (non-randomised) |
| `measure` | `RR` or `SMD` |
| `study_id`, `study` | Review study identifier and first author with year |
| `comparison` | Arm label where a study contributes more than one comparison (S0008), otherwise empty |
| `data_version` | `primary`, `icc_0.05` (counts recomputed with ICC 0.05), `delayed_control_only` (S0038 compared with its delayed control only), `short_window` (S0004 and S0080 results at short follow-up) or `adjusted_estimate` (S0035 adjusted hazard ratio used as a log risk ratio) |
| `data_type` | `arms` (arm-level data) or `estimate` (effect estimate with standard error) |
| `int_arm`, `ctrl_arm` | Intervention and comparator arm names |
| `int_events`, `int_n`, `ctrl_events`, `ctrl_n` | Events and participants analysed (RR). Non-integer values are effective numbers after dividing by the design effect, or after combining or splitting arms |
| `int_mean`, `int_sd`, `ctrl_mean`, `ctrl_sd` | Means and standard deviations (SMD), with `int_n` and `ctrl_n` |
| `yi`, `sei` | Effect estimate and standard error for `estimate` rows (log RR or SMD, positive favours the intervention) |
| `reverse_sign` | `yes` when the outcome counts unprotected sex, so the SMD sign is reversed |
| `timepoint`, `months`, `window` | Follow-up time, in months, and time window (`short` ≤ 3 months, `medium` > 3 to 12, `long` > 12). Empty when the time point could not be mapped |
| `inclusion` | `primary`, `conditional` (inclusion not confirmed: sensitivity analysis only) or `sensitivity_only` (S0086 condom use: sensitivity 10b only) |
| `conditional_reason` | Condition that was not confirmed |
| `converted_estimate` | `yes` for estimates converted under amendment 9 (excluded in sensitivity 10) |
| `rob_overall` | Overall risk of bias for the outcome (RoB 2 for randomised trials, ROBINS-I V2 for non-randomised studies) |
| `active_comparator` | `yes` for attention or active comparators (excluded in sensitivity 7) |
| `internal_inconsistency` | `yes` for studies with internal inconsistencies affecting the data (excluded in sensitivity 8) |
| `intervention_type`, `population_group`, `delivery_method`, `income_group` | Prespecified subgroup codes. `income_group` is the World Bank group of `country` in the years of the study (`high income` or `low and middle income`). Two studies that did not state a country (S0014, S0094) are placed by the authors' affiliations |
| `country` | Country where the study was done |
| `objective_measure` | `yes` when the result was measured objectively (records, returned kits or observed purchases), used in sensitivity 6 |
| `intervention_category`, `onsite_provision`, `study_type` | Post hoc subgroup codes. `study_type` is `programme or service evaluation` or `research experiment` (amendment 10) |
| `figure_type` | Intervention type label shown in figures 2 and 3 |
| `int_n_unadjusted`, `ctrl_n_unadjusted`, `n_total_unadjusted` | Participants analysed before any adjustment for clustering (shown in figures 2 and 3): the n entering the last design-effect step for that arm, summed over the components of combined arms. Totals are whole numbers. Arm values for Ferrer 2011 are not, because 160 retained participants were split in proportion to the randomised arms. These are analysed numbers, not numbers allocated (see the study characteristics table in the supplement). Summed over rows with `data_version` = primary and `inclusion` = primary they give the participant totals in the summary of findings table |
| `ctrl_risk_baseline` | Control-arm risk used for absolute effects. S0008 shares one control arm between two comparisons, so its unsplit risk (44/72) is entered once |
| `source_int`, `source_ctrl` | Source of each value in the review database: X = extracted result row, D = derived value, with report and page |

### `data/direction_of_effect_data.csv`

One row per study and outcome for results not included in a meta-analysis.

| Column | Description |
|---|---|
| `comparison_type` | `inactive comparator` or `head-to-head` |
| `design` | `RCT` or `NRS` |
| `study_id`, `study` | Study identifier and label |
| `n_allocated` | Number allocated (empty if not reported) |
| `outcome` | `testing`, `contraception`, `vaccination`, `condom`, `sti`, `pregnancy`, `other`, `acceptability` or `harms` |
| `direction` | `up` (favours the intervention, or the first-named arm), `down` (favours the comparator), `mixed` (fewer than 70% of the study's results point the same way), `unclear`, `nodata` or `zero` (no events in either arm) |
| `rob_overall` | Overall risk of bias for the outcome |
| `flag` | `booked`: outcome combines booking an appointment with vaccination or testing (counted in the sign test and drawn in figure 4). `unpooled`: shown unpooled in figure 2. `lifetime`: outcome is ever having had an STI. `scale`: see `basis` |
| `basis` | Result rows and values on which the direction was coded |

### `data/prisma_counts.json`

Counts for each box of the PRISMA 2020 flow diagram: records identified by source, duplicates removed, records screened and excluded, and reports sought, not retrieved, assessed and excluded (with reasons), for databases and registers (`databases`) and for other methods (`other_methods`), with the numbers of included studies and reports. The number of studies in at least one meta-analysis is taken from the results.
