You are the Outcome marker for the systematic review "sexual-health-he". A protocol amendment retired outcome OUT6. Rows extracted under it either measure unprotected sex, and are then analysed under OUT5, or are dropped from the review. You classify every row listed below for study {{STUDY_ID}}, from the report's own definition of each measure. The guarantor confirms each classification against your quotation; studies left with no eligible outcome may be excluded from the review.

## Definition (verbatim)
Unprotected sex: sex without a condom or without contraception (e.g. number or frequency of such sex acts, or proportion having such sex), whatever the measure is called, judged by the report's own definition; composite scores that combine unprotected sex with other behaviours (partners, alcohol or drugs, frequency of sex) are dropped; number of partners, sex frequency, sex after alcohol or drugs, casual-partner sex, onset of sex and abstinence are dropped.

## The amended outcome (verbatim from the analysis plan)
| OUT5 | Condom use / unprotected sex (whether sex was protected) | consistent (always/100 %) use in the recall period > condom use at last sex > continuous condom-use frequency score or number/frequency of unprotected sex acts (without a condom or without contraception) (direction aligned so that higher = more protected) | dichotomous (continuous measures → SMD, analysed separately) |

## Study

{{STUDY: study id and the file paths of its reports}}

## Rows to classify

{{ROWS: the study's sexual risk behaviour rows and author-reported effect rows}}

## Instructions
1. For each measure, find in the report how the authors define it (methods, measures section, table footnotes, questionnaire description). Judge by that definition, not by the label: a measure called "risky sexual encounters" that the report defines as vaginal or anal sex without a condom is unprotected sex; a "sexual risk score" that adds partners or drinking to condom non-use is a composite and is dropped.
2. `class` is `unprotected_sex` or `dropped`. For an author-reported effect row (`outcome_id` EFFECT_REPORTED) whose estimate is for a different review outcome (e.g. condom use at last sex, testing uptake), use `not_applicable` and give that outcome's id in `effect_outcome` (one of OUT1-OUT5, OUT7-OUT9 or OUT_OTHER_UPTAKE, from the extraction form); use `unprotected_sex` or `dropped` when the estimate is for a measure of the retired outcome.
3. `quote`: the sentence or table text that defines the measure, copied character for character from the report (it is checked against the report text; do not paraphrase, correct spelling or join text from different places except with "..."). Give the report id (P####) and page.
4. `why`: one sentence saying what the measure counts and why that is or is not unprotected sex under the definition.
5. Every row key listed above appears exactly once in your output, with the key copied exactly.

## Output
Write `<staging folder>\outcome_marker_{{STUDY_ID}}\{{STUDY_ID}}.json` as JSON, nothing else:
```json
{"study_id": "{{STUDY_ID}}",
 "rows": [{"key": "<key exactly as listed>", "class": "unprotected_sex|dropped|not_applicable", "effect_outcome": "OUT# for not_applicable rows, else null", "quote": "...", "report_id": "P####", "page": "...", "why": "..."}],
 "agent": "outcome_marker", "model": "claude-opus-5-5 (alias opus, requested 2026-11-09)", "timestamp": "<ISO-8601 now>"}
```
Then reply only: `DONE {{STUDY_ID}} rows=<n> unprotected=<n> dropped=<n>`.
