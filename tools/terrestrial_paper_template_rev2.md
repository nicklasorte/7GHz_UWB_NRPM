---
title: "Terrestrial UWB Devices, FSS Earth Stations, and Fixed Point-to-Point Links"
subtitle: "Working Paper, Rev 0 — DRAFT//PRE-DECISIONAL"
date: "December 3, 2026"
---

DRAFT//PRE-DECISIONAL

12-03-2026. Receivers: a fixed point-to-point (P-P) link and a fixed-satellite service (FSS) earth station. Interferers: ultra-wideband (UWB) devices on the ground, handheld outdoors and inside buildings, on channel 8.

This paper explains, step by step, what UWB devices on the ground do to the two receivers in the Department of War (DoW) working paper (`working_paper_uwb_fs_fss_rev0.md`). Ground devices are legal today under 47 CFR 15.519 (handheld) and 15.517 (indoor).[^cfr519][^cfr517] Their interference is the baseline that any drone UWB would add to. The method follows `plan_terrestrial_uwb_fs_fss_rev1.md`, which was red-teamed before the runs. Every figure is drawn twice, once for the fixed link and once for the FSS earth station.

**Result:**

- **One device in the open.** A phone 1 km out on a receiver's azimuth gives I/N = {FS_IN} dB at the fixed link and {FSS_IN} dB at the FSS earth station (Figures {REF:tg06_budget_fs} and {REF:tg06_budget_fss}). Clutter does most of the work.
- **Fixed link, in aggregate.** Every short-term criterion is met by at least {FS_ST} dB. The long-term criterion is met by every population except indoor devices with no clutter loss within 250 m, which sit at the criterion (Figures {REF:tg09a_fs_long} and {REF:tg09b_fs_short}).
- **FSS earth station, in aggregate.** Every short-term criterion is met, including I/N −6 dB at 0.03% of the time ({FSS6} dB margin), and so is the −10.5 dB long-term criterion ({FSS105} dB margin). The −20 dB long-term criterion is exceeded by up to {FSSEX} dB, but only if devices within 250 m of the dish get no clutter loss (Figures {REF:tg09c_fss_long} to {REF:tg09e_fss_short_133}).
- **Those results stack worst-case assumptions.** The two largest: no clutter loss within 250 m, and 500 indoor devices per km² counted as transmitting at once. ECC Report 327 counts 5. On ECC Report 327's densities, every criterion at both receivers is met, the tightest by {ECC_FSS_LT} dB at the FSS earth station ([Where this analysis is worst case](#where-this-analysis-is-worst-case)).
- **What the link actually loses.** At the fixed link's worst case, the receive thresholds rise {ACM_RISE} dB, and the radio drops one modulation step only when a fade sits within that margin of a step: {ACM_SHARE}% of fade depths, {ACM_MEAN} Mbit/s on average. At the FSS earth station, the worst case sits {FEC_LT} dB below where the most fragile modeled decoder fails (Figures {REF:lp01_acm_fs} and {REF:lp03_fec_fss}).
- **Many devices look like noise.** In the worst-case realizations, the strongest device carries about {WV_SHARE_FSS}% of the interference, and the sum has rare peaks {WV_FSS_PAPR} dB above its mean, close to Gaussian noise (9.6 dB) and well below one device ({WV_ONE_FSS} dB). The I/N criteria are the right yardstick for ground devices.
- **Earlier CEPT studies point the same way.** A recreation of ECC Report 327's terrestrial Monte Carlo study of a fixed link (Study B) reproduces its mean-power results within a factor of 2: the −20 dB criterion is exceeded {SB_1A}% of the time against the published 0.93%. Its peak-power results don't reproduce. Every value is far inside the 20% allowed.

These are comparisons with ITU-R and ECC sharing criteria. They aren't a finding of harmful interference as defined in 47 CFR 2.1.

# Where this analysis is worst case

The paper's base case is built to overstate interference. Each assumption below makes the result worse than a realistic one would. The text marks each place it applies with **Worst case.**

| Assumption | Where it applies | How much it matters | What is more realistic |
| --- | --- | --- | --- |
| No clutter loss for devices within 250 m of the receiver | Steps 4 and 7-10 | Holding the 0.25 km loss lowers the worst case by {fs_HOLD_ABS} dB at the fixed link and {fss_HOLD_ABS} dB at the FSS earth station | Real sites have buildings and trees nearby; P.2108 isn't defined below 0.25 km, so both rules are shown |
| 500 indoor devices per km² treated as all transmitting at once | Inputs, Steps 8-10 | ECC Report 327's active count (5 per km² per channel) puts the FSS worst case {ECC_FSS_LT} dB under the criterion, instead of {FSSEX} dB over | ECC Report 327 Tables 18-19: 2,500 per km², 1% activity, five channels |
| All 7 outdoor devices per km² treated as handhelds at 1.5 m | Inputs | ECC Report 327 counts 0.8 portable devices per km²; the rest are vehicle and fixed units mounted at 5-10 m | ECC Report 327 Tables 22 and 43 |
| Every device transmits at the −41.3 dBm/MHz limit | Inputs | −0.5 dB with the measured device EIRP (−41.84 dBm/MHz) | Paper 1's AirTag measurement |
| No body loss | Inputs | Not modeled; ECC Report 327 applies 4 dB to half of portable devices | ECC Report 327 sec. 5.2.2.3 |
| No polarization mismatch | Inputs | Not modeled; ECC Report 64 applies 3 dB | ECC Report 64 sec. 7.1.1 |
| Fixed-link feeder loss 0 dB | Inputs | 1.3 dB in ECC Report 327's fixed-link study | ECC Report 327 Table 34 |
| One time percentage shared by every device | Aggregate | All paths are enhanced together; matters most for the short-term criteria | ECC Report 327 Study B draws it per path |
| Every device at full in-packet power at the same instant (+7.3 dB) | Short-term criteria | Short-term results only | Packets from different devices don't line up |
| The upper end (97.5th percentile) of 1,000 location realizations is reported | Step 9 | The median is {FSS_MED_GAP} dB lower at the FSS earth station | A typical location is the median |
| Far-field antenna gain inside 160 m of the fixed-link dish | Steps 2 and 7 | An upper bound close to the tower | Near-field gain is lower |
| Interference I/N held constant for the whole fade sweep | Link performance | Upper bound on throughput loss | Interference and fades vary independently |

Some assumptions aren't worst case, and the paper says so:

- **Noise floor.** The paper uses the physical receiver noise, k·T₀·F·B. ECC Report 327's FSS figures appear to use the excess noise, k·T₀·(F − 1)·B, which would raise every FSS I/N by 5.3 dB and every fixed-link I/N by 1.7 dB (paper 2, ECC Report 327 recreation).
- **Flat terrain.** No device is elevated with a clear path. A device 30 m up with line of sight reaches −20 dB out to 7.7 km at the fixed link (paper 2, terrestrial section).
- **FSS elevation.** The dish points 10° up. At the 5° minimum operational elevation, ground devices would see more gain: ECC Report 64's horizon gains are 14.5 dBi at 5° against 7.0 dBi at 10°.
- **Even channel use.** On ECC Report 327's densities, devices spread evenly over five channels. ECC Report 327 doubles the devices as a sensitivity for uneven use; that lowers the FSS margin to {ECC_X2_FSS_LT} dB.

# The question and the approach

What do UWB devices on the ground do to a fixed P-P link and an FSS earth station, and which assumptions drive the answer? The analysis builds the answer in ten steps, each with one figure per receiver, then asks what the link actually loses and checks the method against earlier CEPT studies:

1. Where a ground device sits relative to each beam.
2. How much antenna gain each receiver gives it.
3. The basic transmission loss over flat terrain.
4. The clutter loss around the device.
5. The building entry loss for indoor devices.
6. The link budget for one device.
7. Where one device can exceed a criterion.
8. Which devices make up the aggregate.
9. The aggregate against every criterion.
10. What moves the result.

{INPUTS}

# Overview: ground devices against each receiver

These two figures split paper 2's Figure 7 by receiver: one device against distance, and every population in aggregate.

![Figure #: Fixed link: one ground device against distance, and the aggregate of handheld and indoor populations.](figures/ground/tg00_overview_fs.png){width=6.3in}

**Takeaway:** {HL:tg00_overview_fs}

![Figure #: FSS earth station: one ground device against distance, and the aggregate of handheld and indoor populations.](figures/ground/tg00_overview_fss.png){width=6.3in}

**Takeaway:** {HL:tg00_overview_fss}

# Step 1: where a ground device sits

![Figure #: Side view of the fixed link with ground devices at 1.5 m.](figures/ground/tg01_geometry_fs.png){width=6.3in}

![Figure #: Side view of the FSS earth station with ground devices at 1.5 m.](figures/ground/tg01_geometry_fss.png){width=6.3in}

The fixed link's beam is aimed at a tower 40 km away, so near the receiver it slopes slightly toward the ground. A device at 1.5 m is inside the half-power beam from 3.5 km out. The FSS dish points 10° up, so its beam never comes down to the ground: a device 200 m out is 16.7° off the dish axis.

# Step 2: receiver antenna pattern and gain toward the device

![Figure #: Fixed-link antenna pattern (ITU-R F.699) with the off-axis angles ground devices reach.](figures/ground/tg02p_pattern_fs.png){width=6.3in}

![Figure #: FSS earth station antenna pattern (RR Appendix 7/8) with the off-axis angles ground devices reach.](figures/ground/tg02p_pattern_fss.png){width=6.3in}

![Figure #: Fixed-link gain toward a ground device against distance, on the azimuth and 90° off it.](figures/ground/tg02_gain_fs.png){width=6.3in}

![Figure #: FSS earth station gain toward a ground device against distance, on the azimuth and 90° off it.](figures/ground/tg02_gain_fss.png){width=6.3in}

The patterns show why the two receivers differ. On its azimuth, the fixed link gives ground devices near-peak gain beyond {GI} km: they sit inside its main beam. The FSS dish gives ground devices at most {FSSG} dBi, {FSSGD} dB below its peak, because they are always at least 10° below its axis. Off its azimuth, the fixed link puts ground devices in its far sidelobes.

**Worst case.** Far-field gain is used everywhere. Inside 160 m of the fixed-link dish (2D²/λ), the real gain is lower, so the near-tower values are an upper bound.

# Step 3: basic transmission loss

![Figure #: Fixed link: ITM over flat terrain against free space, and what ITM adds.](figures/ground/tg03_loss_fs.png){width=6.3in}

![Figure #: FSS earth station: ITM over flat terrain against free space, and what ITM adds.](figures/ground/tg03_loss_fss.png){width=6.3in}

Over flat terrain at 20% of time, ITM gives the same loss as free space out to {D0} km for the fixed link and {D1} km for the FSS earth station. Beyond that it adds loss toward the radio horizons, at 35.6 km and 25.7 km. ITM therefore matters only for distant devices, which contribute little.

# Step 4: clutter loss

![Figure #: P.2108 clutter loss at the fixed link's frequency, at 5, 50, and 95% of locations.](figures/ground/tg04_clutter_fs.png){width=6.3in}

![Figure #: P.2108 clutter loss at the FSS earth station's frequency, at 5, 50, and 95% of locations.](figures/ground/tg04_clutter_fss.png){width=6.3in}

Clutter takes {CL1} dB off a device's signal at 1 km for the median location, at either receiver's frequency. P.2108 isn't defined below 0.25 km, so every result is computed twice: with no clutter loss inside 0.25 km (paper 1's rule), and with the 0.25 km value held ({CL25} dB at the median).

**Worst case.** The no-clutter rule treats every device within 250 m as if it stood in the open, with nothing between it and the receiver. It decides the FSS result (Step 10).

# Step 5: building entry loss

![Figure #: P.2109 building entry loss at the fixed link's frequency.](figures/ground/tg05_bel_fs.png){width=6.3in}

![Figure #: P.2109 building entry loss at the FSS earth station's frequency.](figures/ground/tg05_bel_fss.png){width=6.3in}

An indoor device loses a median {BELT} dB getting out of a traditional building and {BELE} dB from a thermally efficient one, with a wide spread. The spread matters in aggregate, because the few devices with low building loss dominate.

# Step 6: one device, end to end

![Figure #: Link budget for one device 1 km out on the fixed link's azimuth.](figures/ground/tg06_budget_fs.png){width=6.3in}

![Figure #: Link budget for one device 1 km out on the FSS earth station's azimuth.](figures/ground/tg06_budget_fss.png){width=6.3in}

| Term | Fixed link | FSS earth station |
| --- | --- | --- |
| EIRP | −41.3 dBm/MHz | −41.3 dBm/MHz |
| Feeder | {fs_feeder_dB} dB | {fss_feeder_dB} dB |
| Antenna gain toward the device | {fs_gain_dBi} dBi | {fss_gain_dBi} dBi |
| Basic loss (ITM, 20%) | {fs_basic_loss_dB} dB | {fss_basic_loss_dB} dB |
| Clutter (50% of locations) | {fs_clutter_dB} dB | {fss_clutter_dB} dB |
| I/N outdoors | {FS_IN} dB | {FSS_IN} dB |
| Building (indoor, median) | {fs_bld} dB | {fss_bld} dB |
| I/N indoors | {fs_in_i} dB | {fss_in_i} dB |

**Worst case.** The device transmits at the regulatory limit, with no body loss and no polarization mismatch, and the fixed link has no feeder loss.

# Step 7: where one device can exceed a criterion

![Figure #: Plan view of single-device I/N around the fixed link.](figures/ground/tg07_map_fs.png){width=6.3in}

![Figure #: Plan view of single-device I/N around the FSS earth station.](figures/ground/tg07_map_fss.png){width=6.3in}

With clutter at 50% of locations, one outdoor device never reaches the long-term criterion at the fixed link: the peak is −27.2 dB, close to the tower on the link's azimuth. At the FSS earth station it reaches −20 dB only within about 0.2 km of the dish, where no clutter loss is applied. With no clutter loss at all (a device in the open on the azimuth), it reaches −20 dB out to 7.4 km at the fixed link, if it transmits at least 20% of the time.

# Step 8: which devices make up the aggregate

![Figure #: Fixed link: cumulative share of the mean aggregate against radius.](figures/ground/tg08_rings_fs.png){width=6.3in}

![Figure #: FSS earth station: cumulative share of the mean aggregate against radius.](figures/ground/tg08_rings_fss.png){width=6.3in}

Under the no-clutter rule, indoor devices within 250 m give {S25A}% of the aggregate at the fixed link and {S25B}% at the FSS earth station. With the 0.25 km loss held, the contribution spreads out: devices within 5 km give {H5A}% at the fixed link and {H5B}% at the FSS earth station. The aggregate is mostly a question about the nearest few hundred meters.

**Worst case.** The densities count 500 indoor devices per km² as transmitting at once (see Inputs and [The densities, checked against ECC Report 327](#the-densities-checked-against-ecc-report-327)).

# Step 9: the aggregate against every criterion

Each receiver and criterion gets its own figure. Solid lines assume no clutter loss within 250 m; dashed lines hold the 0.25 km loss. The headline of each figure states the verdict for the worst population.

![Figure #: Fixed link, long-term criterion (I/N −20 dB, 20% of time).](figures/ground/tg09a_fs_long.png){width=6.3in}

![Figure #: Fixed link, short-term criterion (I/N +19 dB, 0.000045% of time, in-packet power).](figures/ground/tg09b_fs_short.png){width=6.3in}

![Figure #: FSS earth station, long-term criteria (I/N −20 dB and −10.5 dB, 20% of time).](figures/ground/tg09c_fss_long.png){width=6.3in}

![Figure #: FSS earth station, short-term criterion (I/N −6 dB, 0.03% of time, in-packet power).](figures/ground/tg09d_fss_short_6.png){width=6.3in}

![Figure #: FSS earth station, short-term criterion (I/N −1.33 dB, 0.005% of time, in-packet power).](figures/ground/tg09e_fss_short_133.png){width=6.3in}

Long-term aggregate I/N, median and upper end (97.5th percentile over 1,000 location realizations):

{PT}

Worst population against each criterion, at the upper end:

{VT}

The ITM estimate and the free-space bound differ by at most 0.3 dB on every short-term row, so the short-term verdicts don't depend on that choice.

**Worst case.** The tables report the upper end of the location realizations, not the median. The short-term rows put every device at full in-packet power at the same instant, and every path shares one time percentage.

# Step 10: what moves the result

![Figure #: Fixed link: one-at-a-time sensitivity of the worst case, and the margin to each criterion.](figures/ground/tg10_verdict_fs.png){width=6.3in}

![Figure #: FSS earth station: one-at-a-time sensitivity of the worst case, and the margin to each criterion.](figures/ground/tg10_verdict_fss.png){width=6.3in}

Changes to the upper long-term aggregate for indoor traditional devices with no clutter loss inside 0.25 km:

| Change | Fixed link | FSS earth station |
| --- | --- | --- |
| Base | {fs_BASE} dB | {fss_BASE} dB |
| 0.25 km clutter loss held | {fs_HOLD} dB | {fss_HOLD} dB |
| Densities are totals at 5% activity | {fs_DENS} dB | {fss_DENS} dB |
| 50/50 building mix | {fs_MIX} dB | {fss_MIX} dB |
| Measured device EIRP (−0.54 dB) | {fs_EIRP} dB | {fss_EIRP} dB |
| Monte Carlo boundary at 10 km | {fs_MC10} dB | {fss_MC10} dB |
| Second random seed | {fs_SEED} dB | {fss_SEED} dB |

The last two rows show the run's own noise, about ±0.3 dB. The fixed link's indoor case is therefore at the criterion, not clearly above or below it. The density row used a 5% activity factor; ECC Report 327's is 1%, which the next section applies.

# The densities, checked against ECC Report 327

The densities 7 and 500 per km² come from paper 1, which took them from ECC Report 327 through the FiRa simulation report and coded both as active devices.[^fira] ECC Report 327 itself shows that only the outdoor value is an active count:[^ecc327]

- **Indoor.** Tables 18 and 41 list 2,500 indoor devices per km² at a 1% activity factor, 25 active, spread over five 500 MHz channels: 5 active per km² per channel under today's power limit (Tables 19 and 42). Another 5 high-power indoor devices at −31.3 dBm/MHz aren't allowed under 47 CFR 15.517. The 500 is the per-channel total before the activity factor.
- **Outdoor.** The 7 per km² is already active and per channel, but it counts every outdoor class (Tables 22 and 43). Only 0.8 per km² are portable devices at 1.5 m; the rest are parking, logistics, access-control, and vehicle units, most mounted at 5-10 m.

Rerun on ECC Report 327's densities under U.S. rules (0.8 handheld and 5 indoor active devices per km², `matlab/example_ground_ecc327_rev1.m`), worst population at the upper end, no clutter loss within 250 m:

{ECCT}

Every criterion at both receivers is met. The worst case becomes a handheld device outdoors near the dish, not the indoor population. The density basis is still an open item with DoW.

# From I/N to link performance

The criteria above assume interference that acts like added Gaussian noise. Paper 2 tested that assumption for a drone, rung by rung. This section repeats the rungs for ground devices, on the same radio, receiver, and code models (paper 2, "From I/N to link performance").

| Rung | Method | What it answers | Ground-device result |
| --- | --- | --- | --- |
| 1 | I/N against the ITU-R criterion | Does interference exceed the sharing criterion? | Steps 9-10 |
| 2 | Threshold degradation, 10 log10(1 + I/N) | How much fade margin does it cost? | Below |
| 3-4 | SINR and adaptive modulation (fixed link) | How much throughput is lost? | Figure {REF:lp01_acm_fs} |
| 5 | Is the aggregate noise-like inside the receiver? | Is the I/N criterion the right yardstick? | Figures {REF:lp02_waveform_fs} and {REF:lp02_waveform_fss} |
| 6 | Uncoded symbol errors with the aggregate waveform | How much worse than Gaussian noise? | Below |
| 7 | Forward error correction | Does coding absorb it? | Figure {REF:lp03_fec_fss} |

## Rungs 2-4: fade margin and adaptive modulation at the fixed link

The fixed link runs the Cambium PTP 820C NTIA adaptive modulation from paper 2: a 40 km link at 7400 MHz, 30 MHz channel, 2048 QAM in clear sky with 17.4 dB of margin.[^ptp820c] Ground devices are many and mostly fixed, so their aggregate is quasi-static, unlike a drone crossing. The analysis holds each case's I/N for a sweep of fade depths from 0 to 50 dB and records where the radio steps down (`matlab/example_ground_link_rev1.m`).

![Figure #: Fixed-link adaptive modulation with the ground aggregate held over a fade sweep.](figures/ground/lp01_acm_fs.png){width=6.3in}

{ACMT}

At the worst case, the thresholds rise {ACM_RISE} dB. The radio holds its clear-sky mode, and its mode in 20 dB and 30 dB fades. It drops one step only when a fade sits within {ACM_RISE} dB of a step boundary: {ACM_SHARE}% of fade depths, an average loss of {ACM_MEAN} Mbit/s. With the 0.25 km loss held, on ECC Report 327's densities, or at the median location, it never changes mode.

**Worst case.** The I/N is held constant for the whole sweep, at the upper end of the location realizations.

## Rung 7: what the FSS earth station's decoder sees

Paper 2 found where the DVB-S chain and the DVB-S2 LDPC code fail with the real HRP waveform in the 25 MHz FSS receiver at Es/N0 = 6 dB.[^dvbs][^dvbs2] The ground aggregate against those points:

![Figure #: FSS earth station: aggregate I/N against the post-FEC failure points.](figures/ground/lp03_fec_fss.png){width=6.3in}

{FECT}

The everyday worst case raises the noise floor {FEC_LT_RISE} dB and sits {FEC_LT} dB below the most fragile modeled failure point (LDPC rate 3/4). The rare-peak worst case, at full in-packet power, sits {FEC_MIN} dB below it. The satellite operating point is assumed. [CONFIRM: modem and C/N.]

## Rungs 5-7: is a crowd of ground devices noise-like?

One HRP packet in a 25-30 MHz receiver has a heavier tail than Gaussian noise (paper 2, rung 5). Ground devices raise a different question: the interference is the sum of many devices. The analysis takes the 21 realizations around the 97.5th percentile of each receiver's worst case. It records each device's share of the total (`ground_aggregate_rev1`, field `top_p`) and builds the aggregate waveform from independent 802.15.4z packets at those shares, with random time offsets. Gaussian noise stands in for the remainder.

![Figure #: Fixed link: peak-to-average ratio of the aggregate waveform against the strongest device's share.](figures/ground/lp02_waveform_fs.png){width=6.3in}

![Figure #: FSS earth station: peak-to-average ratio of the aggregate waveform against the strongest device's share.](figures/ground/lp02_waveform_fss.png){width=6.3in}

| Measure | Fixed link | FSS earth station |
| --- | --- | --- |
| Strongest device's share, worst-case realizations (median) | {WV_SHARE_FS}% | {WV_SHARE_FSS}% |
| 99.99% peak-to-average, aggregate (median) | {WV_FS_PAPR} dB | {WV_FSS_PAPR} dB |
| 99.99% peak-to-average, one device | {WV_ONE_FS} dB | {WV_ONE_FSS} dB |
| 99.99% peak-to-average, Gaussian noise | 9.6 dB | 9.6 dB |
| Symbols more than 10 dB above the mean, aggregate (median) | {WV_HIT_FS}% | {WV_HIT_FSS}% |
| Same, one device | {WV_HIT_ONE_FS}% | {WV_HIT_ONE_FSS}% |

- **Rung 6, uncoded symbols (fixed link, 1024 QAM light FEC, 3 dB above threshold).** At I/N = −6 dB, the least noise-like worst-case aggregate costs {SER_AGG_6} dB against Gaussian noise of equal power. One device costs {SER_ONE_6} dB.
- **Rung 7, LDPC (FSS earth station, Es/N0 = 6 dB, floor-tracking receiver).** The rate 1/2 code first fails at I/N = {LD12_AGG} dB with the aggregate and {LD12_ONE} dB with one device. Rate 3/4 fails at {LD34_AGG} dB and {LD34_ONE} dB.

The aggregate of ground devices is closer to noise than one device, so the I/N criteria fit ground devices better than they fit a drone. Paper 2's caution stands for rare, strong, isolated pulses into an LDPC receiver without blanking, which the ground aggregate doesn't produce.

# Earlier CEPT studies of terrestrial UWB

Several ECC and CEPT reports studied UWB devices on the ground against fixed links and FSS earth stations near 7 GHz:

| Report | What it studied | What it found near 7 GHz |
| --- | --- | --- |
| ECC Report 64 (2005)[^ecc64] | Generic UWB, indoor and outdoor, against fixed links (sec. 7.1) and FSS earth stations (sec. 7.11) | One outdoor device in line of sight on the link direction needs −52 dBm/MHz at 7-8 GHz; the FCC level (−41.3 dBm/MHz) was up to about 30 dB above the fixed-service objectives in aggregate. FSS: one device needs 592.5 m at −41.3 dBm/MHz. Densities up to 500 active devices per km². |
| CEPT Report 9 (2005)[^cept9] | Complementary fixed and FSS studies, all devices indoors at 1% activity | −41.3 dBm/MHz could protect outdoor fixed and FSS stations with some confidence if outdoor use is limited to handhelds. |
| ECC Report 170 (2011)[^ecc170] | Location tracking (LAES, LT2) and vehicle UWB | Separation distances for FSS earth stations, mostly in the 3.4-4.8 GHz bands. |
| ECC Report 278 (2018)[^ecc278] | Vehicle access systems | 7250-7750 MHz: one device needs at most 66 m from an FSS earth station (5° elevation); both aggregate criteria met. No significant impact on fixed links in 6-8.5 GHz. |
| ECC Report 327 (2021)[^ecc327] | Updated framework: fixed outdoor, vehicle, and higher-power indoor devices; MCL and Monte Carlo studies against fixed links and FSS earth stations | Fixed link, Study A: short-term criterion met by at least 27 dB. Study B: −20 dB exceeded 0.93% of the time (median), against 20% allowed. FSS: long-term and short-term criteria met in all scenarios. |
| CEPT Report 84 (2023)[^cept84] | Revised technical conditions for 6-8.5 GHz | Basis for the 2024 update of the EU UWB decision. |

ECC Report 64's limits rest on device densities 100 times higher than ECC Report 327's and on continuous transmission; ECC Report 327 states that its own densities and duty cycles are much lower than those behind the current limits.

## Recreating ECC Report 327 Study B

Study B (sec. 5.2.3) is the most fully specified terrestrial Monte Carlo study of a fixed link: indoor and outdoor devices in a 15 km square around a fixed-link receiver at 25 m (6500 MHz, 38.7 dBi, ITU-R F.1245 pattern[^f1245]). Each of 400 deployments is run for 5 million time instances, with each device active by its activity factor. The recreation (`matlab/ecc/ecc327_studyb_rev1.m`) uses Study B's devices, heights, powers, body loss, clutter extended to 40 m, and building loss. It differs in three ways:

- **Propagation.** NTIA ITM over flat terrain replaces ITU-R P.452-16, which this work doesn't use. At these distances both give close to free space.
- **Clutter version.** P.2108-1 replaces P.2108-0.
- **Pointing.** The report doesn't state it; the recreation uses a horizontal beam and random device positions.

The recreation also runs 100 deployments of 20,000 instances (200,000 for peak power). The pass condition, set before the run, was each median within a factor of 2 of the published value.

{SBT}

{SB_TEXT}

Paper 2 also recreated ECC Report 327's single-device MCL results for an outdoor device into a fixed link (Table 14) and an FSS earth station (Figures 42 and 43). The fixed-link line-of-sight case reproduced within 1.1%. The FSS figures reproduced only with the receiver's excess noise in place of its physical noise.

# Plain-language views

The ten figures in this section restate the results for readers who aren't engineers, and each one is built to stand alone as a slide. They use the same result files as Steps 1 to 10, on the base-case (worst-case) densities. Each headline is computed from the data, so it changes if the results change. The figures use four plain terms:

- **Everyday limit:** a long-term criterion, which interference may exceed no more than 20% of the time.
- **Rare-peak limit:** a short-term criterion, which applies to a tiny fraction of the time at full in-packet power.
- **Cautious:** no clutter loss for devices within 250 m of the receiver.
- **Buildings counted:** the 0.25 km clutter loss held for devices closer than 250 m.

![Figure #: How close one phone must be to reach the everyday limit.](figures/ground/nv01_distance.png){width=6.3in}

**Takeaway:** {HL:nv01_distance}

![Figure #: What weakens one phone's signal on the way to the fixed link.](figures/ground/nv02_weaker.png){width=6.3in}

**Takeaway:** {HL:nv02_weaker}

![Figure #: Room left under every limit, under both short-path assumptions.](figures/ground/nv03_margin.png){width=6.3in}

**Takeaway:** {HL:nv03_margin}

![Figure #: How much the worst case raises each receiver's noise floor.](figures/ground/nv04_noise.png){width=6.3in}

**Takeaway:** {HL:nv04_noise}

![Figure #: Share of 1,000 neighborhood layouts that go over the everyday limit.](figures/ground/nv05_share.png){width=6.3in}

**Takeaway:** {HL:nv05_share}

![Figure #: Where the interference comes from, by distance from the receiver.](figures/ground/nv06_where.png){width=6.3in}

**Takeaway:** {HL:nv06_where}

![Figure #: How many phones it would take to reach the everyday limit.](figures/ground/nv07_phones.png){width=6.3in}

**Takeaway:** {HL:nv07_phones}

![Figure #: A phone on the ground compared with a drone at the same distance.](figures/ground/nv08_drone.png){width=6.3in}

**Takeaway:** {HL:nv08_drone}

![Figure #: The worst case as cautious assumptions are relaxed one at a time.](figures/ground/nv09_ladder.png){width=6.3in}

**Takeaway:** {HL:nv09_ladder}

![Figure #: Scorecard of every limit under both short-path assumptions.](figures/ground/nv10_scorecard.png){width=6.3in}

**Takeaway:** {HL:nv10_scorecard}

# What this means

- On the base case, which stacks worst-case assumptions, ground UWB devices legal today use most of the long-term allowance at both receivers, and they can exceed the FSS earth station's −20 dB criterion. They meet the −10.5 dB long-term criterion and every short-term criterion.
- On ECC Report 327's densities, every criterion at both receivers is met. A recreation of ECC Report 327's own fixed-link Monte Carlo study reproduces its mean-power results within a factor of 2, though not its peak-power results.
- What the link loses is small: at the fixed link's worst case, one modulation step at {ACM_SHARE}% of fade depths; at the FSS earth station, {FEC_LT} dB below where the most fragile modeled decoder fails.
- The answer turns on devices within 250 m. A survey of what is actually within 250 m of a given earth station, or a validated short-path clutter model, would settle it.
- Drone UWB differs in two ways: drones get no clutter loss, and they can fly into the fixed link's main beam (DoW working paper). Drone results should be judged against what ground devices leave of each criterion, under the apportionment chosen with DoW.

# Scope and limitations

- **Flat terrain.** Real terrain can give a nearby device a clear path. A device 30 m up with line of sight reaches −20 dB out to 7.7 km at the fixed link (DoW working paper, terrestrial section).
- **Densities.** The base case treats 7 and 500 per km² as active devices; ECC Report 327 counts 0.8 portable and 5 indoor active devices per km² per channel. Both are shown.
- **Short paths.** P.2108 isn't defined below 0.25 km; the two rules bracket the answer.
- **Antenna near field.** Far-field gain is used everywhere; inside 160 m of the fixed-link dish it's an upper bound.
- **No body loss.** Handheld devices have no body loss, which is conservative.
- **Urban densities only.** Suburban densities would be lower.
- **ECC Report 327 recreation.** ITM replaces P.452-16; the report doesn't state the fixed-link pointing.

# Open items

- Whether DoW accepts ECC Report 327's active densities (5 indoor and 0.8 portable per km² per channel) as the base case.
- U.S. channel use: ECC Report 327 spreads devices evenly over five channels.
- The source document for the FSS criteria of −10.5 dB (80%) and −6 dB (99.97%).
- The FSS earth station's modem, code rate, and operating C/N.
- A regression check against paper 1's ground baseline (plan T6), and the ground-against-drone comparison on a common propagation basis (plan T3).
- A short-path clutter model or site data for devices within 250 m of an earth station.

# References

- Code: `matlab/ground_path_loss_rev1.m`, `ground_victim_interference_rev1.m`, `ground_aggregate_rev1.m`, `example_ground_figures_rev1.m`, `example_ground_plain_data_rev1.m`, `example_ground_ecc327_rev1.m`, `example_ground_link_rev1.m`, `ecc/ecc327_studyb_rev1.m`, and `matlab/viz/tg00`-`tg10`, `lp_link_rev1.m`, and `nv01`-`nv10` in nicklasorte/7GHz_UWB_NRPM. This paper is generated from the result files by `tools/build_terrestrial_paper_rev2.py`.
- Data: `docs/dow_results/ground_fig/`, `ground_ecc327/`, `ground_link/`, and `docs/ecc_recreate/`.

[^cfr519]: 47 CFR 15.519, technical requirements for hand-held UWB systems, https://www.ecfr.gov/current/title-47/chapter-I/subchapter-A/part-15/subpart-F/section-15.519.
[^cfr517]: 47 CFR 15.517, technical requirements for indoor UWB systems, https://www.ecfr.gov/current/title-47/chapter-I/subchapter-A/part-15/subpart-F/section-15.517.
{ECC}
[^ecc64]: ECC Report 64, *The protection requirements of radiocommunications systems below 10.6 GHz from generic UWB applications*, February 2005, https://docdb.cept.org/download/357.
[^cept9]: CEPT Report 9, *Harmonise radio spectrum use for Ultra-Wideband Systems in the European Union*, October 2005, https://docdb.cept.org/download/9.
[^ecc170]: ECC Report 170, *Specific UWB applications in the bands 3.4-4.8 GHz and 6-8.5 GHz*, 2011, https://docdb.cept.org/download/653.
[^ecc278]: ECC Report 278, *Specific UWB applications in the bands 3.4-4.8 GHz and 6.0-8.5 GHz: Location tracking and sensor applications (LTA) for vehicular access systems*, 27 April 2018, https://docdb.cept.org/download/1327.
[^cept84]: CEPT Report 84, *Ultra-Wideband technology review in view of a potential update of Commission Implementing Decision (EU) 2019/785*, 7 July 2023, https://docdb.cept.org/download/4378.
[^fira]: FiRa Consortium, *Ultra-Wideband Simulation Report*, November 2025, https://www.firaconsortium.org/sites/default/files/2025-11/FiRa%20Ultra-Wideband%20Simulation%20Report.pdf.
[^ptp820c]: Cambium Networks, *PTP 820C NTIA* specification sheet, Rev08152018 (as cited in paper 2).
[^dvbs]: ETSI EN 300 421, DVB-S framing structure, channel coding, and modulation.
[^dvbs2]: ETSI EN 302 307-1, DVB-S2.
[^itm]: NTIA Irregular Terrain Model v1.4, https://github.com/NTIA/itm; MATLAB port at https://github.com/nicklasorte/matlab_itm (`itm_p2p_rev1`).
[^p2108]: Recommendation ITU-R P.2108-1, section 3.2 (unchanged in P.2108-2, November 2026); MATLAB port at https://github.com/nicklasorte/itu_p2108 (`p2108_terrestrial_rev1`).
[^p2109]: Recommendation ITU-R P.2109, *Prediction of building entry loss*; MATLAB port at https://github.com/nicklasorte/BEL_itu_p2109 (`bel_itu_p2109_rev1`).
[^f1245]: Recommendation ITU-R F.1245-3 (01/2019), https://www.itu.int/rec/R-REC-F.1245-3-201901-I.

DRAFT//PRE-DECISIONAL
