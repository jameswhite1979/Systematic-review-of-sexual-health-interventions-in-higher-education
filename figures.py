"""Publication figures for the paper, drawn from the saved results.

    Figure 2  Uptake of sexual health services: (A) STI/HIV testing, (B) contraception use,
              (C) vaccination uptake (forest plots, risk ratio scale)
    Figure 3  Condom use: (A) dichotomous measures (risk ratio), (B) continuous measures
              (standardised mean difference)
    Figure 4  Effect direction plot for results not included in a meta-analysis

How to run (after analysis.R, from the same folder):
    pip install matplotlib
    python figures.py

Inputs:  output/results.json (written by analysis.R), data/meta_analysis_data.csv,
         data/direction_of_effect_data.csv
Outputs: output/figures/fig2_uptake.png/.pdf, fig3_condom_use.png/.pdf,
         fig4_effect_direction.png/.pdf

No statistics are computed here: every estimate, confidence interval, weight and
heterogeneity statistic is read from output/results.json.
"""
import csv
import json
import math
import os
import re

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyArrow, Polygon

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "output", "figures")
os.makedirs(OUT, exist_ok=True)

RES = json.load(open(os.path.join(HERE, "output", "results.json"), encoding="utf-8"))["outcomes"]
DATA = [r for r in csv.DictReader(open(os.path.join(HERE, "data", "meta_analysis_data.csv"), encoding="utf-8"))
        if r["data_version"] == "primary"]
DOE = list(csv.DictReader(open(os.path.join(HERE, "data", "direction_of_effect_data.csv"), encoding="utf-8")))

from matplotlib import font_manager
_have = {f.name for f in font_manager.fontManager.ttflist}
plt.rcParams["font.family"] = next((f for f in ("Arial", "Liberation Sans", "Helvetica") if f in _have), "DejaVu Sans")
NAVY = "#1F3864"


def num(x):
    return float(x) if x not in ("", None) else None


# Study details for each comparison, keyed by (analysis set, comparison label used in results.json)
INFO = {}
for r in DATA:
    label = r["study_id"] + (f" ({r['comparison']})" if r["comparison"] else "")
    n1, n2 = num(r["int_n_unadjusted"]), num(r["ctrl_n_unadjusted"])
    INFO[(r["analysis_set"], label)] = dict(
        study=r["study"], comparison=r["comparison"], type=r["figure_type"], rob=r["rob_overall"],
        flip=r["reverse_sign"] == "yes", converted=r["data_type"] == "estimate",
        # n analysed before any adjustment for clustering
        n=(n1 + n2) if (n1 is not None and n2 is not None) else num(r["n_total_unadjusted"]))


# ---------------------------------------------------------------------------------------------
# Figures 2 and 3: forest plots
# ---------------------------------------------------------------------------------------------
FS = 8.5   # font size (pt)
SHORT = {"education alone": "education", "education + testing": "+ testing"}


def rows_for(setname):
    """Study rows and pooled result of one analysis set (primary analysis)."""
    o = RES[setname]
    a = o["analyses"].get("primary")
    pooled = a is not None and a.get("estimate") is not None
    studies = a["studies"] if pooled else o["analyses"]["study_estimates"]["studies"]
    out = []
    for s in studies:
        i = INFO[(setname, s["label"])]
        se = math.sqrt(s["vi"])
        lab = i["study"] + (f" ({SHORT.get(i['comparison'], i['comparison'])})" if i["comparison"] else "")
        lab += "†" if i["flip"] else ""   # dagger: sign reversed
        out.append(dict(lab=lab, n=i["n"], cat=i["type"], rob=i["rob"], yi=s["yi"],
                        lo=s["yi"] - 1.96 * se, hi=s["yi"] + 1.96 * se, w=s.get("weight_pct")))
    return out, (a if pooled else None)


def fmt(v):
    return f"{v:.2f}".replace("-", "−")


def forest_figure(panels, fname):
    """panels: list of dict(letter, title, sets=[(design label, set)], axis=dict(log, xlim, ticks, measure, key))"""
    items = []
    order = {"Skills": 0, "Brief": 1, "Digital": 2, "Other": 3}

    def year(x):
        m = re.search(r"(\d{4})", x["lab"])
        return int(m.group(1)) if m else 0

    for pi, P in enumerate(panels):
        if pi:
            items.append(("gap", "", None, P))
        items.append(("panel", f"{P['letter']}  {P['title']}", None, P))
        for dl, sn in P["sets"]:
            items.append(("design", dl, None, P))
            srs, pooled = rows_for(sn)
            # studies ordered by intervention type, then year
            for s in sorted(srs, key=lambda x: (order.get(x["cat"], 4), year(x), x["lab"])):
                items.append(("study", s["lab"], s, P))
            if pooled:
                items.append(("pooled", "Subtotal", pooled, P))
                ptxt = (f"Heterogeneity: τ²={pooled['tau2']:.2f}; I²={pooled['I2']:.0f}%; 95% prediction interval "
                        f"{fmt(pooled['pi_low'])} to {fmt(pooled['pi_high'])}; test for overall effect "
                        + ("P<0.001" if pooled["p"] < 0.001 else f"P={pooled['p']:.2f}"))
                items.append(("het", ptxt, None, P))
            else:
                items.append(("het", "Not pooled (fewer than three studies)", None, P))
        last = pi == len(panels) - 1 or panels[pi + 1]["axis"]["key"] != P["axis"]["key"]
        if last:
            items.append(("axis", "", None, P))

    W, rh, top = 17.0, 0.37, 1.05   # cm
    H = top + sum(1.35 if k == "axis" else (rh * 0.5 if k == "gap" else rh) for k, *_ in items) + 0.15
    fig = plt.figure(figsize=(W / 2.54, H / 2.54))
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_xlim(0, W); ax.set_ylim(H, 0); ax.axis("off")
    cS, cN, cC, cR, p0, p1, cE, cW = 0.05, 5.1, 5.3, 7.0, 9.2, 11.85, 15.25, 16.95   # column positions
    for x, t, ha in [(cS, "Study", "left"), (cN, "n", "right"), (cC, "Type", "left"), (cR, "Risk of bias", "left"),
                     (cE, "Estimate (95% CI)", "right"), (cW, "Weight (%)", "right")]:
        ax.text(x, top - 0.45, t, fontsize=FS, fontweight="bold", ha=ha, va="center")
    ax.plot([0.03, W - 0.03], [top - 0.12, top - 0.12], color="black", lw=0.6)
    y = top
    seg_top = top
    for kind, text, d, P in items:
        A = P["axis"]; log = A["log"]; lo_, hi_ = A["xlim"]
        f = math.log if log else (lambda v: v)
        X = lambda v: p0 + (p1 - p0) * (f(min(max(v, lo_), hi_)) - f(lo_)) / (f(hi_) - f(lo_))
        tr = math.exp if log else (lambda v: v)
        if kind == "axis":
            ref = 1 if log else 0
            ax.plot([X(ref)] * 2, [seg_top, y], color="black", lw=0.6)
            ax.plot([p0, p1], [y + 0.02, y + 0.02], color="black", lw=0.6)
            for t in A["ticks"]:
                ax.plot([X(t)] * 2, [y + 0.02, y + 0.12], color="black", lw=0.6)
                ax.text(X(t), y + 0.33, f"{t:g}".replace("-", "−"), fontsize=FS, ha="center", va="center")
            ax.text(X(ref) - 0.1, y + 0.7, "Favours comparator", fontsize=FS, ha="right", va="center")
            ax.text(X(ref) + 0.1, y + 0.7, "Favours intervention", fontsize=FS, ha="left", va="center")
            ax.text((p0 + p1) / 2, y + 1.08, A["measure"] + (" (log scale)" if log else ""), fontsize=FS,
                    ha="center", va="center", fontweight="bold")
            y += 1.35; seg_top = y
            continue
        if kind == "gap":
            y += rh * 0.5
            continue
        yc = y + rh / 2
        if kind == "panel":
            ax.text(cS, yc, text, fontsize=FS + 0.5, fontweight="bold", va="center")
        elif kind == "design":
            ax.text(cS, yc, text, fontsize=FS, fontstyle="italic", va="center")
        elif kind == "study":
            ax.text(cS + 0.15, yc, text, fontsize=FS, va="center")
            ax.text(cN, yc, f"{d['n']:.0f}" if d["n"] else "NR", fontsize=FS, va="center", ha="right")
            ax.text(cC, yc, d["cat"], fontsize=FS, va="center")
            ax.text(cR, yc, d["rob"], fontsize=FS, va="center")
            e, lo, hi = tr(d["yi"]), tr(d["lo"]), tr(d["hi"])
            ax.plot([X(lo), X(hi)], [yc, yc], color=NAVY, lw=0.8)
            if hi > hi_:
                ax.annotate("", xy=(p1, yc), xytext=(p1 - 0.25, yc), arrowprops=dict(arrowstyle="->", color=NAVY, lw=0.8))
            if lo < lo_:
                ax.annotate("", xy=(p0, yc), xytext=(p0 + 0.25, yc), arrowprops=dict(arrowstyle="->", color=NAVY, lw=0.8))
            sz = 0.05 + 0.15 * math.sqrt((d["w"] or 6) / 30)   # marker size grows with weight
            ax.add_patch(Polygon([[X(e) - sz, yc], [X(e), yc - sz * 0.9], [X(e) + sz, yc], [X(e), yc + sz * 0.9]], color=NAVY))
            ax.text(cE, yc, f"{fmt(e)} ({fmt(lo)} to {fmt(hi)})", fontsize=FS, va="center", ha="right")
            ax.text(cW, yc, f"{d['w']:.1f}" if d["w"] is not None else "", fontsize=FS, va="center", ha="right")
        elif kind == "pooled":
            e, lo, hi = d["estimate"], d["ci_low"], d["ci_high"]
            ax.text(cS + 0.15, yc, text, fontsize=FS, fontweight="bold", va="center")
            ax.add_patch(Polygon([[X(lo), yc], [X(e), yc - 0.13], [X(hi), yc], [X(e), yc + 0.13]], color="black"))
            ax.text(cE, yc, f"{fmt(e)} ({fmt(lo)} to {fmt(hi)})", fontsize=FS, fontweight="bold", va="center", ha="right")
            ax.text(cW, yc, "100.0", fontsize=FS, fontweight="bold", va="center", ha="right")
        elif kind == "het":
            ax.text(cS + 0.15, yc, text, fontsize=FS, va="center", bbox=dict(fc="white", ec="none", pad=0.6))
        y += rh
    for ext in ("png", "pdf"):
        fig.savefig(os.path.join(OUT, f"{fname}.{ext}"), dpi=600 if ext == "png" else None)
    plt.close(fig)
    print("saved", fname)


RR = dict(log=True, xlim=(0.05, 20), ticks=(0.1, 0.3, 1, 3, 10), measure="Risk ratio", key="rr")
SMD = dict(log=False, xlim=(-1.5, 2.5), ticks=(-1, 0, 1, 2), measure="Standardised mean difference", key="smd")
RCT, NRS = "Randomised trials", "Non-randomised studies"
forest_figure([dict(letter="A", title="STI/HIV testing", sets=[(RCT, "OUT1_used_RCT"), (NRS, "OUT1_used_NRS")], axis=RR),
               dict(letter="B", title="Contraception use", sets=[(RCT, "OUT2_used_RCT"), (NRS, "OUT2_used_NRS")], axis=RR),
               dict(letter="C", title="Vaccination uptake", sets=[(RCT, "OUT3_RCT"), (NRS, "OUT3_NRS")], axis=RR)],
              "fig2_uptake")
forest_figure([dict(letter="A", title="Condom use (dichotomous measures)", sets=[(RCT, "OUT5_RR_RCT"), (NRS, "OUT5_RR_NRS")], axis=RR),
               dict(letter="B", title="Condom use (continuous measures)", sets=[(RCT, "OUT5_SMD_RCT"), (NRS, "OUT5_SMD_NRS")], axis=SMD)],
              "fig3_condom_use")


# ---------------------------------------------------------------------------------------------
# Figure 4: effect direction plot (results compared with an inactive comparator)
# ---------------------------------------------------------------------------------------------
# Each arrow is one study's result for one outcome: right favours the intervention, left the
# comparator, double-headed = inconsistent. Length = number allocated (log scale; drawn at 100
# when not reported). Colour = overall risk of bias. As in the published figure, the two trials
# whose outcome combined booking an appointment with vaccination (flag "booked") are not drawn;
# they are counted in the sign test for vaccination (see output/direction_of_effect_summary.csv).
OUTCOMES = [("testing", "STI/HIV testing"), ("contraception", "Contraception use"), ("vaccination", "Vaccination uptake"),
            ("condom", "Condom use"), ("sti", "STI incidence"), ("pregnancy", "Unintended pregnancy"),
            ("other", "Other uptake (condoms purchased, pregnancy tests)")]
DESIGN = {"RCT": "Randomised", "NRS": "Non-randomised"}
RED, AMBER, GREEN = "#C0392B", "#E69F00", "#009E73"
ROBCOL = {"High": RED, "Critical": RED, "Some concerns": AMBER, "Serious": AMBER, "Low": GREEN, "Moderate": GREEN}
ROBORD = {"Low": 0, "Moderate": 0, "Some concerns": 1, "Serious": 1, "High": 2, "Critical": 2}

c1 = [r for r in DOE if r["comparison_type"] == "inactive comparator" and r["flag"] != "booked"]
plotrows = []
for o, lab in OUTCOMES:
    rs = [r for r in c1 if r["outcome"] == o and r["direction"] in ("up", "down", "mixed")]
    if not rs:
        continue
    plotrows.append(("group", lab, None))
    for r in sorted(rs, key=lambda r: (r["design"] != "RCT", ROBORD.get(r["rob_overall"], 3), r["study"])):
        plotrows.append(("row", r["study"], r))

W, rh, FS4 = 17.0, 0.39, 9
H = 1.6 + rh * len(plotrows) + 2.0
fig = plt.figure(figsize=(W / 2.54, H / 2.54))
ax = fig.add_axes([0, 0, 1, 1])
ax.set_xlim(0, W); ax.set_ylim(H, 0); ax.axis("off")
xs, xd, xn, x0, x1 = 0.2, 5.6, 9.5, 10.0, 16.6
mid = (x0 + x1) / 2
half = (x1 - x0) / 2
ax.text(xs, 0.9, "Study", fontsize=FS4 + 0.5, fontweight="bold", va="center")
ax.text(xd, 0.9, "Design", fontsize=FS4 + 0.5, fontweight="bold", va="center")
ax.text(xn, 0.9, "n", fontsize=FS4 + 0.5, fontweight="bold", va="center", ha="right")
ax.text(mid, 0.6, "Number allocated", fontsize=FS4 + 0.5, fontweight="bold", va="center", ha="center")
ax.text(mid, 1.1, "(log scale)", fontsize=FS4, va="center", ha="center")


def L(n):   # arrow length: log10(n) from 10**0.5 to 10**4 maps onto half the panel
    return half * (math.log10(max(int(n), 10)) - 0.5) / (4.0 - 0.5)


ytop = y = 1.5
for kind, text, r in plotrows:
    yc = y + rh / 2
    if kind == "group":
        ax.text(xs, yc, text, fontsize=FS4 + 0.5, fontweight="bold", va="center")
    else:
        ax.text(xs + 0.25, yc, text, fontsize=FS4, va="center")
        ax.text(xd, yc, DESIGN[r["design"]], fontsize=FS4, va="center")
        ax.text(xn, yc, r["n_allocated"] or "NR", fontsize=FS4, va="center", ha="right")
        ln = L(r["n_allocated"]) if r["n_allocated"] else L(100)
        kw = dict(width=0.16, head_width=0.32, head_length=0.28, length_includes_head=True,
                  color=ROBCOL.get(r["rob_overall"], "#888888"), lw=0)
        if r["direction"] in ("up", "mixed"):
            ax.add_patch(FancyArrow(mid, yc, ln, 0, **kw))
        if r["direction"] in ("down", "mixed"):
            ax.add_patch(FancyArrow(mid, yc, -ln, 0, **kw))
    y += rh
ax.plot([mid, mid], [ytop, y], color="#555555", lw=0.8)
ax.add_patch(plt.Rectangle((x0, ytop - 0.05), x1 - x0, y - ytop + 0.1, fill=False, ec="#999999", lw=0.6))
for v in (10, 100, 1000, 10000):
    for sgn in (1, -1):
        xv = mid + sgn * L(v)
        ax.plot([xv, xv], [y + 0.05, y + 0.18], color="#555555", lw=0.6)
        ax.text(xv, y + 0.45, f"{v:,}".replace(",", " "), fontsize=FS4 - 1.5, ha="center", va="center")
ax.text(mid - 0.15, y + 0.95, "← Favours comparator", fontsize=FS4 - 1, ha="right", va="center")
ax.text(mid + 0.15, y + 0.95, "Favours intervention →", fontsize=FS4 - 1, ha="left", va="center")
ax.text(xs, y + 1.6, "Risk of bias:", fontsize=FS4, va="center", fontweight="bold")
for i, (lab, c) in enumerate([("Some concerns or serious", AMBER), ("High or critical", RED)]):
    xx = xs + 2.4 + i * 5.2
    ax.add_patch(plt.Rectangle((xx, y + 1.48), 0.5, 0.24, color=c))
    ax.text(xx + 0.7, y + 1.6, lab, fontsize=FS4, va="center")
for ext in ("png", "pdf"):
    fig.savefig(os.path.join(OUT, f"fig4_effect_direction.{ext}"), dpi=400 if ext == "png" else None)
plt.close(fig)
print("saved fig4_effect_direction")
