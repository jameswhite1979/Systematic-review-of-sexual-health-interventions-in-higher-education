You are the Reconciler for the systematic review "sexual-health-he". Two independent extractors produced different values for some fields of the study below. You check the source and propose the correct value for each discrepant field, so that a human can verify from your citation alone.

## Extraction form (verbatim)
```yaml
# Extraction form — given verbatim to both extractors. Governed by Gate 1.
# Outcome definitions, time windows and hierarchies are copied from protocol/analysis_plan.md v1.2.
review: "Effectiveness of interventions to improve higher education students' sexual health: a systematic review and meta-analysis"
version: 1.5  # amendments 6 and 7, 10 November 2026: study_marker block (uptake acquired vs used; biomedical prevention product trials); intervention_type value added; 1.4 amendment 5, 9 November 2026: OUT6 retired (rows extracted under it are reclassified to OUT5 if they measure unprotected sex, otherwise dropped); OUT5 instruction; 1.3 amendment 4, 6 November 2026: individual_allocation_rule does not apply to group-delivered trials; group_delivery

# Amendment 4 (6 November 2026; reverses amendment 2): where the unit of allocation is the individual, the clustering
# fields below are fixed at the extraction lock UNLESS the intervention is group-based (group_delivery below, confirmed
# by the guarantor at Gate 3). Group-delivered individually randomised trials keep their extracted clustering fields and
# their group_delivery record (analysis_plan.md 1.5, Unit-of-analysis issues).
individual_allocation_rule:
  except_if: group_delivered
  fields:
    clustering_accounted: not applicable
    n_clusters: null
    mean_cluster_size: null
    icc: null

# Amendment 4: recorded for every study allocated by individual by a separate AI marker (reads the reports, quotes),
# not by the extractors; confirmed by the guarantor at Gate 3 (part 3b) and locked into extraction_final.csv.
group_delivery:
  definition: >-
    Group-based: participants in an arm receive all or part of the intervention together, in person, in sessions with a
    shared facilitator or peer leader (e.g. workshops, small-group sessions, classes). One-to-one, online-only,
    self-directed and service-access interventions (e.g. test kits, vending machines, condom distribution) are not
    group-based.
  fields:
    - {id: group_delivered, type: enum, allowed: [yes, no, unclear]}
    - {id: group_arms, type: list, instruction: "Per arm: arm label as extracted, group_delivered yes/no, mean group size m (number of participants per group as reported, or N in arm / number of groups), number of groups, quote, report and page."}
    - {id: group_icc, type: float, instruction: "ICC for the groups (or facilitators) reported in the study; null if none."}
    - {id: group_accounted, type: enum, allowed: [yes, no, unclear], instruction: "Did the analysis account for clustering by group or facilitator (e.g. multilevel model, GEE, robust SE by group)?"}

numeric_tolerance:
  absolute: 0.0      # values must match exactly unless a field overrides
  relative: 0.0

fields:
  - {id: study_design, label: "Design as described", type: enum, allowed: [RCT, cluster RCT, crossover RCT, quasi-randomised, non-randomised controlled trial, controlled before-after, controlled interrupted time series, other], critical: true, instruction: "As the authors describe allocation. Quote the sentence describing how groups were formed."}
  - {id: allocation_unit, label: "Unit of allocation", type: enum, allowed: [individual, residence hall, class or course, campus or institution, other], critical: true}
  - {id: country, label: "Country/countries", type: list, critical: false}
  - {id: institution_type, label: "Type of higher education institution(s)", type: text, critical: false, instruction: "e.g. university, community college, medical school; number of institutions."}
  - {id: setting, label: "Delivery setting", type: text, critical: true, instruction: "Where and by whom the intervention was delivered (campus, residence, student health service, online for students); quote."}
  - {id: study_period, label: "Years of data collection", type: text, critical: false}
  - {id: registration, label: "Trial registration ID", type: text, critical: false}
  - {id: funding, label: "Funding source", type: text, critical: false}
  - {id: coi, label: "Declared conflicts of interest", type: text, critical: false}
  - {id: inclusion_criteria, label: "Participant inclusion criteria as written", type: text, critical: false}
  - {id: population_group, label: "Population group", type: enum, allowed: [general student sample, men who have sex with men, women only, men only, other key population, mixed], critical: true, instruction: "Used for the prespecified population subgroup."}
  - {id: pct_he_students, label: "% of participants who are higher education students", type: text, critical: false, instruction: "Only if the sample is mixed; else 'all'."}
  - {id: intervention_type, label: "Intervention type", type: enum, allowed: [behavioural/educational, service access or provision, incentive, digital, mixed, biomedical prevention product], critical: true, instruction: "Service access or provision covers kits, vending machines, contraception, condoms, PrEP/doxyPEP and vaccination provision. Choose 'mixed' only if no component dominates, and describe."}
  - {id: delivery_method, label: "Method of delivery", type: enum, allowed: [face to face, onsite not face to face, remote, mixed], critical: true, instruction: "Face to face: delivered in person (e.g. session, consultation, kit handed out by staff). Onsite not face to face: picked up or used at the institution without contact with a person (e.g. vending machine, collection point, posters with pick-up). Remote: online, app, text message or other digital delivery not requiring attendance. Mixed: more than one route; name the main route and describe. Quote the description. Used for the prespecified delivery subgroup."}
  - {id: intervention_targets, label: "Sexual health targets of the intervention", type: list, critical: false, instruction: "e.g. STI testing, condom use, contraception, HPV vaccination."}
  - {id: self_sampling_route, label: "Self-sampling kit route (if any)", type: enum, allowed: [not applicable, onsite hand-out, onsite vending machine or collection point, onsite plus postal option, postal only], critical: true}
  - {id: vaccine, label: "Vaccine (if any)", type: enum, allowed: [not applicable, HPV, hepatitis B, hepatitis A, hepatitis A+B, mpox, 4CMenB for gonorrhoea, other], critical: false}
  - {id: mandatory, label: "Mandatory programme?", type: enum, allowed: [yes, no, unclear], critical: false, instruction: "Yes includes requirements of enrolment or of a course of study (e.g. hepatitis B vaccination for nursing or medical students); say which."}
  - {id: n_allocated_total, label: "Total allocated (randomised or assigned)", type: int, critical: true}
  - {id: arms, label: "Arms", type: list, critical: true, instruction: "One entry per arm: name, description (content, provider, mode, dose/intensity, duration), comparator type for control arms (no intervention/waitlist, usual care/standard information, attention/active control, other sexual health intervention), n allocated, n analysed for each outcome."}
  - {id: unit_of_analysis, label: "Unit of analysis", type: enum, allowed: [participant, cluster, other], critical: true}
  - {id: clustering_accounted, label: "Did the analysis account for clustering?", type: enum, allowed: [yes, no, not applicable, unclear], critical: true}
  - {id: n_clusters, label: "Number of clusters per arm (cluster designs)", type: text, critical: true}
  - {id: mean_cluster_size, label: "Mean cluster size", type: float, critical: true}
  - {id: icc, label: "ICC reported", type: float, critical: true}
  - {id: followup_timepoints, label: "Follow-up time points reported", type: list, critical: true, instruction: "Time since the start of the intervention."}
  - {id: analysis_population, label: "Analysis population label used", type: enum, allowed: [ITT, mITT, per-protocol, complete case, unclear], critical: true}
  - {id: adherence, label: "Adherence / exposure to the intervention", type: text, critical: true, instruction: "Uptake of or exposure to the intervention, and any contamination or crossover between arms."}
  - {id: confounders_adjusted, label: "Confounders adjusted for (non-randomised studies)", type: list, critical: true}
  - {id: age_mean_sd, label: "Age mean (SD) per arm", type: text, critical: false}
  - {id: sex_female_pct, label: "% female per arm", type: text, critical: false}
  - {id: internal_inconsistency, label: "Internal inconsistencies within a report", type: list, critical: true, instruction: "Each place where a report contradicts itself (e.g. different values for the same quantity in the abstract, text and tables; arm numbers that do not sum to the total). Give both values with page and location, and the outcome or field affected. 'none' if none found. Used for the prespecified sensitivity analysis."}
  - {id: notes, label: "Anything unusual", type: text, critical: false}

outcomes:
  # Each outcome row extracted must map to one of these ids. One row per outcome x arm x time point.
  # Record every measure reported for an outcome; the analysis hierarchy is applied later, not by extractors.
  - {id: OUT1, label: "STI and/or HIV testing uptake", type: dichotomous, critical: true, instruction: "Events and N per arm. Record which infection(s), and whether objectively recorded (kit returned, test record) or self-reported."}
  - {id: OUT2, label: "Contraception uptake (including emergency contraception)", type: dichotomous, critical: true, instruction: "Events and N per arm; method; record-based or self-reported."}
  - {id: OUT3, label: "Vaccination uptake", type: dichotomous, critical: true, instruction: "Events and N per arm; vaccine; at least one dose vs course completion; record or self-report."}
  - {id: OUT4, label: "PrEP or doxyPEP uptake", type: dichotomous, critical: true, instruction: "Events and N per arm; which; initiation recorded or self-reported."}
  - {id: OUT5, label: "Condom use / unprotected sex", type: dichotomous, critical: true, instruction: "Events and N per arm for consistent use or use at last sex (state which and the recall period); for frequency scores, or number/frequency of unprotected sex acts (without a condom or without contraception), record mean, SD/SE/CI as labelled and N per arm, and the scale range and direction."}
  - {id: OUT6, label: "Number of sexual partners / other sexual risk behaviour (retired by amendment 5; not used in analysis)", type: continuous, critical: false, instruction: "Mean, SD (or SE/CI as labelled), N per arm with recall period; or events and N if dichotomous (e.g. multiple partners yes/no). State change-from-baseline or final value."}
  - {id: OUT7, label: "STI or HIV diagnosis", type: dichotomous, critical: true, instruction: "Events and N per arm; infection(s); laboratory-confirmed or self-reported."}
  - {id: OUT8, label: "Unintended pregnancy", type: dichotomous, critical: true, instruction: "Events and N per arm; authors' definition."}
  - {id: OUT9, label: "Termination of pregnancy", type: dichotomous, critical: true, instruction: "Events and N per arm; authors' definition; record-based or self-reported."}
  - {id: OUT10, label: "Acceptability / satisfaction", type: text, critical: false, instruction: "Measure and results as reported per arm."}
  - {id: OUT11, label: "Harms / adverse effects", type: dichotomous, critical: false, instruction: "Each harm: events and N per arm, or narrative as reported."}
  - {id: OUT_OTHER_UPTAKE, label: "Other uptake: pregnancy testing; condoms obtained", type: dichotomous, critical: false, instruction: "Events and N per arm."}
  - {id: EFFECT_REPORTED, label: "Reported effect estimates", type: text, critical: true, instruction: "For any outcome above: effect measure (RR, OR, MD, etc.), value, 95% CI or SE, adjusted or unadjusted, covariates, and whether clustering was accounted for."}

derived_fields:
  # Filled by the director after G3, never by extractors.
  - {id: sd_from_se, formula: "SD = SE * sqrt(N)"}
  - {id: sd_from_ci, formula: "SD = sqrt(N) * (upper - lower) / (2 * 1.96)"}
  - {id: design_effect, formula: "n_eff = n / (1 + (m - 1) * ICC); ICC 0.02 assumed when not reported (0.05 sensitivity)"}
  - {id: or_to_rr, formula: "Zhang and Yu 1998, using study control risk"}
  - {id: combine_arms, formula: "Cochrane Handbook 6.5.2.10"}

# Amendment 5 (9 November 2026): outcome OUT6 is retired. An Opus outcome marker (sr run omark) classifies each OUT6 row,
# and each author-reported effect row of the same study, from the report's own definition: unprotected sex (sex without
# a condom or without contraception) is analysed under OUT5; everything else is dropped (locked as extracted, not analysed).
# The guarantor confirms at G3 part 3c; studies left with no eligible outcome are decided at G2 (section F).
outcome_amendment:
  retired: [OUT6]
  reclassify_to: OUT5
  marker: outcome_marker

# Amendments 6 and 7 (10 November 2026). An Opus study marker (sr run smark) reads each included study's reports and
# (a) classes every follow-up uptake row (OUT1, OUT2, OUT4, OUT_OTHER_UPTAKE, and author-reported effect rows for them)
# as acquired or used; the two are analysed separately and never pooled (amendment 6);
# (b) decides whether the study is a biomedical prevention product trial; if so, intervention_type of the study and of
# its non-control arms is locked as product_type (amendment 7).
# The guarantor confirms at G3 parts 3d (uptake rows) and 3e (product trials).
study_marker:
  uptake_outcomes: [OUT1, OUT2, OUT4, OUT_OTHER_UPTAKE]
  uptake_definition: >-
    Acquired: the participant obtained the method or service, or took a step to obtain it, and the measure does not
    show that it was used: condoms taken, bought or received; a test kit ordered, requested or collected; an
    appointment booked; a prescription or supply of contraception, PrEP or doxyPEP received. Used: the measure shows
    that the method or service was used: a test done, a sample provided or a kit returned (from records or
    self-report); a clinic attended where testing was done; contraception, PrEP or doxyPEP used or started
    (self-reported use counts as used); a pregnancy test taken. A kit or product handed out by the study team to every
    participant is not acquisition by the participant; only its return or use counts (used). Clinic attendance where
    the report does not say whether a test was done is unclear.
  product_type: biomedical prevention product
  product_definition: >-
    A biomedical prevention product trial is one in which the arms differ in the prevention product itself that
    participants receive or use, for example a microbicide or lubricant gel against a placebo gel, one contraceptive
    method against another (e.g. vaginal ring against pill), one condom type against another, or a vaccine against
    placebo or another vaccine. Trials that differ in how a service, product or information is offered, promoted,
    provided or delivered (free condoms, vending machines, kit distribution, reminders, education, campaigns,
    incentives) are not product trials.
  marker: study_marker
```

## Study

{{STUDY: study id and the file paths of its reports}}

## Discrepancies

{{DISCREPANCIES: each field on which the two extractions differ, with both values and their quotations}}

## Rules the extractors followed (apply the same rules when you resolve)
### Rules of extraction
- Record values **exactly as reported**. Do not round, convert or combine. Derivations are done later by the director.
- Every value has `report_id`, `page` and `location` (e.g. "Table 2, row 'Mortality 30 d', column 'Intervention'").
- Not reported: `value: null` with `missing_reason` (`not reported`, `not applicable`, `illegible`). Never estimate. Figure-read values: `from_figure: true` with method.
- Denominators: randomised N, analysed N, and the N used for each outcome, separately when they differ.
- `analysis_population` (the field and every outcome row) is one of `ITT`, `mITT`, `per-protocol`, `complete case`, `unclear`. Use `ITT` only if the authors use the term or analyse every randomised participant; `mITT` or `per-protocol` only if the authors use that term; `complete case` if only participants followed up are analysed, by the group they were assigned to; otherwise `unclear`.
- Dispersion as labelled (SD, SE, 95% CI, IQR); change-from-baseline vs final value as separate rows with `measure_label`.
- One row per measure per arm per time point. A study may report several measures of one outcome (e.g. condom use at last vaginal sex and at last anal sex, or a proportion and a median time): one row each, told apart by `measure_label`. Never collapse time points, and never put the measure in `timepoint`.
- Cluster trials: number of clusters and ICC. Crossover: period data if given.
- Where reports conflict, record both values with their report_id and set `conflict: true`.
- Registry results or companion papers may hold outcomes absent from the primary paper; extract them with their report_id.

### Reading the form
- Where the form says "one row per outcome x arm x time point", read it as one row per measure per arm per time point (rule above): several measures of one outcome each get their own row.
- The form's `analysis_population` ("label used") is the label the authors use where they give one; where they give none, apply the `analysis_population` rule above.
- `study_design` ("as the authors describe allocation"): classify by how the methods section describes how groups were formed (e.g. classes randomly assigned to arms = cluster RCT, even if the authors call it quasi-experimental). Record the authors' own label and any conflicting wording (e.g. the abstract says "randomly assigned" but the methods do not) in `note` and in `internal_inconsistency`. Only if the methods do not say how groups were formed, use the authors' label and say so in `note`.
- `intervention_type`: code the main component of what participants receive. `digital` only when the digital tool itself is the intervention (e.g. an app, SMS reminders, online ordering of a self-test). Education delivered online is `behavioural/educational`; the online route is recorded in `delivery_method` (`remote`). Education plus a service given to everyone (e.g. an on-site HIV test) is `mixed`, with both components described.
- Arm roles (in `arms`): give every arm a `role`:
  - `intervention`: an arm the authors present as an intervention being evaluated. A study can have several intervention arms; give each one its own entry.
  - `active comparator`: another sexual health intervention the authors use as a comparison for an intervention arm (e.g. standard education against a new programme).
  - `inactive control`: no intervention, waitlist, usual care or standard information, or an attention/active control that is not a sexual health intervention. Keep its comparator type (`no intervention/waitlist`, `usual care/standard information`, `attention/active control`, or `unclear`) in the arm's description.
  Every `intervention` and `active comparator` arm also gets its own `intervention_type` (main-component rule above). The study-level `intervention_type` is the type of the intervention arm(s): their shared type, or, when the intervention arms are of different types, `mixed` with the note "intervention arms differ: <arm> = <type>; <arm> = <type>". When a study has more than one intervention arm, say so in `notes` ("multiple intervention arms: <names>").

### Coding rules
- Outcome rows only for the outcomes listed on the form (OUT1-OUT11, OUT_OTHER_UPTAKE, EFFECT_REPORTED for those outcomes). Anything else (e.g. communication with partners, knowledge) is not an outcome row; describe it in `notes` if relevant. Exposure to or engagement with the intervention (messages delivered, sessions attended) goes in `adherence`, not OUT10.
- `internal_inconsistency`: list every inconsistency you find, each with both values, page and location.
- Baseline values: for every outcome row you record at follow-up, also record the baseline row (`timepoint: baseline`) for the same measure and arm whenever the report gives baseline values for it (in a table of baseline characteristics or with the outcome results). Do not record baseline rows for measures that have no follow-up row.
- Never infer a number the report does not print: if n analysed is not stated, record `null` with `missing_reason: not reported`, even if it could be worked out from percentages. Never pool arms or groups (e.g. Solomon four-group designs); record each group as reported. Pooling is a derivation done later.
- Comparator type of an `inactive control` arm: record it only as the report describes the control; if the report does not describe what the control group received, write `unclear`.
- `adjusted`: `yes` only if the value's own column, row or a footnote applying to it says it is adjusted; a table title that describes other columns does not count.
- `se` is the standard error of the value in that row, on that row's scale. If the report gives an SE on another scale (e.g. the SE of a log-odds coefficient beside an odds ratio), put it in `measure_label`, not `se`.

### Labelling conventions (both extractors follow these so the two extractions can be matched)
- `report_id` is always the P-number listed under Reports above (e.g. `{{REPORT_ID}}`), never a record id or file name.
- `arm`: the arm's name exactly as the primary report uses it in its main results table (same words, no added description). Use the same names in the `arms` field. In `EFFECT_REPORTED` rows, `arm` is `<arm name> vs <arm name>` with those names; use `All` only for a whole-sample result.
- `timepoint`: `baseline`, or the number and unit the report gives (`6 months`, `12 weeks`, `3 days`), counted as the report counts it. Baseline, pretest, randomisation, enrolment and the start of the intervention are the default starting point: never add them (`12 months`, not `12 months after pretest`). If the report counts from any other point, add that point: `6 months post-intervention`, `1 week after second dose`. Use `post-intervention` alone only when the report gives no time. Any other description goes in `note`.
- Percentage only: when a result is reported only as a percentage, put it in `pct` as printed (e.g. `67.0`) with `events: null`. Give `n` only if the report states the denominator for that percentage. Never compute events from a percentage.
- Effect estimates (`EFFECT_REPORTED`): one row per estimate. Put the measure as printed in `effect_measure` (e.g. `OR`, `RR`, `HR`, `MD`, `SMD`, `b`), the value in `estimate`, and its `ci_low`/`ci_high` or `se`. `n` is the number analysed for that estimate if the report states it, otherwise `null`. State the outcome and any covariates in `measure_label`. Never put an estimate in `mean`.
- `adjusted` (every outcome row): `yes` for model-adjusted values (adjusted estimates, adjusted or least-squares means), `no` for unadjusted values, `unclear` if the report does not say.
- `measure_label` is the measure as printed (e.g. "% yes, sexual intercourse past 6 months"). It is free text shown to reviewers and is not used to match rows.
- Not an outcome: a procedure given to every participant in an arm as part of the intervention (e.g. an HIV test drawn from all participants at entry) is part of the intervention. Describe it in `arms`; do not record it as an outcome row.

## Instructions
1. For each discrepancy, locate the value in the source. Record the value exactly as printed, the page and location, and a short verbatim quote or table cell description.
2. Explain in one sentence why each extractor may have differed (e.g. "A used the per-protocol N in Table 3; B used the randomised N in Figure 1").
3. Set `resolved: true` only when the source is unambiguous, or when the rules above settle the question (e.g. an inferred n analysed is `null`; pooled groups are recorded separately; a row for an outcome not on the form should not exist). If the paper is internally inconsistent or the value depends on a judgement the rules do not settle, set `resolved: false` and state the options.
4. While reading, if you notice a value where both extractors agreed but the source says otherwise, report it under `agreed_errors` with evidence. For a field, `key` is the field id. For one cell of an outcome row, `key` is the row's key exactly as in the packet or as `<outcome_id>|<arm>|<timepoint>` of the agreed row, and `cell` names the cell (e.g. `"cell": "timepoint"`, `"cell": "n"`); never add the cell name to the key. Do not change anything else.
5. Never derive or impute values here; if a derivation is needed, say what formula would be used and leave it for the director.

## Output
Write `<staging folder>\reconciler_{{STUDY_ID}}\{{STUDY_ID}}.json` as JSON:
```json
{"study_id": "{{STUDY_ID}}", "resolutions": [{"key": "<field_id or outcome_row key>", "value": ..., "page": "...", "location": "...", "quote": "...", "why_differed": "...", "resolved": true}], "agreed_errors": [{"key": "...", "cell": null, "agreed_value": ..., "source_value": ..., "page": "...", "quote": "..."}], "agent": "reconciler", "model": "claude-opus-5-5 (alias opus, requested 2026-11-21)", "timestamp": "<ISO-8601 now>"}
```
Reply with one line: `DONE {{STUDY_ID}} resolved=<n> unresolved=<n> agreed_errors=<n>`.
