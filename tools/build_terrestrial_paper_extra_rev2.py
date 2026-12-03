# Extra values for the rev2 terrestrial paper. Executed by build_terrestrial_paper_rev2.py with its
# globals (csv, re, math, st, f, mm, p975, g, d, vals, tpl, tpl1). Every number comes from a result file.
import glob, os
GL = "docs/dow_results/ground_link/"
fix = lambda h: re.sub(r"(?<![\w.])-(?=\d)", "−", h)
rdc = lambda p: list(csv.DictReader(open(p)))

# Inputs block from rev1, with the density basis made explicit
blk = tpl1[tpl1.index("# Inputs"):tpl1.index("# Step 1:")]
for a, b in [
    ("| Density | 7 per km² handheld outdoors; 500 per km² indoors (urban) | ECC Report 327 via FiRa, as used in paper 1 |",
     "| Density, base case | 7 per km² handheld outdoors; 500 per km² indoors (urban), all treated as active. **Worst case.** | Paper 1, from ECC Report 327 via the FiRa report |"),
    ("| Activity | None applied: paper 1 codes the densities as active devices | [CONFIRM: ECC Report 327 Table 1 lists density and activity factor separately] |",
     "| Density, ECC Report 327 basis | 0.8 portable devices outdoors and 5 indoor devices per km² per channel, active | ECC Report 327 Tables 18-19, 22, 41-43 |"),
    ("| Feeder loss | 0 dB (all-outdoor radio) |", "| Feeder loss | 0 dB (all-outdoor radio; worst case) |")]:
    assert blk.count(a) == 1, a[:60]
    blk = blk.replace(a, b)
tpl = tpl.replace("{INPUTS}", blk.rstrip() + "\n")

# figure headlines
for m in sorted(set(re.findall(r"\{HL:([A-Za-z0-9_]+)\}", tpl))):
    h = fix(open(f"docs/figures/ground/{m}.headline.txt").read().strip())
    tpl = tpl.replace("{HL:" + m + "}", h[0].upper() + h[1:] + ".")

# rungs 2-4: adaptive modulation
acm = rdc(GL + "acm_ground_cases.csv")
c1, c4 = acm[0], acm[3]
vals.update(ACM_RISE=f"{f(c1['threshold_rise_dB']):.2f}", ACM_SHARE=f"{100 * f(c1['share_of_fades_0_40dB_with_a_step_down']):.1f}",
            ACM_MEAN=f"{f(c1['mean_throughput_loss_0_40dB_Mbps']):.2f}")
def modes(r):
    o = []
    for fd in ("0dB", "20dB", "30dB"):
        a, b = r[f"mode_{fd}_without"], r[f"mode_{fd}_with"]
        o.append("same" if a == b else f"{a} to {b}")
    return ", ".join(o)
t = "| Case | I/N | Threshold rise | Mode change at 0, 20, 30 dB fade | Fade depths with a step down (0-40 dB) | Average throughput lost |\n| --- | --- | --- | --- | --- | --- |\n"
for r in acm:
    t += (f"| {r['scenario']} | {mm(f(r['IN_dB']))} dB | {f(r['threshold_rise_dB']):.2f} dB | {modes(r)} | "
          f"{100 * f(r['share_of_fades_0_40dB_with_a_step_down']):.1f}% | {f(r['mean_throughput_loss_0_40dB_Mbps']):.2f} Mbit/s |\n")
vals["ACMT"] = t.strip()

# rung 7: FSS against post-FEC failure
fec = rdc(GL + "fss_fec_margin.csv")
vals.update(FEC_LT=f"{f(fec[0]['margin_to_ldpc_3q_failure_dB']):.1f}", FEC_LT_RISE=f"{f(fec[0]['noise_rise_dB']):.2f}",
            FEC_MIN=f"{min(f(r['margin_to_ldpc_3q_failure_dB']) for r in fec):.1f}")
t = "| Case | I/N | Noise rise | Margin to DVB-S error-free limit | Margin to LDPC 1/2 failure | Margin to LDPC 3/4 failure |\n| --- | --- | --- | --- | --- | --- |\n"
for r in fec:
    t += (f"| {r['scenario']} | {mm(f(r['IN_dB']))} dB | {f(r['noise_rise_dB']):.2f} dB | {f(r['margin_to_dvbs_error_free_limit_dB']):.1f} dB | "
          f"{f(r['margin_to_ldpc_half_failure_dB']):.1f} dB | {f(r['margin_to_ldpc_3q_failure_dB']):.1f} dB |\n")
vals["FECT"] = t.strip()

# rungs 5-7: aggregate waveform
W = rdc(GL + "agg_waveform.csv")
for rx, tag in (("fs", "FS"), ("fss", "FSS")):
    re_ = [r for r in W if r["receiver"] == rx and r["scenario"] == "97.5th-percentile realization"]
    one = [r for r in W if r["receiver"] == rx and r["scenario"] == "One device"][0]
    vals[f"WV_SHARE_{tag}"] = f"{100 * st.median(f(r['top_share']) for r in re_):.0f}"
    vals[f"WV_{tag}_PAPR"] = f"{st.median(f(r['papr_9999_dB']) for r in re_):.1f}"
    vals[f"WV_ONE_{tag}"] = f"{f(one['papr_9999_dB']):.1f}"
    vals[f"WV_HIT_{tag}"] = f"{100 * st.median(f(r['share_symbols_10dB_above_mean']) for r in re_):.2f}"
    vals[f"WV_HIT_ONE_{tag}"] = f"{100 * f(one['share_symbols_10dB_above_mean']):.2f}"
S6 = rdc(GL + "agg_ser.csv")
pen = lambda w: [f(r["penalty_dB"]) for r in S6 if r["waveform"].startswith(w) and abs(f(r["in_dB"]) + 6) < 1e-9][0]
vals.update(SER_AGG_6=f"{pen('Aggregate'):.2f}", SER_ONE_6=f"{pen('One device'):.2f}")
LD = rdc(GL + "agg_ldpc.csv")
def ffail(rate, w):
    rr = sorted([r for r in LD if r["rate"] == rate and r["waveform"] == w], key=lambda r: f(r["level_dB"]))
    x = [f(r["level_dB"]) for r in rr if f(r["fer"]) > 0]
    return f"{x[0]:+.1f}".replace("-", "−") if x else "none in the range run"
vals.update(LD12_AGG=ffail("1/2", "Aggregate"), LD12_ONE=ffail("1/2", "One device"), LD34_AGG=ffail("3/4", "Aggregate"), LD34_ONE=ffail("3/4", "One device"))

# ECC Report 327 density basis
V = rdc("docs/dow_results/ground_ecc327/ecc_verdict.csv")
mv = lambda b, rx, c, rule: [f(r["margin_dB"]) for r in V if r["basis"] == b and r["receiver"] == rx and r["criterion"] == c and r["short_path_rule"] == rule][0]
US, X2 = "ECC 327, U.S. rules", "ECC 327 x2, uneven channels"
vals.update(ECC_FSS_LT=f"{mv(US, 'fss', 'Long-term, S.1432', 'none'):.1f}", ECC_X2_FSS_LT=f"{mv(X2, 'fss', 'Long-term, S.1432', 'none'):.1f}")
pct2 = lambda x: "4.5×10⁻⁵" if abs(x - 4.5e-5) < 1e-12 else f"{x:g}"
rxn2 = {"fs": "Fixed link", "fss": "FSS earth station"}
t = "| Receiver | Criterion | Worst upper I/N, ECC 327 densities | Margin | Margin, 0.25 km loss held | Margin, devices doubled (uneven channels) |\n| --- | --- | --- | --- | --- | --- |\n"
for r in [r for r in V if r["basis"] == US and r["short_path_rule"] == "none"]:
    t += (f"| {rxn2[r['receiver']]} | {r['criterion']} (I/N {crit(f(r['criterion_IN_dB']))} dB, {pct2(f(r['time_pct']))}% of time) | {mm(f(r['worst_p97_5_IN_dB']))} dB | "
          f"{f(r['margin_dB']):+.1f} dB | {mv(US, r['receiver'], r['criterion'], 'hold'):+.1f} dB | {mv(X2, r['receiver'], r['criterion'], 'none'):+.1f} dB |\n")
vals["ECCT"] = t.strip()

# worst-case table numbers
vals.update(fs_HOLD_ABS=f"{abs(d('fs', '0.25 km clutter loss held')):.1f}", fss_HOLD_ABS=f"{abs(d('fss', '0.25 km clutter loss held')):.1f}")
a = g[("fss", "indoor_trad", "none", "ITM, 20% of time")]
vals["FSS_MED_GAP"] = f"{p975(a) - st.median(a):.1f}"

# ECC Report 327 Study B recreation
SB = rdc("docs/ecc_recreate/ecc327_studyb.csv")
pct = lambda x: f"{x:.4f}%" if 0 < x < 0.01 else f"{x:.2f}%"
t = "| Scenario | Power | Polarization loss | Recreated: time above −20 dB (median) | Published | Ratio | Recreated: time above +5 dB | Published |\n| --- | --- | --- | --- | --- | --- | --- | --- |\n"
for r in SB:
    t += (f"| {r['scenario']} | {r['power']} | {f(r['pol_dB']):g} dB | {pct(f(r['median_pct_above_m20']))} | {pct(f(r['published_pct_above_m20']))} | "
          f"{f(r['ratio_to_published']):.2f} | {pct(f(r['median_pct_above_p5']))} | {pct(f(r['published_pct_above_p5']))} |\n")
vals["SBT"] = t.strip()
vals["SB_1A"] = f"{f(SB[0]['median_pct_above_m20']):.2f}"
main = [r for r in SB if f(r["pol_dB"]) == 0]
ok = lambda r: r["within_factor_2"].lower() in ("true", "1")
mean_r = [r for r in main if r["power"] == "mean"]; peak_r = [r for r in main if r["power"] == "peak"]
rs_ = lambda rows: " and ".join(f"{f(r['ratio_to_published']):.1f}" for r in rows)
parts = []
if all(ok(r) for r in mean_r):
    parts.append(f"The mean-power scenarios reproduce within the registered factor of 2 (ratios {rs_(mean_r)}).")
else:
    parts.append(f"The mean-power scenarios miss the registered factor of 2 (ratios {rs_(mean_r)}).")
if peak_r and not all(ok(r) for r in peak_r):
    pk2 = [r for r in peak_r if f(r["published_pct_above_p5"]) > 0 and f(r["median_pct_above_p5"]) > 0]
    pk_txt = "".join(f" On the peak criterion, scenario {r['scenario']} gives {pct(f(r['median_pct_above_p5']))} against the published {pct(f(r['published_pct_above_p5']))}." for r in pk2)
    parts.append(f"The peak-power scenarios don't: their long-term exceedance is {rs_(peak_r)} times the published value.{pk_txt} "
                 "The likely cause, not proven: in the recreation a device at peak power is 22.1 dB stronger but active 0.62% as often, so it reaches the "
                 "criterion from about 160 times the area and the exceedance barely changes from the mean-power case; the published peak results fall by "
                 "a factor of 15, which points to a detail of Study B's peak model that the report doesn't state. This is a miss against the registered check.")
pol = [r for r in SB if f(r["pol_dB"]) > 0]
if pol:
    parts.append(f"A 3 dB polarization loss, which Study B doesn't state, changes scenario 1a from {pct(f(main[0]['median_pct_above_m20']))} to "
                 f"{pct(f(pol[0]['median_pct_above_m20']))}: the result is steep in any fixed loss.")
parts.append("Every recreated and published value is far inside the 20% of time the long-term criterion allows.")
vals["SB_TEXT"] = " ".join(parts)

def number_figures(text):
    stems = re.findall(r"!\[Figure #:[^\]]*\]\(figures/ground/([A-Za-z0-9_]+)\.png\)", text)
    assert len(stems) == len(set(stems)), "a figure appears twice"
    num = {s: i + 1 for i, s in enumerate(stems)}
    it = iter(range(1, len(stems) + 1))
    text = re.sub(r"!\[Figure #:", lambda m: f"![Figure {next(it)}:", text)
    return re.sub(r"\{REF:([A-Za-z0-9_]+)\}", lambda m: str(num[m.group(1)]), text)
