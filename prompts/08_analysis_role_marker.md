You are marking which extracted outcome rows of one study the pre-specified analysis will use, for the systematic review "sexual-health-he". The analysis plan below was approved and locked before extraction. Apply it exactly; do not re-open its decisions and do not judge study quality. You do not read any file: everything you need is in this prompt.

Model: claude-opus-5-5 (alias opus, requested 2026-11-21). Agent label: analysis_role.

## Why this matters
The guarantor checks against the source report only the rows you mark as used. A row you wrongly mark `not_used` would reach no human check unless the analysis later cites it, so when in doubt mark it used and say why.

## Study

{{STUDY: study id, design and arms}}

## Candidate rows (follow-up outcome rows; baseline rows are excluded and never used)

{{CANDIDATE_ROWS: the study's locked follow-up outcome rows}}

## The approved analysis plan (verbatim)

# Analysis plan

version: 1.10 (amendment 9, 11 November 2026: studies reporting only effect estimates enter the meta-analyses by the generic inverse-variance method, vote counting only when no estimate can be obtained; 1.9 amendment 8, 11 November 2026: Mantel-Haenszel fixed effect primary only when events are rare overall (median control risk below 1 %), otherwise random effects with Mantel-Haenszel as sensitivity; 1.8 clarification, 10 November 2026: confounders and co-interventions for ROBINS-I V2 listed, and risk of bias assessed per study and primary outcome; 1.7 amendments 6 and 7, 10 November 2026: uptake outcomes split into acquired and used, analysed separately and never pooled; new intervention type biomedical prevention product; 1.6 amendment 5, 9 November 2026: OUT6 number of sexual partners / other sexual risk behaviour removed; OUT5 becomes condom use / unprotected sex; amendment 4, 6 November 2026: individually randomised trials with group-based delivery adjusted for clustering in the group-delivered arm(s), reversing amendment 2; amendment 2, 5 November 2026: individually randomised trials treated as unclustered; amendment 1, 4 November 2026: estimate-selection rules 6 and 7; previously 1.2 pre-Gate 1: co-author revisions to the PROSPERO draft v0.2 incorporated; methods referenced)
target_effect: assignment
baseline_risk_source: median control-arm risk of included studies
conflict_rule: most complete peer-reviewed report is primary; registry results override the paper only for prespecified outcomes absent from the paper
search_update_months: 12
min_studies_to_pool: 3

Methods follow the Cochrane Handbook for Systematic Reviews of Interventions, version 6.5 (Higgins et al., 2024), cited below as "Handbook" with the section number. References are listed at the end.

## Estimand

The effect of being assigned to (or offered) a sexual health intervention delivered at, by or for
a higher education institution, compared with no intervention, usual care, an attention/active
control or another sexual health intervention, among higher education students (intention-to-treat
principle; the "effect of assignment" in RoB 2, Sterne et al., 2019; Handbook 8.2.2). Randomised and
non-randomised evidence are analysed and reported separately and are never pooled together
(Handbook 24.6.2.1).

## Comparisons

1. Sexual health intervention vs no intervention, waitlist, usual care or attention/active control
   (the "inactive" comparison; these comparators are pooled together, and comparator type is a
   sensitivity analysis).
2. Head-to-head comparisons of two sexual health interventions: synthesised narratively unless at
   least 3 studies compare the same pair of intervention types.

## Outcomes and definitions

Each outcome below is analysed separately; different outcomes are never pooled into one estimate.

Primary outcomes

| ID | Outcome | Preferred measure (hierarchy within a study) | Type |
|---|---|---|---|
| OUT1 | STI and/or HIV testing uptake | used: objectively recorded test (kit returned, sample provided, test record) > self-reported testing; acquired (separate analysis): kit ordered, requested or collected, appointment booked | dichotomous |
| OUT2 | Contraception uptake (incl. emergency contraception) | used: recorded new use (e.g. method fitted or started) > self-reported use; acquired (separate analysis): prescription or supply record | dichotomous |
| OUT3 | Vaccination uptake (HPV, hepatitis B/A, mpox, 4CMenB for gonorrhoea) | course completion > at least one dose; record > self-report | dichotomous |
| OUT4 | PrEP or doxyPEP uptake | used: initiation recorded > self-reported; acquired (separate analysis): prescription or supply | dichotomous |
| OUT5 | Condom use / unprotected sex (whether sex was protected) | consistent (always/100 %) use in the recall period > condom use at last sex > continuous condom-use frequency score or number/frequency of unprotected sex acts (without a condom or without contraception) (direction aligned so that higher = more protected) | dichotomous (continuous measures → SMD, analysed separately) |
| OUT6 | Removed by amendment 5 (number of sexual partners / other sexual risk behaviour are not outcomes of this review) | n/a | n/a |
| OUT7 | STI or HIV diagnosis | laboratory-confirmed incidence > self-reported diagnosis | dichotomous |
| OUT8 | Unintended pregnancy | as defined by authors | dichotomous |
| OUT9 | Termination of pregnancy (induced abortion) | record-based > self-reported | dichotomous |

Objectively recorded measures are preferred over self-report. Uptake of other services within O1(a)
(pregnancy testing; condoms obtained) is extracted and pooled only if at least 3 studies report it;
otherwise reported narratively.

Acquired and used uptake (amendment 6, 10 November 2026). Every uptake measure (OUT1, OUT2, OUT4 and
other uptake) is classed as acquired (the participant obtained the method or service, or took a step to
obtain it: condoms taken, bought or received; a test kit ordered, requested or collected; an appointment
booked; a prescription or supply received) or used (the method or service was used: a test done, a sample
provided or a kit returned; contraception, PrEP or doxyPEP used or started; a pregnancy test taken). The
two are separate outcomes: they are analysed separately and never pooled; used is the main analysis and
acquired is reported alongside it. A study reporting both contributes to both analyses, and the
estimate-selection rules below apply within each. Condoms obtained are acquired other uptake; condom use
is OUT5. Each measure is classed by an AI marker from the report's own definition, with a quotation, and
confirmed by the guarantor.

Secondary outcomes

| ID | Outcome | Synthesis |
|---|---|---|
| OUT10 | Acceptability / satisfaction | narrative (measures too heterogeneous to pool) |
| OUT11 | Harms / adverse effects (incl. adverse events from vaccines or PrEP, reported psychological harms) | narrative; pooled as RR if at least 3 studies report the same harm |

### Time points

- Primary end point: the latest (longest) follow-up reported.
- Also extracted and analysed separately where at least 3 studies allow: short term (up to 3 months),
  medium term (more than 3 to 12 months), long term (more than 12 months).

### Choosing among multiple estimates in one study

1. Use the outcome measure highest in the hierarchy above.
2. Use the whole randomised/allocated sample over a subgroup.
3. For RCTs, use unadjusted intention-to-treat counts (or the analysis closest to ITT) as primary;
   adjusted estimates are a sensitivity analysis.
4. For non-randomised studies, use the estimate adjusted for the most confounders as primary
   (Sterne et al., 2016; Handbook 24.6.1), and unadjusted counts where no adjusted estimate exists.
5. Where only odds ratios are reported for a dichotomous outcome, convert to a risk ratio using the
   study's control-group risk (Zhang and Yu, 1998), recorded as a derivation; where the control-group
   follow-up risk is not reported, the control-group (or whole-sample) baseline risk is used, and the
   confidence limits are converted in the same way (amendment 9).
8. Where a study reports only an effect estimate, it enters the meta-analysis by the generic
   inverse-variance method (Handbook 6.3; amendment 9): a ratio with its CI or exact P value as a log
   ratio and SE (6.3.1, 6.3.2); a two-group t or F(1, df) statistic, or a mean difference with its CI,
   as an SMD when both group sizes are reported (6.5.2.3; group sizes are not assumed); a log odds
   ratio for an ordinal, continuous or rare dichotomous outcome as an SMD (Chinn, 2000; Handbook 10.6).
   Estimates that ignore clustering have their SE multiplied by the square root of the design effect.
   Group-by-time interaction coefficients and comparisons between two active interventions are not
   used. Vote counting by direction of effect is used only where no estimate can be obtained
   (Handbook 12.2.2.3). An estimate from a subgroup that would dominate an analysis may be confined to a
   sensitivity analysis by the guarantor.
6. Where a study reports more than one follow-up within one time window (up to 3 months, more than
   3 to 12 months, more than 12 months), use the latest follow-up within that window (amendment 1).
7. Where a study reports more than one measure at the same level of the hierarchy for one outcome
   (for example condom use for vaginal and for oral sex reported separately), use the
   measure the authors name as their primary outcome; otherwise the measure covering the broadest
   behaviour (all sex acts rather than a subset) (amendment 1).

### Data transformations (recorded in `db/derivations.csv` and recomputed before analysis)

- Standard deviations from standard errors or confidence intervals (Handbook 6.5.2.2 and 6.5.2.3).
- Combining two eligible arms of the same intervention type into one group (Handbook 6.5.2.10).
- Cluster-trial effective sample sizes (see "Unit-of-analysis issues").
- Odds ratio to risk ratio (Zhang and Yu, 1998).
- Effect estimates to log ratios or SMDs with SEs (amendment 9; Handbook 6.3, 6.5.2.3, 10.6; Chinn, 2000).
- Reversing scale direction so that higher values have the same meaning across studies (Handbook 6.5.1.2).

## Effect measures

- Dichotomous outcomes: risk ratio (RR) (Handbook 6.4.1.2).
- Rare events (amendment 8): when the outcome's events are rare overall, defined as a median
  control-arm risk below 1 % across the studies in the analysis (Handbook 10.4.4), Mantel-Haenszel RR
  without a continuity correction is the primary analysis (Mantel and Haenszel, 1959; Greenland and
  Robins, 1985), because continuity corrections bias pooled estimates with rare events (Sweeting et
  al., 2004; Bradburn et al., 2007); inverse-variance with a 0.5 continuity correction is a
  sensitivity analysis. Otherwise, including outcomes where only some trials have zero events in one
  arm, the primary analysis is the random-effects RR used for all outcomes (REML, HKSJ), with 0.5
  added to the cells of trials with a zero arm only, and Mantel-Haenszel RR without correction is
  reported as a sensitivity analysis (Handbook 10.10.4.1; as in Perinpanathan et al., 2023, Cochrane
  CD011159.pub3). Studies with no events in either arm are excluded from the RR analysis and reported
  (Handbook 10.4.4).
- Continuous outcomes: mean difference (MD) where all studies use the same scale; otherwise
  standardised mean difference with the small-sample correction, Hedges' g (Hedges, 1981; Handbook
  6.5.1.2), with direction harmonised so that positive values favour the intervention. Change scores
  and final values are not mixed in an SMD analysis (Handbook 10.5.2).

## Meta-analysis model

- Pooling only where at least 3 studies are sufficiently similar in intervention type, comparator and
  outcome (guarantor decision). Otherwise, structured narrative synthesis following the SWiM reporting
  guideline (Campbell et al., 2020): grouping by intervention type and outcome, vote-counting based on
  direction of effect (Handbook 12.2.1.3), and an effect-direction plot (Thomson and Thomas, 2013).
- Random-effects model, with the between-study variance (tau²) estimated by restricted maximum
  likelihood (REML), which performs better than DerSimonian-Laird in simulation studies
  (Viechtbauer, 2005; Veroniki et al., 2016; Langan et al., 2019).
- 95 % confidence intervals by the Hartung-Knapp-Sidik-Jonkman (HKSJ) method (Hartung and Knapp,
  2001; Sidik and Jonkman, 2002), which keeps coverage close to nominal when the number of studies is
  small (IntHout et al., 2014). When the estimated tau² is zero, the ad hoc variance correction is
  applied so the HKSJ interval is never narrower than the standard (Wald-type) interval (Knapp and
  Hartung, 2003; Röver et al., 2015).
- With 3 or 4 studies, the HKSJ interval can be very wide; both the HKSJ and the Wald-type interval
  are reported and interpreted with caution (Röver et al., 2015; Bender et al., 2018).
- 95 % prediction intervals are reported for every random-effects meta-analysis (Higgins et al.,
  2009; Riley et al., 2011), with caution when fewer than 5 studies contribute.
- Heterogeneity: tau² with its confidence interval by the Q-profile method (Viechtbauer, 2007), the
  I² statistic (Higgins and Thompson, 2002; Higgins et al., 2003; Handbook 10.10.2) and the
  prediction interval (Handbook 10.10.4.3).

## Unit-of-analysis issues

- Cluster-randomised and other clustered designs: where the analysis does not account for
  clustering, the effective sample size is computed by dividing the number of participants (and
  events) by the design effect 1 + (m − 1) × ICC, where m is the mean cluster size (Handbook 23.1.4;
  Donner and Klar, 2002). The reported ICC is used; where none is reported, ICC = 0.02 is assumed
  (recorded as a derivation), with 0.05 as a sensitivity analysis. Rationale for 0.02 (co-authors'
  PROSPERO revision): the median school-level ICC for pupil health outcomes is around 0.03 (Parker et
  al., 2023); ICCs for sexual risk outcomes in school-based trials range from 0 to 0.15 (Glassman et
  al., 2015; see also Shackleton et al., 2016); and ICCs tend to be smaller for larger clusters such
  as universities (Handbook 23.1.4). Analyses that already account for clustering are used as
  reported.
- Individually randomised trials (amendment 4, reversing amendment 2): analysed as unclustered, with no
  ICC or design effect, unless the intervention is group-based. An intervention is group-based when
  participants in an arm receive all or part of it together, in person, in sessions with a shared
  facilitator or peer leader (for example workshops, small-group sessions or classes). One-to-one,
  online-only, self-directed and service-access interventions (for example test kits, vending machines,
  condom distribution) are not group-based. For a group-based trial whose analysis does not account for
  the groups, the number of participants (and events) in each group-delivered arm only is divided by the
  design effect 1 + (m − 1) × ICC, where m is the mean group size in that arm; an individually delivered
  or no-intervention arm is not adjusted (individually randomised group-treatment trials; Handbook 23.1).
  The reported ICC is used; where none is reported, ICC = 0.02 is assumed (recorded as a derivation),
  with 0.05 in the same sensitivity analysis as cluster trials. Where the group size is not reported, the
  director records the assumption used as a derivation for the guarantor to check. Analyses that already
  account for the groups are used as reported. Group delivery, group size, any reported ICC and whether
  the analysis accounted for the groups are recorded for every individually randomised study by an AI
  marker that reads the reports and quotes them, and each group-based classification is confirmed by the
  guarantor at Gate 3.
- Multi-arm studies: eligible intervention arms of the same intervention type are combined (Handbook
  6.5.2.10); arms of different types are entered separately with the shared control group split
  evenly between comparisons (Handbook 23.3.4).
- Crossover trials: paired analysis where reported, otherwise first-period data (Elbourne et al.,
  2002; Handbook 23.2.7 and 23.2.4).

## Subgroups (exploratory; test for interaction; run where at least 3 studies contribute to the outcome and at least 2 subgroup categories are represented)

Differences between subgroups are tested by random-effects meta-regression with the subgroup as a
categorical moderator and the Knapp-Hartung adjustment (Knapp and Hartung, 2003), not by comparing
within-subgroup P values (Handbook 10.11.3.1; Richardson et al., 2019). The threshold of 3 studies is
a guarantor decision; with so few studies these analyses are exploratory and interpreted with
caution (Fu et al., 2011; Richardson et al., 2019).

1. Intervention type: behavioural/educational vs service access or provision (kits, vending,
   contraception, PrEP/doxyPEP, vaccination) vs incentives vs digital vs biomedical prevention product
   (amendment 7: trials in which the arms differ in the prevention product itself, e.g. a microbicide gel
   against placebo gel or one contraceptive method against another). Product trials are never pooled with
   trials of other intervention types.
2. Randomised vs non-randomised design (shown separately in all forest plots; interaction test
   reported descriptively).
3. Country income level: high-income vs low- and middle-income (World Bank country classification
   by income in the year of the study; World Bank, 2026).
4. Population: key populations (e.g. men who have sex with men) vs general student samples.
5. Method of delivery: face to face vs onsite but not face to face (e.g. collected from a vending
   machine or collection point at the institution) vs remote (online, app, text message or
   other digital delivery not requiring attendance). Interventions combining methods are
   classified by their main delivery route, as extracted (`delivery_method`).

## Sensitivity analyses

1. Excluding studies at high risk of bias (RoB 2; Sterne et al., 2019) or serious/critical risk
   (ROBINS-I; Sterne et al., 2016; ROBINS-I V2 development group, n.d.).
2. Fixed-effect model (Mantel-Haenszel for RR, Mantel and Haenszel, 1959; inverse-variance for MD
   and SMD, Handbook 10.3.1).
3. Leave-one-out analysis (Viechtbauer and Cheung, 2010).
4. Alternative tau² estimators: DerSimonian-Laird (DerSimonian and Laird, 1986) and Paule-Mandel
   (Paule and Mandel, 1982; Veroniki et al., 2016).
5. Cluster trials with assumed ICC 0.05 instead of 0.02.
6. Objectively measured outcomes only (excluding self-report).
7. Comparator type: excluding attention/active controls from comparison 1.
8. Excluding studies with internal inconsistencies: studies in which extraction or reconciliation
   flagged a contradiction within the same report (e.g. different values for the same quantity in
   the abstract, text and tables, or arm numbers that do not sum to the total) affecting data
   used in that analysis (`internal_inconsistency` in the extraction form). The value used in the
   main analysis is the one confirmed by the human reviewer at Gate 3.
9. For dichotomous outcomes with zero-event trials, the method not used as primary (see "Effect
   measures", amendment 8): inverse-variance with continuity correction where Mantel-Haenszel is
   primary (rare events), Mantel-Haenszel without correction where random effects are primary.
10. Excluding effect estimates converted under amendment 9 (rule 8); and, where the guarantor confined
    a converted estimate to sensitivity analysis, adding it (10b).

## Small-study effects

Funnel plots and tests are used only when at least 10 studies contribute and the ratio of the
largest to the smallest study variance exceeds 4 (Sterne et al., 2011), with the measure-appropriate
test: Peters' test (Peters et al., 2006) or Harbord's test (Harbord et al., 2006) for RR, and Egger's
test (Egger et al., 1997) for continuous outcomes. Otherwise small-study effects are reported as not
assessable. Selective outcome reporting is assessed by comparing reports with registrations and
protocols where available (Handbook chapter 13, "Assessing risk of bias due to missing evidence in a meta-analysis").

## Risk of bias: assessment unit, confounders and co-interventions

Added 10 November 2026 as a clarification before any risk-of-bias assessment, after data extraction; reported as
specified after data collection. Risk of bias is assessed for each result: one assessment per study and primary
outcome (OUT1 to OUT9 and other uptake) that the study contributes to the analysis, and one study-level assessment
for an included study that contributes only secondary-outcome results. Studies included without usable data are not
assessed, because they contribute no result.

Confounders and co-interventions for non-randomised studies (ROBINS-I V2, preliminary considerations; assessors may
add further important factors identified in a study, and say which):

- Confounding factors: baseline level of the outcome (the same behaviour or uptake before the intervention); age;
  gender; sexual experience and relationship status; year of study and institution (or campus); previous STI/HIV
  testing, vaccination or contraceptive use, as relevant to the outcome.
- Co-interventions: other sexual-health campaigns, services or programmes on campus or in the community during
  the study period that could affect the outcome and were received differently by the groups.

## Certainty of evidence

GRADE for each primary outcome (Guyatt et al., 2008), separately for randomised and non-randomised
evidence. Non-randomised evidence assessed with ROBINS-I starts at high certainty and is rated down
for risk of bias as ROBINS-I indicates (Schünemann et al., 2019). Summary of Findings tables give
absolute effects per 1,000 students, using the median control-arm risk of included studies as the
assumed baseline risk (Guyatt et al., 2013; Handbook 14.1.5 and 14.1.6.3).

## Decision thresholds

No minimal important differences are prespecified. Imprecision is rated with the null effect (RR =
1; SMD = 0) as the threshold, following the minimally contextualised approach (Zeng et al., 2022).

## Software and commands

Analyses are run in R version 4.5 or later (R Core Team, 2025) with these packages and functions:

- metafor (Viechtbauer, 2010): `escalc()` (effect sizes: `measure = "RR"`, `"SMD"`, `"MD"`); `rma()` (random effects, `method = "REML"`, `test = "knha"`, with `test = "adhoc"` when tau² = 0; `method = "DL"` and `"PM"` for sensitivity); `rma.mh()` (Mantel-Haenszel); `predict()` (prediction intervals); `confint()` (Q-profile CI for tau² and I²); `leave1out()`; `forest()`; `funnel()` and `regtest()` (small-study tests); `rma()` with `mods =` and `test = "knha"` for subgroup interaction tests.
- robvis (McGuinness and Higgins, 2021): `rob_summary()` and `rob_traffic_light()` for risk-of-bias figures.
- PRISMA2020 (Haddaway et al., 2022): `PRISMA_flowdiagram()` for the flow diagram.
- dplyr, tidyr and readr for data handling, and ggplot2 for effect-direction plots.

Data handling, transformations, checks and document rendering use Python 3 scripts, Quarto and pandoc. Exact package versions are recorded in `analysis/session_info.txt`.

## References

- Bender R, Friede T, Koch A, Kuss O, Schlattmann P, Schwarzer G, et al. Methods for evidence synthesis in the case of very few studies. Res Synth Methods. 2018;9(3):382-92. doi:10.1002/jrsm.1297. PMID: 29504289.
- Bradburn MJ, Deeks JJ, Berlin JA, Localio AR. Much ado about nothing: a comparison of the performance of meta-analytical methods with rare events. Stat Med. 2007;26(1):53-77. doi:10.1002/sim.2528. PMID: 16596572.
- Campbell M, McKenzie JE, Sowden A, Katikireddi SV, Brennan SE, Ellis S, et al. Synthesis without meta-analysis (SWiM) in systematic reviews: reporting guideline. BMJ. 2020;368:l6890. doi:10.1136/bmj.l6890. PMID: 31948937.
- DerSimonian R, Laird N. Meta-analysis in clinical trials. Control Clin Trials. 1986;7(3):177-88. doi:10.1016/0197-2456(86)90046-2. PMID: 3802833.
- Donner A, Klar N. Issues in the meta-analysis of cluster randomized trials. Stat Med. 2002;21(19):2971-80. doi:10.1002/sim.1301. PMID: 12325113.
- Egger M, Davey Smith G, Schneider M, Minder C. Bias in meta-analysis detected by a simple, graphical test. BMJ. 1997;315(7109):629-34. doi:10.1136/bmj.315.7109.629. PMID: 9310563.
- Elbourne DR, Altman DG, Higgins JPT, Curtin F, Worthington HV, Vail A. Meta-analyses involving cross-over trials: methodological issues. Int J Epidemiol. 2002;31(1):140-9. doi:10.1093/ije/31.1.140. PMID: 11914310.
- Fu R, Gartlehner G, Grant M, Shamliyan T, Sedrakyan A, Wilt TJ, et al. Conducting quantitative synthesis when comparing medical interventions: AHRQ and the Effective Health Care Program. J Clin Epidemiol. 2011;64(11):1187-97. doi:10.1016/j.jclinepi.2010.08.010. PMID: 21477993.
- Glassman JR, Potter SC, Baumler ER, Coyle KK. Estimates of intraclass correlation coefficients from longitudinal group-randomized trials of adolescent HIV/STI/pregnancy prevention programs. Health Educ Behav. 2015;42(4):545-53. doi:10.1177/1090198114568308. PMID: 25626433.
- Greenland S, Robins JM. Estimation of a common effect parameter from sparse follow-up data. Biometrics. 1985;41(1):55-68. PMID: 4005387.
- Guyatt GH, Oxman AD, Santesso N, Helfand M, Vist G, Kunz R, et al. GRADE guidelines: 12. Preparing summary of findings tables-binary outcomes. J Clin Epidemiol. 2013;66(2):158-72. doi:10.1016/j.jclinepi.2012.01.012. PMID: 22609141.
- Guyatt GH, Oxman AD, Vist GE, Kunz R, Falck-Ytter Y, Alonso-Coello P, et al. GRADE: an emerging consensus on rating quality of evidence and strength of recommendations. BMJ. 2008;336(7650):924-6. doi:10.1136/bmj.39489.470347.AD. PMID: 18436948.
- Haddaway NR, Page MJ, Pritchard CC, McGuinness LA. PRISMA2020: an R package and Shiny app for producing PRISMA 2020-compliant flow diagrams, with interactivity for optimised digital transparency and Open Synthesis. Campbell Syst Rev. 2022;18(2):e1230. doi:10.1002/cl2.1230. PMID: 36911350.
- Harbord RM, Egger M, Sterne JAC. A modified test for small-study effects in meta-analyses of controlled trials with binary endpoints. Stat Med. 2006;25(20):3443-57. doi:10.1002/sim.2380. PMID: 16345038.
- Hartung J, Knapp G. A refined method for the meta-analysis of controlled clinical trials with binary outcome. Stat Med. 2001;20(24):3875-89. doi:10.1002/sim.1009. PMID: 11782040.
- Hedges LV. Distribution theory for Glass's estimator of effect size and related estimators. J Educ Stat. 1981;6(2):107-28. doi:10.3102/10769986006002107.
- Higgins JPT, Thomas J, Chandler J, Cumpston M, Li T, Page MJ, et al., editors. Cochrane Handbook for Systematic Reviews of Interventions version 6.5 (updated August 2024). Cochrane; 2024. Available from: www.cochrane.org/handbook.
- Higgins JPT, Thompson SG. Quantifying heterogeneity in a meta-analysis. Stat Med. 2002;21(11):1539-58. doi:10.1002/sim.1186. PMID: 12111919.
- Higgins JPT, Thompson SG, Deeks JJ, Altman DG. Measuring inconsistency in meta-analyses. BMJ. 2003;327(7414):557-60. doi:10.1136/bmj.327.7414.557. PMID: 12958120.
- Higgins JPT, Thompson SG, Spiegelhalter DJ. A re-evaluation of random-effects meta-analysis. J R Stat Soc Ser A Stat Soc. 2009;172(1):137-59. doi:10.1111/j.1467-985X.2008.00552.x. PMID: 19381330.
- IntHout J, Ioannidis JP, Borm GF. The Hartung-Knapp-Sidik-Jonkman method for random effects meta-analysis is straightforward and considerably outperforms the standard DerSimonian-Laird method. BMC Med Res Methodol. 2014;14:25. doi:10.1186/1471-2288-14-25. PMID: 24548571.
- Knapp G, Hartung J. Improved tests for a random effects meta-regression with a single covariate. Stat Med. 2003;22(17):2693-710. doi:10.1002/sim.1482. PMID: 12939780.
- Langan D, Higgins JPT, Jackson D, Bowden J, Veroniki AA, Kontopantelis E, et al. A comparison of heterogeneity variance estimators in simulated random-effects meta-analyses. Res Synth Methods. 2019;10(1):83-98. doi:10.1002/jrsm.1316. PMID: 30067315.
- Mantel N, Haenszel W. Statistical aspects of the analysis of data from retrospective studies of disease. J Natl Cancer Inst. 1959;22(4):719-48. PMID: 13655060.
- McGuinness LA, Higgins JPT. Risk-of-bias VISualization (robvis): an R package and Shiny web app for visualizing risk-of-bias assessments. Res Synth Methods. 2021;12(1):55-61. doi:10.1002/jrsm.1411. PMID: 32336025.
- Parker K, Nunns M, Xiao Z, Ford T, Ukoumunne OC. Intracluster correlation coefficients from school-based cluster randomized trials of interventions for improving health outcomes in pupils. J Clin Epidemiol. 2023;158:18-26. doi:10.1016/j.jclinepi.2023.03.020. PMID: 36997102.
- Paule RC, Mandel J. Consensus values and weighting factors. J Res Natl Bur Stand. 1982;87(5):377-85. doi:10.6028/jres.087.022. PMID: 34566088.
- Peters JL, Sutton AJ, Jones DR, Abrams KR, Rushton L. Comparison of two methods to detect publication bias in meta-analysis. JAMA. 2006;295(6):676-80. doi:10.1001/jama.295.6.676. PMID: 16467236.
- R Core Team. R: a language and environment for statistical computing. Vienna: R Foundation for Statistical Computing; 2025. Available from: https://www.R-project.org/.
- Richardson M, Garner P, Donegan S. Interpretation of subgroup analyses in systematic reviews: a tutorial. Clin Epidemiol Glob Health. 2019;7(2):192-8. doi:10.1016/j.cegh.2018.05.005.
- Riley RD, Higgins JPT, Deeks JJ. Interpretation of random effects meta-analyses. BMJ. 2011;342:d549. doi:10.1136/bmj.d549. PMID: 21310794.
- ROBINS-I V2 development group. Risk Of Bias In Non-randomized Studies - of Interventions, version 2 (ROBINS-I V2): tool and guidance. Available from: https://www.riskofbias.info (no peer-reviewed publication of version 2 was found in PubMed at 27 October 2026).
- Röver C, Knapp G, Friede T. Hartung-Knapp-Sidik-Jonkman approach and its modification for random-effects meta-analysis with few studies. BMC Med Res Methodol. 2015;15:99. doi:10.1186/s12874-015-0091-1. PMID: 26573817.
- Schünemann HJ, Cuello C, Akl EA, Mustafa RA, Meerpohl JJ, Thayer K, et al. GRADE guidelines: 18. How ROBINS-I and other tools to assess risk of bias in nonrandomized studies should be used to rate the certainty of a body of evidence. J Clin Epidemiol. 2019;111:105-14. doi:10.1016/j.jclinepi.2018.01.012. PMID: 29432858.
- Shackleton N, Hale D, Bonell C, Viner RM. Intraclass correlation values for adolescent health outcomes in secondary schools in 21 European countries. SSM Popul Health. 2016;2:217-25. doi:10.1016/j.ssmph.2016.03.005. PMID: 29349141.
- Sidik K, Jonkman JN. A simple confidence interval for meta-analysis. Stat Med. 2002;21(21):3153-9. doi:10.1002/sim.1262. PMID: 12375296.
- Sterne JA, Hernán MA, Reeves BC, Savović J, Berkman ND, Viswanathan M, et al. ROBINS-I: a tool for assessing risk of bias in non-randomised studies of interventions. BMJ. 2016;355:i4919. doi:10.1136/bmj.i4919. PMID: 27733354.
- Sterne JAC, Savović J, Page MJ, Elbers RG, Blencowe NS, Boutron I, et al. RoB 2: a revised tool for assessing risk of bias in randomised trials. BMJ. 2019;366:l4898. doi:10.1136/bmj.l4898. PMID: 31462531.
- Sterne JAC, Sutton AJ, Ioannidis JPA, Terrin N, Jones DR, Lau J, et al. Recommendations for examining and interpreting funnel plot asymmetry in meta-analyses of randomised controlled trials. BMJ. 2011;343:d4002. doi:10.1136/bmj.d4002. PMID: 21784880.
- Perinpanathan T, Maiya S, van Velthoven MHH, Nguyen AT, Free C, Smith C. Mobile phone-based interventions for improving contraception use. Cochrane Database Syst Rev. 2023;CD011159.pub3. doi:10.1002/14651858.CD011159.pub3. PMID: 37458240.
- Sweeting MJ, Sutton AJ, Lambert PC. What to add to nothing? Use and avoidance of continuity corrections in meta-analysis of sparse data. Stat Med. 2004;23(9):1351-75. doi:10.1002/sim.1761. PMID: 15116347.
- Thomson HJ, Thomas S. The effect direction plot: visual display of non-standardised effects across multiple outcome domains. Res Synth Methods. 2013;4(1):95-101. doi:10.1002/jrsm.1060. PMID: 23795209.
- Veroniki AA, Jackson D, Viechtbauer W, Bender R, Bowden J, Knapp G, et al. Methods to estimate the between-study variance and its uncertainty in meta-analysis. Res Synth Methods. 2016;7(1):55-79. doi:10.1002/jrsm.1164. PMID: 26332144.
- Viechtbauer W. Bias and efficiency of meta-analytic variance estimators in the random-effects model. J Educ Behav Stat. 2005;30(3):261-93. doi:10.3102/10769986030003261.
- Viechtbauer W. Confidence intervals for the amount of heterogeneity in meta-analysis. Stat Med. 2007;26(1):37-52. doi:10.1002/sim.2514. PMID: 16463355.
- Viechtbauer W. Conducting meta-analyses in R with the metafor package. J Stat Softw. 2010;36(3):1-48. doi:10.18637/jss.v036.i03.
- Viechtbauer W, Cheung MWL. Outlier and influence diagnostics for meta-analysis. Res Synth Methods. 2010;1(2):112-25. doi:10.1002/jrsm.11. PMID: 26061377.
- World Bank. World Bank country and lending groups (country classification by income). Washington, DC: World Bank; 2026. Available from: https://datahelpdesk.worldbank.org/knowledgebase/articles/906519.
- Zeng L, Brignardello-Petersen R, Hultcrantz M, Mustafa RA, Murad MH, Iorio A, et al. GRADE Guidance 34: update on rating imprecision using a minimally contextualized approach. J Clin Epidemiol. 2022;150:216-24. doi:10.1016/j.jclinepi.2022.07.014. PMID: 35934265.
- Chinn S. A simple method for converting an odds ratio to effect size for use in meta-analysis. Stat Med. 2000;19(22):3127-31. doi:10.1002/1097-0258(20001130)19:22<3127::AID-SIM784>3.0.CO;2-M.
- Zhang J, Yu KF. What's the relative risk? A method of correcting the odds ratio in cohort studies of common outcomes. JAMA. 1998;280(19):1690-1. doi:10.1001/jama.280.19.1690. PMID: 9832001.

## Rules for marking
1. For each outcome id, apply the plan's hierarchy ("Preferred measure" and "Choosing among multiple estimates in one study") to choose the estimate the plan would use. Separate analyses named by the plan each get their own choice: dichotomous and continuous measures of OUT5 and of OUT6; the primary end point (latest follow-up); and each time window (up to 3 months, more than 3 to 12 months, more than 12 months) for which the study reports a time point.
2. Mark `analysis` on every row the chosen estimates need: the row for every arm of the comparison (all arms of a multi-arm study; combining or selecting arms is decided later), and an author-reported effect estimate when the plan uses it as primary (non-randomised studies: the estimate adjusted for the most confounders) or when the study reports no arm-level data for that outcome.
3. Mark `sensitivity` on rows used only by a sensitivity analysis named in the plan (for example adjusted estimates in RCTs, or the alternative estimate the plan names).
4. Narrative outcomes (OUT10, OUT11, and other uptake outcomes reported narratively): mark `analysis` on the rows that would be reported in the narrative synthesis (one estimate per study per outcome and time point, chosen as for pooled outcomes).
5. Mark `not_used` only when the plan clearly prefers another row of this study for the same outcome, measure type and time window, or the row is a subgroup when the whole sample is reported. Name the preferred row's key in `why`.
6. A row whose label makes its outcome, arm or time point unclear: mark `analysis` and say what is unclear.
7. Every candidate key appears exactly once in your output.

## Output
Write one JSON file to `<staging folder>\analysis_role_{{STUDY_ID}}\{{STUDY_ID}}.json` (create it with the Write tool; nothing else):

```json
{
  "study_id": "{{STUDY_ID}}",
  "agent": "analysis_role",
  "rows": [
    {"key": "<exact key>", "role": "analysis | sensitivity | not_used", "analysis": "<e.g. OUT5 dichotomous, latest follow-up; OUT5 dichotomous, 3-12 months>", "why": "<one sentence citing the plan rule; for not_used, the preferred key>"}
  ],
  "notes": "<anything the guarantor should know about this study's selection, or empty>"
}
```

Reply with one line: `DONE rows=<n> analysis=<n> sensitivity=<n> not_used=<n>`.
