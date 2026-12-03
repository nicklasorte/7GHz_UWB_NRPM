"""Build docs/working_paper_terrestrial_uwb_rev0.md (rev2 template) from the result files.

Every number in the results comes from the CSVs written by matlab/example_ground_figures_rev1.m.
Run from the repo root: python3 tools/build_terrestrial_paper_rev2.py
Figures are numbered in order of appearance ('Figure #'); {REF:stem} gives a figure's number and {HL:stem}
its data-driven headline (docs/figures/ground/<stem>.headline.txt).
"""
import csv, math, re, statistics as st
from collections import defaultdict
R = "docs/dow_results/ground_fig/"
rd = lambda f: list(csv.DictReader(open(R + f)))
f = float
def p975(v):
    v = sorted(v); k = 0.975 * (len(v) - 1); i = int(math.floor(k))
    return v[i] + (v[min(len(v) - 1, i + 1)] - v[i]) * (k - i)
def key(t):
    s = '%g' % f(t)
    return "ITM, 20% of time" if s == "20" else f"ITM, {s}% of time, in-packet"
D = rd("tg_draws.csv"); C = rd("tg_criteria.csv"); S = rd("tg_sensitivity.csv"); B = rd("tg_budget.csv")
G = rd("tg_gain.csv"); L = rd("tg_loss.csv"); RG = rd("tg_rings.csv"); BE = rd("tg_bel.csv"); CL = rd("tg_clutter.csv")
g = defaultdict(list)
for r in D: g[(r['receiver'], r['population'], r['short_path_rule'], r['propagation'])].append(f(r['IN_dB']))
popn = {"handheld": "Handheld outdoors, 7/km²", "indoor_trad": "Indoor, traditional, 500/km²", "indoor_mix": "Indoor, 50/50 mix, 500/km²"}
rxn = {"fs": "Fixed link", "fss": "FSS earth station"}
mm = lambda x: ("0.0" if abs(x) < 0.05 else f"{x:.1f}").replace("-", "−")
crit = lambda x: f"{x:+g}".replace("-", "−")
pct = lambda x: "4.5×10⁻⁵" if abs(x - 4.5e-5) < 1e-12 else f"{x:g}"
vt = "| Receiver | Criterion | Time | Worst upper I/N, no clutter < 0.25 km | Margin | Worst upper I/N, 0.25 km loss held | Margin |\n| --- | --- | --- | --- | --- | --- | --- |\n"
marg = {}
for c in C:
    pk = key(c['time_pct']); out = []
    for rule in ("none", "hold"):
        w, wp = max((p975(g[(c['receiver'], p, rule, pk)]), p) for p in popn)
        out.append((w, f(c['IN_dB']) - w, wp)); marg[(c['receiver'], c['criterion'], rule)] = out[-1]
    m0 = "0.0 dB (at the criterion)" if abs(out[0][1]) < 0.05 else f"{out[0][1]:+.1f} dB".replace("-", "−")
    vt += (f"| {rxn[c['receiver']]} | {c['criterion'].split(',')[0]}, I/N {crit(f(c['IN_dB']))} dB | {pct(f(c['time_pct']))}% | "
           f"{mm(out[0][0])} dB | {m0} | {mm(out[1][0])} dB | {out[1][1]:+.1f} dB |\n".replace("+-", "−"))
pt = "| Receiver | Population | Median, no clutter < 0.25 km | Upper (97.5%) | Median, 0.25 km held | Upper (97.5%) |\n| --- | --- | --- | --- | --- | --- |\n"
for rx in ("fs", "fss"):
    for p in popn:
        a = g[(rx, p, "none", "ITM, 20% of time")]; b = g[(rx, p, "hold", "ITM, 20% of time")]
        pt += f"| {rxn[rx]} | {popn[p]} | {mm(st.median(a))} dB | {mm(p975(a))} dB | {mm(st.median(b))} dB | {mm(p975(b))} dB |\n"
sens = {(r['receiver'], r['change']): f(r['p97_5_IN_dB']) for r in S}
d = lambda rx, ch: sens[(rx, ch)] - sens[(rx, 'Base')]
bud = {(r['receiver'], r['indoor']): r for r in B}
fsb, fssb, fsi, fssi = bud[('fs', '0')], bud[('fss', '0')], bud[('fs', '1')], bud[('fss', '1')]
gi = f([r for r in G if f(r['fs_phi_azimuth']) <= 0.75][0]['distance_km'])
fss_g = max(f(r['fss_gain_dBi_azimuth']) for r in G)
d0 = f([r for r in L if f(r['fs_ITM20_dB']) - f(r['fs_FS_dB']) > 0.5][0]['distance_km'])
d1 = f([r for r in L if f(r['fss_ITM20_dB']) - f(r['fss_FS_dB']) > 0.5][0]['distance_km'])
def ring(rx, p, rule, rad):
    rr = [r for r in RG if r['receiver'] == rx and r['population'] == p and r['short_path_rule'] == rule]
    return f(min(rr, key=lambda r: abs(f(r['radius_km']) - rad))['cumulative_share'])
s25 = (ring("fs", "indoor_trad", "none", 0.25), ring("fss", "indoor_trad", "none", 0.25))
h5 = (ring("fs", "indoor_trad", "hold", 5), ring("fss", "indoor_trad", "hold", 5))
bel = [r for r in BE if abs(f(r['probability']) - 0.5) < 1e-6][0]
cl1 = f(min(CL, key=lambda r: abs(f(r['distance_km']) - 1))['loc50_none_dB'])
cl25h = f(CL[0]['loc50_hold_dB'])
M = {k: v for k, v in marg.items()}
fss_lt = M[('fss', 'Long-term, S.1432', 'none')]; fss_105 = M[('fss', 'Long-term, -10.5 dB', 'none')]; fss_6 = M[('fss', 'Short-term, -6 dB', 'none')]
fs_st = min(M[('fs', 'Short-term, ECC 327', 'none')][1], M[('fs', 'Short-term, ECC 251', 'none')][1])
held_min = min(v[1] for k, v in M.items() if k[2] == 'hold')
ecc = [l for l in open("docs/working_paper_uwb_fs_fss_rev0.md") if l.startswith("[^ecc327]:")][0].strip()
tpl1 = open("tools/terrestrial_paper_template_rev1.md").read()
tpl = open("tools/terrestrial_paper_template_rev2.md").read()
vals = dict(VT=vt.strip(), PT=pt.strip(), FS_IN=mm(f(fsb['IN_dB'])), FSS_IN=mm(f(fssb['IN_dB'])), FS_ST=f"{fs_st:.1f}",
    FSS6=f"{fss_6[1]:.1f}", FSS105=f"{fss_105[1]:.1f}", FSSEX=f"{-fss_lt[1]:.1f}", HELD=f"{held_min:.1f}",
    DHOLD=f"{-d('fss', '0.25 km clutter loss held'):.1f}", DDENS=f"{-d('fss', 'Densities are totals at 5% activity'):.1f}",
    GI=f"{gi:.1f}", FSSG=f"{fss_g:.1f}", FSSGD=f"{31.5 - fss_g:.1f}", D0=f"{d0:.0f}", D1=f"{d1:.0f}", CL1=f"{cl1:.0f}", CL25=f"{cl25h:.0f}",
    BELT=f"{f(bel['traditional_0deg_dB']):.0f}", BELE=f"{f(bel['thermally_efficient_0deg_dB']):.0f}",
    S25A=f"{100 * s25[0]:.0f}", S25B=f"{100 * s25[1]:.0f}", H5A=f"{100 * h5[0]:.0f}", H5B=f"{100 * h5[1]:.0f}", ECC=ecc)
for side, b in (("fs", fsb), ("fss", fssb)):
    for k in ("feeder_dB", "gain_dBi", "basic_loss_dB", "clutter_dB"):
        vals[f"{side}_{k}"] = mm(f(b[k])) if k != "gain_dBi" else f"{f(b[k]):+.1f}"
vals["fs_bld"] = mm(f(fsi['building_dB'])); vals["fss_bld"] = mm(f(fssi['building_dB']))
vals["fs_in_i"] = mm(f(fsi['IN_dB'])); vals["fss_in_i"] = mm(f(fssi['IN_dB']))
for ch, tag in (("Base", "BASE"), ("0.25 km clutter loss held", "HOLD"), ("Densities are totals at 5% activity", "DENS"), ("50/50 building mix", "MIX"),
                ("Measured device EIRP (-0.54 dB)", "EIRP"), ("Monte Carlo boundary at 10 km", "MC10"), ("Second random seed", "SEED")):
    for rx in ("fs", "fss"):
        vals[f"{rx}_{tag}"] = mm(sens[(rx, ch)]) if tag == "BASE" else f"{d(rx, ch):+.1f}".replace("-", "−")
exec(open("tools/build_terrestrial_paper_extra_rev2.py").read())
out = tpl
for k, v in vals.items():
    out = out.replace("{" + k + "}", v)
out = number_figures(out)
left = re.findall(r"\{[A-Za-z0-9_:]+\}", out.replace("{width=6.3in}", ""))
assert not left, left
open("docs/working_paper_terrestrial_uwb_rev0.md", "w").write(out)
print("ok", len(out))
