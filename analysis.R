################################################################################
# Interventions to increase the uptake of sexual health services and condom use
# among higher education students: systematic review and meta-analysis
#
# How to run
#   1. Install R (version 4.5.2 was used) and the packages metafor (5.0-1) and
#      jsonlite (2.0.0):  install.packages(c("metafor", "jsonlite"))
#   2. Set the working directory to the folder that holds this file and the
#      data/ folder, then run:  source("analysis.R")
#      or from a terminal:      Rscript analysis.R
#
# Input (data/)
#   meta_analysis_data.csv       study-level data for every meta-analysis
#   direction_of_effect_data.csv direction of effect for results not pooled
#   prisma_counts.json           counts for the PRISMA flow diagram
#   Column definitions are in README.md.
#
# Output (output/, created by the script)
#   results.json                 every analysis in full (read by figures.py)
#   results_summary.csv          one row per analysis set and analysis
#   leave_one_out.csv            leave-one-out results
#   subgroup_tests.csv           tests for subgroup differences
#   design_interaction.csv       test for a difference between randomised and non-randomised studies
#   subgroup_levels.csv          pooled estimate within each subgroup level
#   absolute_effects.csv         absolute effects per 1000 (risk ratios only)
#   direction_of_effect_summary.csv  sign tests and Wilson CIs
#   screening_validation.csv     bound on title and abstract screening sensitivity
#   figures/                     forest, funnel, subgroup and PRISMA figures
#   session_info.txt             R and package versions used
#
# The publication forest plots (figures 2 and 3) and the effect direction plot
# (figure 4) are drawn by figures.py from output/results.json.
################################################################################

suppressPackageStartupMessages({
  library(metafor)    # meta-analysis models
  library(jsonlite)   # writes results.json
  library(grid)       # PRISMA flow diagram
})
set.seed(20261111)    # no random numbers are used; set for completeness

DATA <- "data"
OUT  <- "output"
FIG  <- file.path(OUT, "figures")
dir.create(FIG, showWarnings = FALSE, recursive = TRUE)


################################################################################
# 1. Settings 
################################################################################

SET <- list(
  min_k          = 3,       # pool only when at least three studies contribute
  re_method      = "REML",  # tau-squared estimator for the primary model
  re_test        = "knha",  # Hartung-Knapp-Sidik-Jonkman (HKSJ) confidence intervals
  tau2_zero_tol  = 1e-8,    # tau2 below this counts as zero: ad hoc HKSJ correction
  wald_if_k_le   = 4,       # Wald intervals also reported with three or four studies
  pi_caution_k   = 5,       # prediction intervals from <5 studies flagged as uncertain
  rare_events    = 0.01,    # amendment 8: Mantel-Haenszel primary only if the median
                            # control-arm risk is below 1%
  rob_exclude    = c("High", "Serious", "Critical"),  # sensitivity 1
  tau2_alt       = c("DL", "PM"),                     # sensitivity 4
  nrs_drop       = c("S0020", "S0104"),               # sensitivity 4b/4c
  small_study_k  = 10,      # small-study tests need >= 10 studies ...
  small_study_vr = 4        # ... and a largest/smallest variance ratio above 4
)

# Analysis sets: one per outcome, measure and design. Randomised (RCT) and
# non-randomised (NRS) studies are always analysed separately.
SETS <- c(
  OUT1_used_RCT = "STI or HIV testing: randomised trials",
  OUT1_acquired_RCT = "STI or HIV test acquired (appointment made): randomised trials",
  OUT1_used_NRS = "STI or HIV testing: non-randomised studies",
  OUT2_used_RCT = "Contraception use: randomised trials",
  OUT2_used_NRS = "Contraception use: non-randomised studies",
  OUT3_RCT      = "Vaccination uptake: randomised trials",
  OUT3_NRS      = "Vaccination uptake: non-randomised studies",
  OUT5_RR_RCT   = "Condom use (dichotomous): randomised trials",
  OUT5_SMD_RCT  = "Condom use (continuous): randomised trials",
  OUT5_RR_NRS   = "Condom use (dichotomous): non-randomised studies",
  OUT5_SMD_NRS  = "Condom use (continuous): non-randomised studies",
  OTHER_acquired_RCT = "Condoms obtained (bought, requested or taken): randomised trials")


################################################################################
# 2. Data
################################################################################
# meta_analysis_data.csv has one row per study comparison and data version.
#   data_version "primary" holds the values used in the primary analysis. Other
#   versions hold alternative values used only in sensitivity analyses:
#     icc_0.05             counts recomputed with an ICC of 0.05 (sensitivity 5)
#     delayed_control_only S0038 compared with its delayed control only (sens. 7)
#     short_window         S0004 and S0080 results at their short follow-up
#     adjusted_estimate    S0035 adjusted hazard ratio as log RR (sensitivity 4a)
#   data_type "arms" rows hold arm-level events/n (RR) or mean/SD/n (SMD);
#   data_type "estimate" rows hold an effect estimate (yi) and its standard error
#   (sei), on the log RR or SMD scale, pooled by the generic inverse-variance
#   method (amendment 9).
#   Counts and n may be non-integer: where clustering was ignored by the study,
#   they were divided by the design effect 1 + (m - 1) x ICC (ICC = 0.02).

dat <- read.csv(file.path(DATA, "meta_analysis_data.csv"), stringsAsFactors = FALSE,
                na.strings = c("", "NA"), encoding = "UTF-8")
dat$label <- ifelse(is.na(dat$comparison), dat$study_id,
                    paste0(dat$study_id, " (", dat$comparison, ")"))   # unique within a set
yes <- function(x) !is.na(x) & x == "yes"

# Return the rows of one analysis set for one analysis "variant". A variant is a
# list of switches; an empty list gives the primary analysis.
#   with_conditional  add studies whose inclusion was conditional (not confirmed)
#   with_sens_only    add the sensitivity-only converted estimate (S0086, OUT5)
#   exclude_converted drop estimates converted under amendment 9 (sensitivity 10)
#   drop              study ids to leave out
#   window            "short" (<= 3 months), "medium" (> 3 to 12) or "long" (> 12)
#   delayed_ctrl      sensitivity 7: drop attention/active comparators
#   icc               sensitivity 5: use the ICC 0.05 values
#   adjusted_S0035    sensitivity 4a: S0035 adjusted estimate
get_rows <- function(set, v = list()) {
  all <- dat[dat$analysis_set == set, ]
  p   <- all[all$data_version == "primary", ]
  alt <- function(lab, version) { a <- all[all$label == lab & all$data_version == version, ]; if (nrow(a)) a else NULL }
  keep <- list()
  for (i in seq_len(nrow(p))) {
    r <- p[i, ]
    if (r$inclusion == "conditional" && !isTRUE(v$with_conditional)) next
    if (r$inclusion == "sensitivity_only" && !isTRUE(v$with_sens_only)) next
    if (!is.null(v$drop) && r$study_id %in% v$drop) next
    if (r$data_type == "estimate") {
      # Converted effect estimates have no arm-level follow-up time and no
      # comparator arm, so (as in the reported analyses) they are kept in every
      # time-window and comparator sensitivity analysis.
      if (isTRUE(v$exclude_converted) && yes(r$converted_estimate)) next
      keep[[length(keep) + 1]] <- r; next
    }
    if (!is.null(v$window)) {
      if (is.na(r$window) || r$window != v$window) {
        a <- if (v$window == "short") alt(r$label, "short_window") else NULL
        if (is.null(a)) next else r <- a
      }
    }
    if (isTRUE(v$delayed_ctrl)) {
      a <- alt(r$label, "delayed_control_only")
      if (!is.null(a)) r <- a else if (yes(r$active_comparator)) next
    }
    if (isTRUE(v$adjusted_S0035)) { a <- alt(r$label, "adjusted_estimate"); if (!is.null(a)) r <- a }
    if (isTRUE(v$icc)) { a <- alt(r$label, "icc_0.05"); if (!is.null(a)) r <- a }
    keep[[length(keep) + 1]] <- r
  }
  if (!length(keep)) return(p[0, ])
  do.call(rbind, keep)
}


################################################################################
# 3. Effect sizes and models
################################################################################

# Effect sizes. Risk ratios: 0.5 added to every cell of a trial with a zero arm,
# double-zero trials excluded. Continuous outcomes: standardised mean difference
# with Hedges' small-sample correction. Outcomes that count unprotected sex
# (reverse_sign = yes) have the sign of the SMD reversed so that positive values
# always favour the intervention.
effect_sizes <- function(rows, measure) {
  rows$yi_calc <- rep(NA_real_, nrow(rows)); rows$vi_calc <- rep(NA_real_, nrow(rows))
  if (!nrow(rows)) return(rows)
  est <- rows$data_type == "estimate"
  rows$yi_calc[est] <- rows$yi[est]; rows$vi_calc[est] <- rows$sei[est]^2
  a <- !est
  if (any(a)) {
    e <- if (measure == "RR")
      escalc("RR", ai = rows$int_events[a], n1i = rows$int_n[a], ci = rows$ctrl_events[a], n2i = rows$ctrl_n[a],
             add = 0.5, to = "only0", drop00 = TRUE)
    else
      escalc("SMD", m1i = rows$int_mean[a], sd1i = rows$int_sd[a], n1i = rows$int_n[a],
             m2i = rows$ctrl_mean[a], sd2i = rows$ctrl_sd[a], n2i = rows$ctrl_n[a])
    rows$yi_calc[a] <- as.numeric(e$yi); rows$vi_calc[a] <- as.numeric(e$vi)
  }
  flip <- yes(rows$reverse_sign); rows$yi_calc[flip] <- -rows$yi_calc[flip]
  rows
}
# analysable rows (a double-zero trial has no RR and drops out here)
analysable <- function(rows) {
  d <- rows[!is.na(rows$yi_calc), ]
  data.frame(study = d$study_id, label = d$label, yi = d$yi_calc, vi = d$vi_calc,
             generic = d$data_type == "estimate", n1i = d$int_n, n2i = d$ctrl_n)
}

# Primary model: random effects, REML, HKSJ confidence interval. When tau2 is
# estimated as zero the ad hoc HKSJ correction is used, so the interval is never
# narrower than the fixed-effect interval.
fit_re <- function(d, method = SET$re_method) {
  m <- rma(yi, vi, data = d, method = method, test = SET$re_test, slab = d$label)
  note <- NULL
  if (m$tau2 < SET$tau2_zero_tol) {
    m <- rma(yi, vi, data = d, method = method, test = "adhoc", slab = d$label)
    note <- "tau2 estimated as 0: ad hoc HKSJ correction applied"
  }
  attr(m, "note") <- note; m
}

# Mantel-Haenszel risk ratio without continuity correction (arm rows only)
fit_mh <- function(rows) {
  r <- rows[rows$data_type == "arms", ]
  list(m = rma.mh(ai = r$int_events, n1i = r$int_n, ci = r$ctrl_events, n2i = r$ctrl_n, measure = "RR",
                  add = 0, to = "none", drop00 = TRUE, slab = r$label),
       rows = r)
}

has_zero  <- function(rows) { r <- rows[rows$data_type == "arms", ]; any(c(r$int_events, r$ctrl_events) == 0, na.rm = TRUE) }
# amendment 8: events are "rare" when the median control-arm risk is below 1%
is_sparse <- function(rows) { r <- rows[rows$data_type == "arms", ]; isTRUE(median(r$ctrl_events / r$ctrl_n, na.rm = TRUE) < SET$rare_events) }

back <- function(measure) if (measure == "RR") exp else identity

# Study list stored with every analysis (estimates on the analysis scale)
study_list <- function(rows, d, w = NULL) lapply(seq_len(nrow(rows)), function(j) {
  k <- match(rows$label[j], d$label)
  list(study_id = rows$study_id[j], label = rows$label[j], timepoint = rows$timepoint[j],
       yi = if (!is.na(k)) d$yi[k] else NULL, vi = if (!is.na(k)) d$vi[k] else NULL,
       weight_pct = if (!is.null(w) && !is.na(k)) unname(w[k]) else NULL)
})

# Summarise a fitted model
summ <- function(m, d, rows, measure, label, fixed = FALSE, method_label = NULL) {
  f <- back(measure); k <- m$k
  out <- list(label = label, k = k, estimate = f(as.numeric(m$b)), ci_low = f(m$ci.lb), ci_high = f(m$ci.ub), p = m$pval)
  if (!fixed) {
    pr <- predict(m)
    ci <- tryCatch(confint(m), error = function(e) NULL)   # Q-profile CIs for tau2 and I2
    out <- c(out, list(method = m$method, test = m$test, note = attr(m, "note"), tau2 = m$tau2,
      tau2_ci = if (!is.null(ci)) as.list(ci$random["tau^2", ]) else NULL,
      I2 = m$I2, I2_ci = if (!is.null(ci)) as.list(ci$random["I^2(%)", ]) else NULL,
      Q = m$QE, Q_df = k - 1, Q_p = m$QEp,
      pi_low  = if (k >= 3) f(pr$pi.lb) else NULL,
      pi_high = if (k >= 3) f(pr$pi.ub) else NULL,
      pi_caution = if (k < SET$pi_caution_k) "prediction interval from fewer than 5 studies: highly uncertain" else NULL))
    if (k <= SET$wald_if_k_le) {   # Wald (normal) interval alongside HKSJ for 3-4 studies
      mz <- rma(yi, vi, data = d, method = m$method, test = "z")
      out$wald_ci_low <- f(mz$ci.lb); out$wald_ci_high <- f(mz$ci.ub)
    }
    w <- weights(m)
  } else {
    out <- c(out, list(method = method_label, Q = m$QE, Q_p = m$QEp)); w <- NULL
    if (method_label == "MH") d <- transform(d, yi = NA, vi = NA)   # MH has no per-study inverse-variance estimate
  }
  out$studies <- study_list(rows, d, w); out
}


################################################################################
# 4. Absolute effects (risk ratios): per 1000 students, at the median, lowest
#    and highest control-arm risk of the pooled studies
################################################################################
# ctrl_risk_baseline holds each study's control-arm risk. S0008 has two
# comparisons sharing one control arm, split between them; its unsplit control
# risk (44 of 72) is entered once.
at_risk <- function(p0, est, lo, hi) {
  a <- p0 * 1000; tr <- function(x) min(1000, x)   # intervention risk truncated at 1000
  list(assumed_per_1000 = a, intervention_per_1000 = tr(a * est),
       intervention_ci_low_per_1000 = tr(a * lo), intervention_ci_high_per_1000 = tr(a * hi),
       difference_per_1000 = tr(a * est) - a, difference_ci_low = tr(a * lo) - a, difference_ci_high = tr(a * hi) - a,
       truncated_at_1000 = (a * hi) > 1000)
}
absolute <- function(rows, est, lo, hi) {
  cr <- rows$ctrl_risk_baseline[rows$data_type == "arms"]
  b <- median(cr, na.rm = TRUE); lo_r <- min(cr, na.rm = TRUE); hi_r <- max(cr, na.rm = TRUE)
  list(baseline = "median control-arm risk of contributing studies", baseline_risk = b, low_risk = lo_r, high_risk = hi_r,
       difference_per_1000 = b * (est - 1) * 1000, difference_ci_low = b * (lo - 1) * 1000, difference_ci_high = b * (hi - 1) * 1000,
       intervention_risk_per_1000 = min(1000, b * est * 1000),
       median = at_risk(b, est, lo, hi), low = at_risk(lo_r, est, lo, hi), high = at_risk(hi_r, est, lo, hi))
}


################################################################################
# 5. Run one analysis set: primary analysis, sensitivity analyses, subgroups,
#    small-study effects and a standard forest plot
################################################################################
SUBGROUPS <- c(intervention_type = "intervention_type", population_group = "population_group",
               delivery_method = "delivery_method",                                 # prespecified
               income = "income_group",                                             # prespecified: World Bank income group
               posthoc_intervention_category = "intervention_category",             # post hoc
               posthoc_onsite_provision = "onsite_provision",                       # post hoc
               posthoc_study_type = "study_type")                                   # post hoc (amendment 10)

run_set <- function(set) {
  all <- dat[dat$analysis_set == set & dat$data_version == "primary", ]
  measure <- all$measure[1]; design <- all$design[1]
  res <- list(outcome_id = all$outcome[1], set = set, design = design, type = measure, measure = measure,
              uptake = if (grepl("_used_", set)) "used" else if (grepl("_acquired_", set)) "acquired" else NULL, analyses = list())
  rows <- effect_sizes(get_rows(set), measure)
  d <- analysable(rows); k <- nrow(d); res$k <- k
  if (set == "OUT5_RR_NRS")   # eligible studies whose data could not be pooled
    res$not_poolable <- list(S0040 = "men + women not derivable: per-sex n not reported",
                             S0140 = "intervention arm only")
  f <- back(measure)

  # Fewer than three studies: study estimates only (Wald 95% CI)
  if (k < SET$min_k) {
    res$pooled <- FALSE; res$reason <- sprintf("k = %d (< %d): not pooled; study estimates reported", k, SET$min_k)
    if (k > 0) res$analyses$study_estimates <- list(label = "Study estimates", studies = lapply(seq_len(k), function(j)
      c(study_list(rows, d)[[j]], list(estimate = f(d$yi[j]), ci_low = f(d$yi[j] - 1.96 * sqrt(d$vi[j])), ci_high = f(d$yi[j] + 1.96 * sqrt(d$vi[j]))))))
    return(res)
  }
  res$pooled <- TRUE

  # ---- primary analysis (amendment 8: Mantel-Haenszel only when events are rare)
  sparse <- measure == "RR" && is_sparse(rows)
  if (sparse) {                                  # not triggered by any outcome in this review
    mh <- fit_mh(rows)
    res$analyses$primary <- summ(mh$m, d, mh$rows, measure, "Mantel-Haenszel RR, no continuity correction (rare events)", fixed = TRUE, method_label = "MH")
    res$primary_rule <- "sparse events: MH primary"
    m <- fit_re(d)
    res$analyses$s9_iv_corrected <- summ(m, d, rows, measure, "Inverse-variance RR, 0.5 correction, random effects (sensitivity 9)")
  } else {
    m <- fit_re(d)
    res$analyses$primary <- summ(m, d, rows, measure, sprintf("Random effects (%s, HKSJ)", m$method))
    res$primary_rule <- "random effects REML + HKSJ"
    if (measure == "RR") {
      mh <- fit_mh(rows)
      res$analyses$s2_fixed <- summ(mh$m, d, mh$rows, measure, "Fixed effect (Mantel-Haenszel)", fixed = TRUE, method_label = "MH")
      if (has_zero(rows)) {   # sensitivity 9: the protocol's original analysis for sets with zero-event trials
        res$analyses$s9_mh_protocol <- summ(mh$m, d, mh$rows, measure,
          "Sensitivity 9: Mantel-Haenszel RR without correction (original protocol analysis, amendment 8)", fixed = TRUE, method_label = "MH")
        res$primary_rule <- "random effects REML + HKSJ (zero-event trials present; events not rare overall, amendment 8)"
      }
    }
  }
  if (measure == "SMD") {   # sensitivity 2: fixed-effect inverse variance
    me <- rma(yi, vi, data = d, method = "EE", slab = d$label)
    res$analyses$s2_fixed <- summ(me, d, rows, measure, "Fixed effect (inverse variance)", fixed = TRUE, method_label = "EE")
  }
  pr <- res$analyses$primary
  if (measure == "RR") res$absolute <- absolute(rows, pr$estimate, pr$ci_low, pr$ci_high)

  # ---- sensitivity analyses: refit the primary model on a changed set of rows
  sub_fit <- function(lbl, v = list(), keep = NULL) {
    r2 <- get_rows(set, v); if (!is.null(keep)) r2 <- r2[keep(r2), ]
    r2 <- effect_sizes(r2, measure); d2 <- analysable(r2)
    if (nrow(d2) < SET$min_k) return(list(label = lbl, k = nrow(d2), estimable = FALSE))
    if (sparse && !isTRUE(v$adjusted_S0035)) { h <- fit_mh(r2)
      if (nrow(h$rows) >= SET$min_k) return(summ(h$m, d2, h$rows, measure, paste(lbl, "(MH)"), fixed = TRUE, method_label = "MH")) }
    summ(fit_re(d2), d2, r2, measure, lbl)
  }
  set_rows <- dat[dat$analysis_set == set, ]
  if (any(yes(set_rows$converted_estimate)))                                     # sensitivity 10
    res$analyses$s10_without_converted <- sub_fit("Sensitivity 10: excluding effect estimates converted under amendment 9", list(exclude_converted = TRUE))
  if (any(set_rows$inclusion == "sensitivity_only"))                             # sensitivity 10b
    res$analyses$s10b_with_sens_only <- sub_fit("Sensitivity 10b: adding sensitivity-only converted estimates (amendment 9)", list(with_sens_only = TRUE))
  res$analyses$s1_exclude_high_rob <- sub_fit("Excluding High (RoB 2) / Serious or Critical (ROBINS-I) overall risk of bias",
                                              keep = function(r) !(r$rob_overall %in% SET$rob_exclude))
  if (m$k >= 3) {                                                                # sensitivity 3
    l1 <- leave1out(m)
    res$analyses$s3_leave_one_out <- lapply(seq_len(m$k), function(j) list(omitted = d$label[j], estimate = f(l1$estimate[j]),
      ci_low = f(l1$ci.lb[j]), ci_high = f(l1$ci.ub[j]), tau2 = l1$tau2[j], I2 = l1$I2[j]))
  }
  for (meth in SET$tau2_alt)                                                     # sensitivity 4
    res$analyses[[paste0("s4_tau2_", meth)]] <- summ(fit_re(d, meth), d, rows, measure, paste0("Random effects (", meth, ", HKSJ)"))
  if (design == "NRS") {                                                         # sensitivity 4a-4c
    if ("S0035" %in% set_rows$study_id)
      res$analyses$s4a_S0035_adjusted <- sub_fit("4a: S0035 adjusted log HR as ln RR", list(adjusted_S0035 = TRUE))
    dr <- intersect(SET$nrs_drop, unique(set_rows$study_id))
    if (length(dr)) res$analyses$s4bc_drop <- sub_fit(paste("4b/4c: excluding", paste(dr, collapse = ", ")), list(drop = dr))
  }
  res$analyses$s5_icc_005 <- sub_fit("ICC 0.05 in every design effect", list(icc = TRUE))
  res$analyses$s6_objective_only <- sub_fit("Sensitivity 6: objectively measured outcomes only",   # records, returned kits, observed purchases
                                            keep = function(r) yes(r$objective_measure))
  res$analyses$s7_drop_active_ctrl <- sub_fit("Excluding attention/active comparators (S0038: delayed control only)", list(delayed_ctrl = TRUE))
  res$analyses$s8_internal_inconsistency <- sub_fit("Excluding studies with internal inconsistencies affecting the data",
                                                    list(drop = unique(dat$study_id[yes(dat$internal_inconsistency)])))
  if (any(set_rows$inclusion == "conditional"))
    res$analyses$with_conditional <- sub_fit("Including conditional studies (not confirmed at Gate 4)", list(with_conditional = TRUE))
  for (w in c("short", "medium", "long")) {
    x <- sub_fit(paste("Time window:", w), list(window = w)); if (x$k > 0) res$analyses[[paste0("window_", w)]] <- x
  }

  # ---- subgroups: random-effects meta-regression, Knapp-Hartung test, when at
  #      least three studies and two categories contribute (exploratory)
  for (sg in names(SUBGROUPS)) {
    v <- all[[SUBGROUPS[[sg]]]][match(d$label, all$label)]
    tab <- table(v); post <- startsWith(sg, "posthoc")
    ok <- sum(tab >= 1) >= 2 && m$k >= 3 && (!post || !any(is.na(v)))
    lbl <- paste(if (post) "Post hoc subgroup:" else "Subgroup:", sub("^posthoc_", "", sg))
    if (ok) {
      ms <- tryCatch(rma(yi, vi, mods = ~ factor(v), data = d, method = SET$re_method, test = "knha"), error = function(e) NULL)
      res$analyses[[paste0("subgroup_", sg)]] <- list(label = lbl, k = m$k, levels = as.list(tab),
        QM = if (!is.null(ms)) ms$QM else NULL, QM_p = if (!is.null(ms)) ms$QMp else NULL,
        note = "exploratory; categories with 1 study reported, not tested")
    } else res$analyses[[paste0("subgroup_", sg)]] <- list(label = lbl, skipped = sprintf("k = %d, < 2 categories or uncoded studies", m$k))
  }

  # ---- small-study effects: Peters' test (RR) or Egger's test (SMD), arm rows only
  vr <- max(d$vi) / min(d$vi); nst <- length(unique(d$study))
  if (nst >= SET$small_study_k && vr > SET$small_study_vr) {
    dd <- d[!d$generic, ]
    rg <- if (measure == "RR") regtest(dd$yi, dd$vi, ni = dd$n1i + dd$n2i, model = "rma", predictor = "ninv", method = SET$re_method)
          else regtest(dd$yi, dd$vi, model = "rma", predictor = "sei", method = SET$re_method)
    res$analyses$small_study <- list(suitable = TRUE, test = if (measure == "RR") "Peters (predictor 1/n)" else "Egger (predictor SE)",
                                     k = nst, variance_ratio = vr, z = rg$zval, p = rg$pval)
  } else res$analyses$small_study <- list(suitable = FALSE, k = nst, variance_ratio = vr,
    note = sprintf("not suitable: %d studies (min %d), variance ratio %.1f (min %d)", nst, SET$small_study_k, vr, SET$small_study_vr))
  # funnel plots: sets with a small-study test, and vaccination uptake (figure S10)
  if (isTRUE(res$analyses$small_study$suitable) || set == "OUT3_RCT") {
    png(file.path(FIG, sprintf("funnel_%s.png", set)), 1600, 1400, res = 200); funnel(m, main = SETS[[set]], xlab = if (measure == "RR") "Log risk ratio" else "Standardised mean difference (Hedges' g)", ylab = "Standard error"); dev.off()
  }

  # ---- standard forest plot (the publication versions are drawn by figures.py)
  png(file.path(FIG, sprintf("forest_%s.png", set)), 2200, 500 + 110 * m$k, res = 200)
  forest(m, transf = if (measure == "RR") exp else NULL, refline = if (measure == "RR") 1 else 0, addpred = TRUE,
         header = c("Study", if (measure == "RR") "RR [95% CI]" else "SMD [95% CI]"),
         xlab = if (measure == "RR") "Risk ratio" else "Standardised mean difference", main = SETS[[set]])
  dev.off()
  res
}

results <- list(generated = format(Sys.time(), "%Y-%m-%dT%H:%M:%S%z"),
                metafor = as.character(packageVersion("metafor")), outcomes = list())
for (s in names(SETS)) { message("Analysing ", s); results$outcomes[[s]] <- run_set(s) }

# Prespecified subgroup 2: randomised v non-randomised design. Never pooled; the
# test for a difference between designs (meta-regression with design as the
# moderator, Knapp-Hartung adjustment, primary study estimates) is descriptive.
PAIRS <- list(c("OUT1_used_RCT", "OUT1_used_NRS"), c("OUT2_used_RCT", "OUT2_used_NRS"), c("OUT3_RCT", "OUT3_NRS"),
              c("OUT5_RR_RCT", "OUT5_RR_NRS"), c("OUT5_SMD_RCT", "OUT5_SMD_NRS"))
design_test <- do.call(rbind, lapply(PAIRS, function(pr) {
  d <- do.call(rbind, lapply(pr, function(s) { o <- results$outcomes[[s]]
    st <- if (!is.null(o$analyses$primary)) o$analyses$primary$studies else o$analyses$study_estimates$studies
    data.frame(design = o$design, yi = sapply(st, function(x) as.numeric(x$yi)), vi = sapply(st, function(x) as.numeric(x$vi))) }))
  m <- rma(yi, vi, mods = ~ factor(design), data = d, method = SET$re_method, test = "knha")
  data.frame(sets = paste(pr, collapse = " v "), k_rct = sum(d$design == "RCT"), k_nrs = sum(d$design == "NRS"),
             QM = m$QM, p_difference = m$QMp)
}))
write.csv(design_test, file.path(OUT, "design_interaction.csv"), row.names = FALSE)
results$design_interaction <- design_test


################################################################################
# 6. Synthesis without meta-analysis: direction of effect and sign tests
################################################################################
# Two-sided exact sign test where at least three studies have a clear direction; Wilson 95% CI for the proportion favouring the
# intervention.
doe <- read.csv(file.path(DATA, "direction_of_effect_data.csv"), stringsAsFactors = FALSE,
                na.strings = c("", "NA"), encoding = "UTF-8")
wilson <- function(k, n, z = qnorm(0.975)) {
  p <- k / n; d <- 1 + z^2 / n; c <- (p + z^2 / (2 * n)) / d
  h <- z * sqrt(p * (1 - p) / n + z^2 / (4 * n^2)) / d
  c(max(0, c - h), min(1, c + h))
}
OUTCOMES_DOE <- c(testing = "STI/HIV testing", contraception = "Contraception use", vaccination = "Vaccination uptake",
                  condom = "Condom use", sti = "STI incidence", pregnancy = "Unintended pregnancy",
                  other = "Other uptake (condoms purchased, pregnancy tests)")
c1 <- doe[doe$comparison_type == "inactive comparator", ]
doe_sum <- do.call(rbind, lapply(names(OUTCOMES_DOE), function(o) do.call(rbind, lapply(c("RCT", "NRS"), function(ds) {
  r <- c1[c1$outcome == o & c1$design == ds, ]
  if (!nrow(r)) return(NULL)
  up <- r[r$direction == "up", ]; dn <- r[r$direction == "down", ]; clear <- rbind(up, dn)
  k <- nrow(up); n <- nrow(clear); ci <- if (n > 0) wilson(k, n) else c(NA, NA)
  data.frame(outcome = OUTCOMES_DOE[[o]], design = ds, favour_intervention = k, clear_direction = n,
             percent = if (n) 100 * k / n else NA, wilson_ci_low = 100 * ci[1], wilson_ci_high = 100 * ci[2],
             sign_test_p = if (n >= 3) binom.test(k, n, 0.5)$p.value else NA,
             inconsistent = sum(r$direction == "mixed"), not_counted = sum(r$direction %in% c("unclear", "nodata", "zero")),
             participants = sum(clear$n_allocated, na.rm = TRUE),
             participants_not_reported = sum(is.na(clear$n_allocated)))   # n is then a minimum ("n>=")
}))))
write.csv(doe_sum, file.path(OUT, "direction_of_effect_summary.csv"), row.names = FALSE)
results$direction_of_effect <- doe_sum


################################################################################
# 7. Save results
################################################################################
results$session <- capture.output(sessionInfo())
write_json(results, file.path(OUT, "results.json"), auto_unbox = TRUE, pretty = TRUE, digits = NA, na = "null", null = "null")
writeLines(capture.output(sessionInfo()), file.path(OUT, "session_info.txt"))

nz <- function(x) if (is.null(x)) NA else x
summary_rows <- list(); loo_rows <- list(); sg_rows <- list(); abs_rows <- list()
for (s in names(results$outcomes)) {
  o <- results$outcomes[[s]]
  for (a in names(o$analyses)) {
    x <- o$analyses[[a]]
    if (a == "s3_leave_one_out") { for (l in x) loo_rows[[length(loo_rows) + 1]] <- data.frame(set = s, omitted = l$omitted, estimate = l$estimate,
                                     ci_low = l$ci_low, ci_high = l$ci_high, tau2 = l$tau2, I2 = l$I2); next }
    if (startsWith(a, "subgroup_")) { sg_rows[[length(sg_rows) + 1]] <- data.frame(set = s, subgroup = sub("subgroup_", "", a), k = nz(x$k),
                                     levels = if (is.null(x$levels)) NA else paste(names(x$levels), unlist(x$levels), sep = " = ", collapse = "; "),
                                     QM = nz(x$QM), p_difference = nz(x$QM_p), skipped = nz(x$skipped)); next }
    if (a %in% c("small_study", "study_estimates")) next
    summary_rows[[length(summary_rows) + 1]] <- data.frame(set = s, measure = o$measure, analysis = a, label = x$label, k = nz(x$k),
      estimate = nz(x$estimate), ci_low = nz(x$ci_low), ci_high = nz(x$ci_high), p = nz(x$p), tau2 = nz(x$tau2), I2 = nz(x$I2),
      pi_low = nz(x$pi_low), pi_high = nz(x$pi_high), wald_ci_low = nz(x$wald_ci_low), wald_ci_high = nz(x$wald_ci_high),
      estimable = is.null(x$estimable))
  }
  if (!is.null(o$absolute)) for (lev in c("median", "low", "high")) { z <- o$absolute[[lev]]
    abs_rows[[length(abs_rows) + 1]] <- data.frame(set = s, control_risk = lev, assumed_per_1000 = z$assumed_per_1000,
      intervention_per_1000 = z$intervention_per_1000, difference_per_1000 = z$difference_per_1000,
      difference_ci_low = z$difference_ci_low, difference_ci_high = z$difference_ci_high, truncated_at_1000 = z$truncated_at_1000) }
}
write.csv(do.call(rbind, summary_rows), file.path(OUT, "results_summary.csv"), row.names = FALSE)
write.csv(do.call(rbind, loo_rows), file.path(OUT, "leave_one_out.csv"), row.names = FALSE)
write.csv(do.call(rbind, sg_rows), file.path(OUT, "subgroup_tests.csv"), row.names = FALSE)
write.csv(do.call(rbind, abs_rows), file.path(OUT, "absolute_effects.csv"), row.names = FALSE)


################################################################################
# 8. Supplementary subgroup forest plots (figures S3 to S7 and S18)
################################################################################
# One figure per subgroup variable, showing for every analysis set in which the
# variable was tested: the overall primary estimate, the pooled estimate within
# each level (REML + HKSJ; a level with one study shows that study's estimate)
# and the test for subgroup differences.
VLAB <- c(intervention_type = "Intervention type", population_group = "Population group", delivery_method = "Delivery method",
          posthoc_intervention_category = "Intervention category (post hoc)", posthoc_onsite_provision = "Onsite provision (post hoc)",
          posthoc_study_type = "Study type (post hoc)")   # figure S18
NAVY <- "#1F3864"
cap1 <- function(s) paste0(toupper(substr(s, 1, 1)), substr(s, 2, nchar(s)))
f2 <- function(x) ifelse(x >= 1000, ">999", ifelse(x > 0 & x < 0.01, "<0.01", sub("^-", "−", formatC(x, format = "f", digits = 2))))
fs <- function(x) sub("^-", "−", formatC(x, format = "f", digits = 2))
g3 <- function(x) sub("^-", "−", trimws(formatC(x, format = "fg", digits = 3)))
pv <- function(p) if (is.null(p) || is.na(p)) "not tested" else if (p < 0.001) "P<0.001" else if (p < 0.01) sprintf("P=%.3f", p) else sprintf("P=%.2f", p)

level_rows <- list(); blocks <- setNames(vector("list", length(VLAB)), names(VLAB))
FIG_ORDER <- c("OUT1_used_RCT", "OUT1_used_NRS", "OUT2_used_RCT", "OUT2_used_NRS", "OUT3_RCT",
               "OUT5_RR_RCT", "OUT5_RR_NRS", "OUT5_SMD_RCT", "OUT5_SMD_NRS")   # risk ratio sets first
for (s in FIG_ORDER) {
  o <- results$outcomes[[s]]; a <- o$analyses$primary
  if (is.null(a) || is.null(a$estimate)) next
  smd <- o$measure == "SMD"; tr <- if (smd) identity else exp
  pr <- dat[dat$analysis_set == s & dat$data_version == "primary", ]
  d <- data.frame(label = sapply(a$studies, `[[`, "label"), yi = sapply(a$studies, function(x) as.numeric(x$yi)),
                  vi = sapply(a$studies, function(x) as.numeric(x$vi)))
  for (v in names(VLAB)) {
    x <- o$analyses[[paste0("subgroup_", v)]]
    if (is.null(x) || !is.null(x$skipped)) next
    code <- pr[[SUBGROUPS[[v]]]][match(d$label, pr$label)]; code[is.na(code) | !nzchar(code)] <- "not reported"
    b <- list(set = s, smd = smd, p = x$QM_p, all = list(type = "all", lab = "All studies", k = nrow(d), est = a$estimate, lo = a$ci_low, hi = a$ci_high), levs = list())
    for (lv in sort(unique(code))) {
      dd <- d[code == lv, ]; k <- nrow(dd)
      # levels are pooled only with at least 3 studies, with the primary model's rule (ad hoc correction when tau2 = 0)
      if (k >= 3) { mm <- rma(yi, vi, data = dd, method = "REML", test = "knha")
        if (mm$tau2 < 1e-8) mm <- rma(yi, vi, data = dd, method = "REML", test = "adhoc")
        est <- mm$b[1]; lo <- mm$ci.lb; hi <- mm$ci.ub; i2 <- mm$I2 }
      else if (k == 2) { est <- NA; lo <- NA; hi <- NA; i2 <- NA }   # not pooled (fewer than 3 studies)
      else { est <- dd$yi; lo <- dd$yi - 1.96 * sqrt(dd$vi); hi <- dd$yi + 1.96 * sqrt(dd$vi); i2 <- NA }
      b$levs[[length(b$levs) + 1]] <- list(type = "lev", lab = cap1(lv), k = k, est = tr(est), lo = tr(lo), hi = tr(hi))
      level_rows[[length(level_rows) + 1]] <- data.frame(set = s, variable = v, level = lv, k = k, estimate = tr(est),
        ci_low = tr(lo), ci_high = tr(hi), I2 = i2, p_subgroup_difference = x$QM_p)
    }
    blocks[[v]][[length(blocks[[v]]) + 1]] <- b
  }
}
write.csv(do.call(rbind, level_rows), file.path(OUT, "subgroup_levels.csv"), row.names = FALSE)

# drawing (units: cm; width fits a portrait Word page)
W <- 15.9; PT <- 8.5; cx <- PT / 10; cs <- (PT - 0.5) / 10; lh <- PT / 72 * 2.54 * 1.3
f0 <- 7.8; f1 <- 11.7; xk <- 6.9; xe <- W - 0.1
H_ROW <- c(set = lh * 1.45, all = lh * 1.0, lev = lh * 0.95)
axis_h <- lh * 3.6; head_h <- lh * 2 + 0.3; gap <- 0.35
axis_for <- function(vals, smd) {
  if (smd) { tv <- pretty(c(-1, 1, range(vals)), n = 6); tv <- tv[tv >= -2 & tv <= 3]; return(list(tv = tv, tl = g3(tv), xv = identity)) }
  cand <- c(0.05, 0.1, 0.2, 0.5, 1, 2, 5, 10, 20, 50, 100); r <- range(vals)
  lo0 <- max(c(0.05, cand[cand <= min(0.5, r[1] * 0.98)])); hi0 <- min(c(100, cand[cand >= max(2, r[2] * 1.02)]))
  tv0 <- cand[cand >= lo0 & cand <= hi0]
  if (hi0 / lo0 > 150) tv0 <- tv0[tv0 %in% c(0.01, 0.1, 1, 10, 100)] else if (length(tv0) > 6) tv0 <- tv0[tv0 %in% c(0.01, 0.1, 0.5, 1, 2, 10, 100)]
  list(tv = log(tv0), tl = g3(tv0), xv = log)
}
panel_rows <- function(bl) unlist(lapply(bl, function(b) c("set", "all", rep("lev", length(b$levs)))))
draw_panel <- function(bl, smd, ytop) {
  av <- unlist(lapply(bl, function(b) c(b$all$lo, b$all$hi, sapply(b$levs, function(l) c(l$lo, l$hi))))); ax <- axis_for(av[is.finite(av)], smd)
  rng <- range(ax$tv); px <- function(v) f0 + (pmin(pmax(v, rng[1]), rng[2]) - rng[1]) / diff(rng) * (f1 - f0)
  ff <- if (smd) fs else f2; y <- ytop
  for (b in bl) {
    for (it in c(list(list(type = "set", lab = SETS[[b$set]], p = b$p)), list(b$all), b$levs)) {
      h <- H_ROW[[it$type]]; yy <- y - h / 2
      if (it$type == "set") {
        rect(0, yy - lh * 0.55, W, yy + lh * 0.55, col = "#EDEDED", border = NA)
        text(0.1, yy, it$lab, adj = 0, font = 2, cex = cx); text(xe, yy, pv(it$p), adj = 1, font = 3, cex = cs)
      } else {
        bold <- it$type == "all"
        text(0.35, yy, it$lab, adj = 0, cex = cx, font = if (bold) 2 else 1); text(xk, yy, it$k, cex = cx, font = if (bold) 2 else 1)
        if (!bold && is.na(it$est)) { text(xe, yy, sprintf("Not pooled (%d studies)", it$k), adj = 1, cex = cx, font = 3); y <- y - h; next }
        e <- ax$xv(it$est); l <- ax$xv(it$lo); hh <- ax$xv(it$hi); col <- if (bold) "black" else NAVY
        if (bold || it$k >= 2) polygon(c(px(l), px(e), px(hh), px(e)), c(yy, yy + 0.12, yy, yy - 0.12), col = col, border = col)
        else { segments(px(l), yy, px(hh), yy, col = NAVY); rect(px(e) - 0.06, yy - 0.06, px(e) + 0.06, yy + 0.06, col = NAVY, border = NAVY) }
        if (l < rng[1]) arrows(px(l) + 0.15, yy, px(l), yy, length = 0.05, col = col)
        if (hh > rng[2]) arrows(px(hh) - 0.15, yy, px(hh), yy, length = 0.05, col = col)
        text(xe, yy, sprintf("%s (%s to %s)", ff(it$est), ff(it$lo), ff(it$hi)), adj = 1, cex = cx, font = if (bold) 2 else 1)
      }
      y <- y - h
    }
  }
  segments(px(0), ytop, px(0), y, lwd = 0.7); segments(px(rng[1]), y, px(rng[2]), y, lwd = 0.7)
  for (j in seq_along(ax$tv)) { segments(px(ax$tv[j]), y, px(ax$tv[j]), y - 0.1, lwd = 0.7); text(px(ax$tv[j]), y - 0.1 - lh * 0.5, ax$tl[j], cex = cs) }
  text(px(0) - 0.12, y - 0.1 - lh * 1.45, "Favours comparator", adj = 1, cex = cs)
  text(px(0) + 0.12, y - 0.1 - lh * 1.45, "Favours intervention", adj = 0, cex = cs)
  text((f0 + f1) / 2, y - 0.1 - lh * 2.5, if (smd) "Standardised mean difference" else "Risk ratio", font = 2, cex = cx)
  y - axis_h
}
draw_head <- function(y, smd) {
  h1 <- y - lh * 0.5; h2 <- h1 - lh
  text(0, h1, "Outcome and design", adj = 0, font = 2, cex = cx); text(0, h2, "Level", adj = 0, font = 3, cex = cs)
  text(xk, h1, "Studies", font = 2, cex = cx); text(xk, h2, "(k)", cex = cs)
  text((f0 + f1) / 2, h1, if (smd) "Std. mean difference" else "Risk ratio", font = 2, cex = cx); text((f0 + f1) / 2, h2, "IV, random, 95% CI", cex = cs)
  text(xe, h1, if (smd) "SMD (95% CI)" else "Risk ratio (95% CI)", font = 2, cex = cx, adj = 1)
  text(xe, h2, "Difference between subgroups", font = 3, cex = cs, adj = 1)
  segments(0, y - head_h + 0.1, W, y - head_h + 0.1, lwd = 0.7)
  y - head_h
}
for (v in names(VLAB)) {
  bl <- blocks[[v]]; if (!length(bl)) next
  rr <- Filter(function(b) !b$smd, bl); sm <- Filter(function(b) b$smd, bl)
  ph <- function(p) if (!length(p)) 0 else head_h + sum(H_ROW[panel_rows(p)]) + axis_h
  H <- 0.2 + ph(rr) + ph(sm) + (if (length(rr) && length(sm)) gap else 0)
  png(file.path(FIG, sprintf("subgroups_%s.png", v)), width = W, height = H, units = "cm", res = 600, family = "sans", pointsize = 10)
  par(mai = c(0, 0, 0, 0), xpd = NA); plot.new(); plot.window(xlim = c(0, W), ylim = c(0, H), xaxs = "i", yaxs = "i")
  y <- H - 0.1
  if (length(rr)) { y <- draw_panel(rr, FALSE, draw_head(y, FALSE)); if (length(sm)) y <- y - gap }
  if (length(sm)) draw_panel(sm, TRUE, draw_head(y, TRUE))
  dev.off()
}


################################################################################
# 9. PRISMA 2020 flow diagram (figure 1)
################################################################################
pc  <- fromJSON(file.path(DATA, "prisma_counts.json"), simplifyVector = FALSE)
db  <- pc$databases; oth <- pc$other_methods
`%||%` <- function(a, b) if (is.null(a) || (length(a) == 1 && is.na(a))) b else a
nf <- function(x) { x <- as.numeric(x %||% 0); if (abs(x) >= 10000) formatC(x, format = "d", big.mark = " ") else formatC(x, format = "d") }   # BMJ style: 24 385
n_ <- function(x) sprintf("(n = %s)", nf(x))
reason_lines <- function(excl) {
  if (!length(excl)) return(character(0))
  v <- unlist(excl); v <- v[order(-v, names(v))]
  sprintf("%s %s", cap1(sub(" [(]E[0-9]+[)]$", "", names(v))), vapply(v, n_, ""))
}
idb <- unlist(db$identified_per_source)
n_reg <- sum(idb[grepl("[(]register[)]", names(idb))])
src_label <- function(k) switch(k, hand_search = "Hand searching", citation_chasing = "Citation searching", cap1(gsub("_", " ", k)))
# studies contributing to at least one pooled analysis, from the results above
n_ma <- length(unique(unlist(lapply(results$outcomes, function(o)
  if (isTRUE(o$pooled)) vapply(o$analyses$primary$studies, function(s) s$study_id, "") else NULL))))
nnd <- pc$studies_included_no_usable_data %||% 0; nawait <- pc$studies_awaiting_classification %||% 0
B <- list(
  A1 = c("Records identified from:", sprintf("Databases %s", n_(db$identified_total - n_reg)), sprintf("Registers %s", n_(n_reg))),
  B1 = c("Records removed before screening:", sprintf("Duplicate records %s", n_(db$duplicates_removed))),
  A2 = c("Records screened", n_(db$records_screened)),           B2 = c("Records excluded", n_(db$records_excluded)),
  A3 = c("Reports sought for retrieval", n_(db$reports_sought)), B3 = c("Reports not retrieved", n_(db$reports_not_retrieved)),
  A4 = c("Reports assessed for eligibility", n_(db$reports_assessed)),
  B4 = c(sprintf("Reports excluded %s:", n_(db$reports_excluded_total)), reason_lines(db$reports_excluded_by_reason)),
  A5 = c(sprintf("Studies included in review %s", n_(pc$studies_included)),
         sprintf("Of which included in at least one meta-analysis %s", n_(n_ma)),
         sprintf("Of which in synthesis without meta-analysis only %s", n_(pc$studies_included - n_ma - nnd)),
         sprintf("Reports describing these studies %s", n_(pc$reports_included)),
         if (nawait > 0) sprintf("Studies awaiting classification %s", n_(nawait))))
src <- unlist(oth$identified_per_source)
B$C1 <- c("Records identified from:", sprintf("%s %s", vapply(names(src), src_label, ""), vapply(src, n_, "")))
B$C2 <- c("Records screened", n_(oth$records_screened));             B$D2 <- c("Records excluded", n_(oth$records_excluded))
B$C3 <- c("Reports sought for retrieval", n_(oth$reports_sought));   B$D3 <- c("Reports not retrieved", n_(oth$reports_not_retrieved))
B$C4 <- c("Reports assessed for eligibility", n_(oth$reports_assessed))
rl <- reason_lines(oth$reports_excluded_by_reason)
B$D4 <- c(sprintf("Reports excluded %s%s", n_(oth$reports_excluded_total %||% 0), if (length(rl)) ":" else ""), rl)
PW <- 24.5; PPT <- 10   # width (cm) and font size (pt): landscape A4 text area
bar <- 0.75; g1 <- 0.3; gAB <- 0.7; gBC <- 0.9; gCD <- 0.6; avail <- PW - bar - g1 - gAB - gBC - gCD
wA <- avail * 0.24; wB <- avail * 0.31; wC <- avail * 0.215; wD <- avail - wA - wB - wC
xA <- bar + g1; xB <- xA + wA + gAB; xC <- xB + wB + gBC; xD <- xC + wC + gCD
X <- list(A = c(xA, wA), B = c(xB, wB), C = c(xC, wC), D = c(xD, wD)); X5 <- c(xA, wA + gAB + wB)
gp <- gpar(fontsize = PPT, col = "black"); gpb <- gpar(fontsize = PPT, fontface = "bold", col = "black")
plh <- PPT / 72 * 2.54 * 1.25; pad <- 0.22
cm <- function(v) unit(v, "cm")
wrap <- function(lines, wd) unlist(lapply(lines, function(s) {
  w <- strsplit(s, " ")[[1]]; out <- character(0); cur <- ""
  for (x in w) { t <- if (nzchar(cur)) paste(cur, x) else x
    if (convertWidth(stringWidth(t), "cm", valueOnly = TRUE) > wd - 2 * pad && nzchar(cur)) { out <- c(out, cur); cur <- x } else cur <- t }
  c(out, cur) }))
draw_prisma <- function(file) {
  H <- 30
  for (pass in 1:2) {   # pass 1 measures the text; pass 2 draws at the measured height
    png(file, width = PW, height = H, units = "cm", res = 600, family = "sans")
    grid.newpage(); pushViewport(viewport(gp = gp))
    L <- lapply(names(B), function(k) wrap(B[[k]], if (k == "A5") X5[2] else X[[substr(k, 1, 1)]][2])); names(L) <- names(B)
    bh <- function(k) if (is.null(L[[k]])) 0 else length(L[[k]]) * plh + 2 * pad
    rows <- lapply(1:5, function(r) max(sapply(paste0(c("A", "B", "C", "D"), r), bh)))
    hdr <- plh + 0.3; gp_ <- 0.42
    if (pass == 1) { dev.off(); H <- hdr + 0.4 + sum(unlist(rows)) + 4 * gp_ + 0.1; next }
    top <- H - 0.05
    hb <- function(x0, x1, txt, fill) { grid.roundrect(cm(x0), cm(top - hdr / 2), cm(x1 - x0), cm(hdr), just = c("left", "centre"), r = unit(0.12, "cm"), gp = gpar(fill = fill, col = NA))
                                        grid.text(txt, cm((x0 + x1) / 2), cm(top - hdr / 2), gp = gpb) }
    hb(xA, xB + wB, "Identification of studies via databases and registers", "#FFD966")
    hb(xC, xD + wD, "Identification of studies via other methods", "#D9D9D9")
    y <- top - hdr - 0.4; ytop <- numeric(5)
    for (r in 1:5) { ytop[r] <- y; y <- y - rows[[r]] - gp_ }
    box <- function(k, r, fill = "white", left = FALSE) {
      if (is.null(L[[k]])) return(invisible())
      xx <- if (k == "A5") X5 else X[[substr(k, 1, 1)]]; h <- rows[[r]]
      grid.rect(cm(xx[1]), cm(ytop[r] - h / 2), cm(xx[2]), cm(h), just = c("left", "centre"), gp = gpar(fill = fill, col = "black", lwd = 0.8))
      n <- length(L[[k]]); y0 <- ytop[r] - h / 2 + (n - 1) * plh / 2
      for (i in seq_len(n)) grid.text(L[[k]][i], if (left) cm(xx[1] + pad) else cm(xx[1] + xx[2] / 2), cm(y0 - (i - 1) * plh), just = if (left) "left" else "centre")
    }
    arr <- function(x0, y0, x1, y1) grid.lines(cm(c(x0, x1)), cm(c(y0, y1)), arrow = arrow(length = unit(0.18, "cm"), type = "closed"), gp = gpar(fill = "black", lwd = 0.8))
    for (r in 1:5) { box(paste0("A", r), r); box(paste0("B", r), r, left = r %in% c(1, 4)) }
    for (r in 1:4) { arr(xA + wA / 2, ytop[r] - rows[[r]], xA + wA / 2, ytop[r + 1]); if (!is.null(L[[paste0("B", r)]])) arr(xA + wA, ytop[r] - rows[[r]] / 2, xB, ytop[r] - rows[[r]] / 2) }
    for (r in 1:4) { box(paste0("C", r), r, "#F2F2F2"); box(paste0("D", r), r, "#F2F2F2", left = r == 4 && length(L$D4) > 1) }
    for (r in 1:3) arr(xC + wC / 2, ytop[r] - rows[[r]], xC + wC / 2, ytop[r + 1])
    for (r in 2:4) arr(xC + wC, ytop[r] - rows[[r]] / 2, xD, ytop[r] - rows[[r]] / 2)
    yi <- ytop[5] - rows[[5]] / 2
    grid.lines(cm(c(xC + wC / 2, xC + wC / 2)), cm(c(ytop[4] - rows[[4]], yi)), gp = gpar(lwd = 0.8))
    arr(xC + wC / 2, yi, X5[1] + X5[2], yi)
    pb <- function(r0, r1, txt) { y1 <- ytop[r0]; y0 <- ytop[r1] - rows[[r1]]
      grid.roundrect(cm(0), cm((y0 + y1) / 2), cm(bar), cm(y1 - y0), just = c("left", "centre"), r = unit(0.15, "cm"), gp = gpar(fill = "#BDD7EE", col = NA))
      grid.text(txt, cm(bar / 2), cm((y0 + y1) / 2), rot = 90, gp = gpb) }
    pb(1, 1, "Identification"); pb(2, 4, "Screening"); pb(5, 5, "Included")
    dev.off()
  }
}
draw_prisma(file.path(FIG, "prisma_flow.png"))


################################################################################
# 10. Bound on the sensitivity of title and abstract screening
################################################################################
# After screening, a human reviewer blind-screened a random sample of the records
# the language model agents had excluded and found no eligible record. With 0 of
# n_sampled found, the exact (Clopper-Pearson) one-sided upper 95% bound on the
# proportion of excluded records that were eligible is 1 - 0.05^(1 / n_sampled).
# Applied to all excluded records, this gives the largest number of missed
# eligible records consistent with the sample and, with the eligible records the
# agents kept, the lowest sensitivity consistent with the sample.
SCR <- list(n_excluded = 13617,   # records excluded by the agents
            n_sampled  = 997,     # random sample of those, screened blind by a human
            n_found    = 0,       # eligible records found in the sample
            n_kept     = 384)     # eligible records carried forward by the agents
upper <- 1 - 0.05^(1 / SCR$n_sampled)                          # equals qbeta(0.95, 1, n_sampled) when none are found
stopifnot(SCR$n_found == 0, abs(upper - qbeta(0.95, 1, SCR$n_sampled)) < 1e-12)
missed_max <- upper * SCR$n_excluded
scr <- data.frame(n_excluded = SCR$n_excluded, n_sampled = SCR$n_sampled, n_found = SCR$n_found,
                  false_exclusion_upper95 = upper, missed_eligible_upper95 = missed_max,
                  eligible_kept = SCR$n_kept, sensitivity_point = 1,
                  sensitivity_lower95 = SCR$n_kept / (SCR$n_kept + missed_max))
write.csv(scr, file.path(OUT, "screening_validation.csv"), row.names = FALSE)

message("Done. Results are in ", normalizePath(OUT))
