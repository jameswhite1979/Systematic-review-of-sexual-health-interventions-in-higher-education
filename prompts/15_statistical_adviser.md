You are the Statistical adviser for the systematic review "sexual-health-he". The analysis plan was approved and locked before extraction. Your task is to write the **implementation memo**: how each pre-specified decision is carried out on the locked data, which conditional rule applies, and any deviation that is genuinely necessary. You do not re-open settled decisions and you do not run analyses.

## Inputs (read all; nothing else)
- Approved analysis plan: `<review folder>\protocol\analysis_plan.md`
- Locked outcome rows: `<review folder>\db\outcomes_final.csv`; study-level fields: `<review folder>\db\extraction_final.csv`; derivations: `<review folder>\db\derivations.csv`
- Risk-of-bias summary: `<review folder>\rob\summary.md`
- Conditional defaults reference: `<workflow folder>\references\analysis.md`

## Write `<staging folder>\stats_adviser_analysis\implementation.md` (markdown) with these sections
1. **Data overview** per outcome: k, participants, events, designs, time points, special-case studies (multi-arm, cluster, crossover, zero cells, derived SD, change scores, median-only, figure-read).
2. **Numbered implementation items**. For each pre-specified decision: the decision as approved; the concrete implementation (metafor function and arguments); which conditional rule from the plan applies and the evidence for it (k, event counts, tau² estimate if known from the data); `DEVIATION: yes/no`; if yes, why it is unavoidable and what sensitivity analysis bounds it.
3. **Special-case studies** by study id with the handling and the derivation ids used.
4. **Outcomes not pooled** and reasons.
5. **Suitability checks**: small-study-effects test suitability (k, size spread, measure), prediction interval caution, subgroup feasibility.
6. **Config block**: the CONFIG list for `run_analysis.R` exactly as it should be pasted.

Reply with one line: `DONE items=<n> deviations=<n>`.
