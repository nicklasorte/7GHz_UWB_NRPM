---
title: "Terrestrial UWB Devices, FSS Earth Stations, and Fixed Point-to-Point Links"
subtitle: "Working Paper, Rev 0 — DRAFT//PRE-DECISIONAL"
date: "December 3, 2026"
---

DRAFT//PRE-DECISIONAL

12-03-2026. Receivers: a fixed point-to-point (P-P) link and a fixed-satellite service (FSS) earth station. Interferers: ultra-wideband (UWB) devices on the ground, handheld outdoors and inside buildings, on channel 8.

This paper explains, step by step, what UWB devices on the ground do to the two receivers in the Department of War (DoW) working paper (`working_paper_uwb_fs_fss_rev0.md`). Ground devices are legal today under 47 CFR 15.519 (handheld) and 15.517 (indoor).[^cfr519][^cfr517] Their interference is the baseline that any drone UWB would add to. The method follows `plan_terrestrial_uwb_fs_fss_rev1.md`, which was red-teamed before the runs. Every figure is drawn twice, once for the fixed link and once for the FSS earth station.

**Result:**

- **One device in the open.** A phone 1 km out on a receiver's azimuth gives I/N = −50.5 dB at the fixed link and −62.2 dB at the FSS earth station (Figures 15 and 16). Clutter does most of the work.
- **Fixed link, in aggregate.** Every short-term criterion is met by at least 31.6 dB. The long-term criterion is met by every population except indoor devices with no clutter loss within 250 m, which sit at the criterion (Figures 21 and 22).
- **FSS earth station, in aggregate.** Every short-term criterion is met, including I/N −6 dB at 0.03% of the time (2.4 dB margin), and so is the −10.5 dB long-term criterion (5.2 dB margin). The −20 dB long-term criterion is exceeded by up to 4.3 dB, but only if devices within 250 m of the dish get no clutter loss (Figures 23 to 25).
- **Those results stack worst-case assumptions.** The two largest: no clutter loss within 250 m, and 500 indoor devices per km² counted as transmitting at once. ECC Report 327 counts 5. On ECC Report 327's densities, every criterion at both receivers is met, the tightest by 2.0 dB at the FSS earth station ([Where this analysis is worst case](#where-this-analysis-is-worst-case)).
- **What the link actually loses.** At the fixed link's worst case, the receive thresholds rise 0.04 dB, and the radio drops one modulation step only when a fade sits within that margin of a step: 0.9% of fade depths, 0.18 Mbit/s on average. At the FSS earth station, the worst case sits 13.7 dB below where the most fragile modeled decoder fails (Figures 28 and 29).
- **Many devices look like noise.** In the worst-case realizations, the strongest device carries about 22% of the interference, and the sum has rare peaks 10.2 dB above its mean, close to Gaussian noise (9.6 dB) and well below one device (15.6 dB). The I/N criteria are the right yardstick for ground devices.
- **Earlier CEPT studies point the same way.** A recreation of ECC Report 327's terrestrial Monte Carlo study of a fixed link (Study B) reproduces its mean-power results within a factor of 2: the −20 dB criterion is exceeded 1.42% of the time against the published 0.93%. Its peak-power results don't reproduce. Every value is far inside the 20% allowed.

These are comparisons with ITU-R and ECC sharing criteria. They aren't a finding of harmful interference as defined in 47 CFR 2.1.

# Where this analysis is worst case

The paper's base case is built to overstate interference. Each assumption below makes the result worse than a realistic one would. The text marks each place it applies with **Worst case.**

| Assumption | Where it applies | How much it matters | What is more realistic |
| --- | --- | --- | --- |
| No clutter loss for devices within 250 m of the receiver | Steps 4 and 7-10 | Holding the 0.25 km loss lowers the worst case by 7.2 dB at the fixed link and 13.8 dB at the FSS earth station | Real sites have buildings and trees nearby; P.2108 isn't defined below 0.25 km, so both rules are shown |
| 500 indoor devices per km² treated as all transmitting at once | Inputs, Steps 8-10 | ECC Report 327's active count (5 per km² per channel) puts the FSS worst case 2.0 dB under the criterion, instead of 4.3 dB over | ECC Report 327 Tables 18-19: 2,500 per km², 1% activity, five channels |
| All 7 outdoor devices per km² treated as handhelds at 1.5 m | Inputs | ECC Report 327 counts 0.8 portable devices per km²; the rest are vehicle and fixed units mounted at 5-10 m | ECC Report 327 Tables 22 and 43 |
| Every device transmits at the −41.3 dBm/MHz limit | Inputs | −0.5 dB with the measured device EIRP (−41.84 dBm/MHz) | Paper 1's AirTag measurement |
| No body loss | Inputs | Not modeled; ECC Report 327 applies 4 dB to half of portable devices | ECC Report 327 sec. 5.2.2.3 |
| No polarization mismatch | Inputs | Not modeled; ECC Report 64 applies 3 dB | ECC Report 64 sec. 7.1.1 |
| Fixed-link feeder loss 0 dB | Inputs | 1.3 dB in ECC Report 327's fixed-link study | ECC Report 327 Table 34 |
| One time percentage shared by every device | Aggregate | All paths are enhanced together; matters most for the short-term criteria | ECC Report 327 Study B draws it per path |
| Every device at full in-packet power at the same instant (+7.3 dB) | Short-term criteria | Short-term results only | Packets from different devices don't line up |
| The upper end (97.5th percentile) of 1,000 location realizations is reported | Step 9 | The median is 2.8 dB lower at the FSS earth station | A typical location is the median |
| Far-field antenna gain inside 160 m of the fixed-link dish | Steps 2 and 7 | An upper bound close to the tower | Near-field gain is lower |
| Interference I/N held constant for the whole fade sweep | Link performance | Upper bound on throughput loss | Interference and fades vary independently |

Some assumptions aren't worst case, and the paper says so:

- **Noise floor.** The paper uses the physical receiver noise, k·T₀·F·B. ECC Report 327's FSS figures appear to use the excess noise, k·T₀·(F − 1)·B, which would raise every FSS I/N by 5.3 dB and every fixed-link I/N by 1.7 dB (paper 2, ECC Report 327 recreation).
- **Flat terrain.** No device is elevated with a clear path. A device 30 m up with line of sight reaches −20 dB out to 7.7 km at the fixed link (paper 2, terrestrial section).
- **FSS elevation.** The dish points 10° up. At the 5° minimum operational elevation, ground devices would see more gain: ECC Report 64's horizon gains are 14.5 dBi at 5° against 7.0 dBi at 10°.
- **Even channel use.** On ECC Report 327's densities, devices spread evenly over five channels. ECC Report 327 doubles the devices as a sensitivity for uneven use; that lowers the FSS margin to 1.1 dB.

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

# Inputs

## Receivers

| Parameter | Fixed P-P link | FSS earth station | Source |
| --- | --- | --- | --- |
| Frequency | 7400 MHz | 7575 MHz | DoW working paper |
| Antenna | 1.8 m dish, 40.1 dBi, ITU-R F.699 pattern | 1.2 m dish, 31.5 dBi, RR Appendix 7/8 pattern | CommScope VHLP6-7W; ECC Report 327[^ecc327] |
| Height and pointing | 55 m, along a 40 km link (4/3 Earth) | 25 m rooftop, 10° elevation | ECC Report 327 |
| Noise | −109 dBm/MHz | −112.5 dBm/MHz | ITU-R F.758; ECC Report 327 |
| Feeder loss | 0 dB (all-outdoor radio; worst case) | 2 dB | ITU-R F.758-8; ECC Report 327 |

## Devices

| Parameter | Value | Source |
| --- | --- | --- |
| Channel | 8 (7238.4-7737.6 MHz), co-channel with both receivers | IEEE 802.15.4 HRP |
| Average EIRP | −41.3 dBm/MHz | 47 CFR 15.519(c) |
| In-packet power (short-term criteria) | +7.3 dB over the 1 ms average | 47 CFR 15.521(d), (g) |
| Height | 1.5 m | Handheld or ground-floor indoor use |
| Density, base case | 7 per km² handheld outdoors; 500 per km² indoors (urban), all treated as active. **Worst case.** | Paper 1, from ECC Report 327 via the FiRa report |
| Density, ECC Report 327 basis | 0.8 portable devices outdoors and 5 indoor devices per km² per channel, active | ECC Report 327 Tables 18-19, 22, 41-43 |
| Buildings | All traditional, or a 50/50 mix with thermally efficient | ITU-R P.2109[^p2109] |

## Criteria

| Receiver | I/N | Time | Source |
| --- | --- | --- | --- |
| Fixed link | −20 dB | 20% | ITU-R F.758-8, Table 4 |
| Fixed link | +19 dB | 0.00045% | ECC Report 251 (from ITU-R SF.1650) |
| Fixed link | +19 dB | 4.5×10⁻⁵% | ECC Report 327, sec. 4.1.2 |
| FSS earth station | −20 dB | 20% | ITU-R S.1432-1 (1% for other sources) |
| FSS earth station | −10.5 dB | 20% (80%) | As specified by NTIA [CONFIRM: source document] |
| FSS earth station | −6 dB | 0.03% (99.97%) | As specified by NTIA [CONFIRM: source document] |
| FSS earth station | −1.33 dB | 0.005% | ECC Report 327, Table 38 |

## Propagation

| Term | Model | Notes |
| --- | --- | --- |
| Basic loss | NTIA ITM v1.4 point-to-point over a flat profile[^itm] | Climate 5, N₀ 301, vertical polarization, mode 13, 50% confidence. Never below free space. Free space under 1 km. No ITU-R P.452. |
| Short-term basic loss | ITM at the criterion's percentage, and free space as a bound | No multipath or anomalous-propagation enhancement. ITM flags these percentages as far in its tail. |
| Clutter | ITU-R P.2108 section 3.2, at the device end[^p2108] | Paths of 0.25 km or more. Below that, two rules: no clutter loss, or the 0.25 km loss held. |
| Building entry | ITU-R P.2109, drawn per device | Indoor populations only. |
| Aggregate | Monte Carlo to 5 km (1,000 realizations); ITU-R SM.1757 integral method from 5 to 60 km | One time percentage shared by every device. |


# Overview: ground devices against each receiver

These two figures split paper 2's Figure 7 by receiver: one device against distance, and every population in aggregate.

![Figure 1: Fixed link: one ground device against distance, and the aggregate of handheld and indoor populations.](figures/ground/tg00_overview_fs.png){width=6.3in}

**Takeaway:** Without clutter one device reaches the fixed link's −20 dB criterion out to 7.4 km; in aggregate the worst case sits at the criterion (−20.0 dB), and −27.2 dB once the 0.25 km clutter loss is held.

![Figure 2: FSS earth station: one ground device against distance, and the aggregate of handheld and indoor populations.](figures/ground/tg00_overview_fss.png){width=6.3in}

**Takeaway:** Without clutter one device reaches the FSS earth station's −20 dB criterion out to 185 m; in aggregate the worst case reaches −15.7 dB, and −29.5 dB once the 0.25 km clutter loss is held.

# Step 1: where a ground device sits

![Figure 3: Side view of the fixed link with ground devices at 1.5 m.](figures/ground/tg01_geometry_fs.png){width=6.3in}

![Figure 4: Side view of the FSS earth station with ground devices at 1.5 m.](figures/ground/tg01_geometry_fss.png){width=6.3in}

The fixed link's beam is aimed at a tower 40 km away, so near the receiver it slopes slightly toward the ground. A device at 1.5 m is inside the half-power beam from 3.5 km out. The FSS dish points 10° up, so its beam never comes down to the ground: a device 200 m out is 16.7° off the dish axis.

# Step 2: receiver antenna pattern and gain toward the device

![Figure 5: Fixed-link antenna pattern (ITU-R F.699) with the off-axis angles ground devices reach.](figures/ground/tg02p_pattern_fs.png){width=6.3in}

![Figure 6: FSS earth station antenna pattern (RR Appendix 7/8) with the off-axis angles ground devices reach.](figures/ground/tg02p_pattern_fss.png){width=6.3in}

![Figure 7: Fixed-link gain toward a ground device against distance, on the azimuth and 90° off it.](figures/ground/tg02_gain_fs.png){width=6.3in}

![Figure 8: FSS earth station gain toward a ground device against distance, on the azimuth and 90° off it.](figures/ground/tg02_gain_fss.png){width=6.3in}

The patterns show why the two receivers differ. On its azimuth, the fixed link gives ground devices near-peak gain beyond 3.6 km: they sit inside its main beam. The FSS dish gives ground devices at most 12.0 dBi, 19.5 dB below its peak, because they are always at least 10° below its axis. Off its azimuth, the fixed link puts ground devices in its far sidelobes.

**Worst case.** Far-field gain is used everywhere. Inside 160 m of the fixed-link dish (2D²/λ), the real gain is lower, so the near-tower values are an upper bound.

# Step 3: basic transmission loss

![Figure 9: Fixed link: ITM over flat terrain against free space, and what ITM adds.](figures/ground/tg03_loss_fs.png){width=6.3in}

![Figure 10: FSS earth station: ITM over flat terrain against free space, and what ITM adds.](figures/ground/tg03_loss_fss.png){width=6.3in}

Over flat terrain at 20% of time, ITM gives the same loss as free space out to 26 km for the fixed link and 14 km for the FSS earth station. Beyond that it adds loss toward the radio horizons, at 35.6 km and 25.7 km. ITM therefore matters only for distant devices, which contribute little.

# Step 4: clutter loss

![Figure 11: P.2108 clutter loss at the fixed link's frequency, at 5, 50, and 95% of locations.](figures/ground/tg04_clutter_fs.png){width=6.3in}

![Figure 12: P.2108 clutter loss at the FSS earth station's frequency, at 5, 50, and 95% of locations.](figures/ground/tg04_clutter_fss.png){width=6.3in}

Clutter takes 32 dB off a device's signal at 1 km for the median location, at either receiver's frequency. P.2108 isn't defined below 0.25 km, so every result is computed twice: with no clutter loss inside 0.25 km (paper 1's rule), and with the 0.25 km value held (21 dB at the median).

**Worst case.** The no-clutter rule treats every device within 250 m as if it stood in the open, with nothing between it and the receiver. It decides the FSS result (Step 10).

# Step 5: building entry loss

![Figure 13: P.2109 building entry loss at the fixed link's frequency.](figures/ground/tg05_bel_fs.png){width=6.3in}

![Figure 14: P.2109 building entry loss at the FSS earth station's frequency.](figures/ground/tg05_bel_fss.png){width=6.3in}

An indoor device loses a median 17 dB getting out of a traditional building and 33 dB from a thermally efficient one, with a wide spread. The spread matters in aggregate, because the few devices with low building loss dominate.

# Step 6: one device, end to end

![Figure 15: Link budget for one device 1 km out on the fixed link's azimuth.](figures/ground/tg06_budget_fs.png){width=6.3in}

![Figure 16: Link budget for one device 1 km out on the FSS earth station's azimuth.](figures/ground/tg06_budget_fss.png){width=6.3in}

| Term | Fixed link | FSS earth station |
| --- | --- | --- |
| EIRP | −41.3 dBm/MHz | −41.3 dBm/MHz |
| Feeder | 0.0 dB | −2.0 dB |
| Antenna gain toward the device | +23.8 dBi | +10.8 dBi |
| Basic loss (ITM, 20%) | −109.8 dB | −110.0 dB |
| Clutter (50% of locations) | −32.2 dB | −32.2 dB |
| I/N outdoors | −50.5 dB | −62.2 dB |
| Building (indoor, median) | −17.6 dB | −17.4 dB |
| I/N indoors | −68.1 dB | −79.6 dB |

**Worst case.** The device transmits at the regulatory limit, with no body loss and no polarization mismatch, and the fixed link has no feeder loss.

# Step 7: where one device can exceed a criterion

![Figure 17: Plan view of single-device I/N around the fixed link.](figures/ground/tg07_map_fs.png){width=6.3in}

![Figure 18: Plan view of single-device I/N around the FSS earth station.](figures/ground/tg07_map_fss.png){width=6.3in}

With clutter at 50% of locations, one outdoor device never reaches the long-term criterion at the fixed link: the peak is −27.2 dB, close to the tower on the link's azimuth. At the FSS earth station it reaches −20 dB only within about 0.2 km of the dish, where no clutter loss is applied. With no clutter loss at all (a device in the open on the azimuth), it reaches −20 dB out to 7.4 km at the fixed link, if it transmits at least 20% of the time.

# Step 8: which devices make up the aggregate

![Figure 19: Fixed link: cumulative share of the mean aggregate against radius.](figures/ground/tg08_rings_fs.png){width=6.3in}

![Figure 20: FSS earth station: cumulative share of the mean aggregate against radius.](figures/ground/tg08_rings_fss.png){width=6.3in}

Under the no-clutter rule, indoor devices within 250 m give 75% of the aggregate at the fixed link and 99% at the FSS earth station. With the 0.25 km loss held, the contribution spreads out: devices within 5 km give 35% at the fixed link and 95% at the FSS earth station. The aggregate is mostly a question about the nearest few hundred meters.

**Worst case.** The densities count 500 indoor devices per km² as transmitting at once (see Inputs and [The densities, checked against ECC Report 327](#the-densities-checked-against-ecc-report-327)).

# Step 9: the aggregate against every criterion

Each receiver and criterion gets its own figure. Solid lines assume no clutter loss within 250 m; dashed lines hold the 0.25 km loss. The headline of each figure states the verdict for the worst population.

![Figure 21: Fixed link, long-term criterion (I/N −20 dB, 20% of time).](figures/ground/tg09a_fs_long.png){width=6.3in}

![Figure 22: Fixed link, short-term criterion (I/N +19 dB, 0.000045% of time, in-packet power).](figures/ground/tg09b_fs_short.png){width=6.3in}

![Figure 23: FSS earth station, long-term criteria (I/N −20 dB and −10.5 dB, 20% of time).](figures/ground/tg09c_fss_long.png){width=6.3in}

![Figure 24: FSS earth station, short-term criterion (I/N −6 dB, 0.03% of time, in-packet power).](figures/ground/tg09d_fss_short_6.png){width=6.3in}

![Figure 25: FSS earth station, short-term criterion (I/N −1.33 dB, 0.005% of time, in-packet power).](figures/ground/tg09e_fss_short_133.png){width=6.3in}

Long-term aggregate I/N, median and upper end (97.5th percentile over 1,000 location realizations):

| Receiver | Population | Median, no clutter < 0.25 km | Upper (97.5%) | Median, 0.25 km held | Upper (97.5%) |
| --- | --- | --- | --- | --- | --- |
| Fixed link | Handheld outdoors, 7/km² | −30.0 dB | −22.1 dB | −35.3 dB | −32.6 dB |
| Fixed link | Indoor, traditional, 500/km² | −22.3 dB | −20.0 dB | −28.0 dB | −27.2 dB |
| Fixed link | Indoor, 50/50 mix, 500/km² | −24.8 dB | −21.8 dB | −30.5 dB | −29.5 dB |
| FSS earth station | Handheld outdoors, 7/km² | −28.1 dB | −17.2 dB | −43.3 dB | −31.8 dB |
| FSS earth station | Indoor, traditional, 500/km² | −18.5 dB | −15.7 dB | −33.9 dB | −29.5 dB |
| FSS earth station | Indoor, 50/50 mix, 500/km² | −21.1 dB | −17.5 dB | −36.5 dB | −31.8 dB |

Worst population against each criterion, at the upper end:

| Receiver | Criterion | Time | Worst upper I/N, no clutter < 0.25 km | Margin | Worst upper I/N, 0.25 km loss held | Margin |
| --- | --- | --- | --- | --- | --- | --- |
| Fixed link | Long-term, I/N −20 dB | 20% | −20.0 dB | 0.0 dB (at the criterion) | −27.2 dB | +7.2 dB |
| Fixed link | Short-term, I/N +19 dB | 0.00045% | −12.6 dB | +31.6 dB | −19.1 dB | +38.1 dB |
| Fixed link | Short-term, I/N +19 dB | 4.5×10⁻⁵% | −12.6 dB | +31.6 dB | −19.1 dB | +38.1 dB |
| FSS earth station | Long-term, I/N −20 dB | 20% | −15.7 dB | −4.3 dB | −29.5 dB | +9.5 dB |
| FSS earth station | Long-term, I/N −10.5 dB | 20% | −15.7 dB | +5.2 dB | −29.5 dB | +19.0 dB |
| FSS earth station | Short-term, I/N −6 dB | 0.03% | −8.4 dB | +2.4 dB | −22.2 dB | +16.2 dB |
| FSS earth station | Short-term, I/N −1.33 dB | 0.005% | −8.4 dB | +7.1 dB | −22.1 dB | +20.8 dB |

The ITM estimate and the free-space bound differ by at most 0.3 dB on every short-term row, so the short-term verdicts don't depend on that choice.

**Worst case.** The tables report the upper end of the location realizations, not the median. The short-term rows put every device at full in-packet power at the same instant, and every path shares one time percentage.

# Step 10: what moves the result

![Figure 26: Fixed link: one-at-a-time sensitivity of the worst case, and the margin to each criterion.](figures/ground/tg10_verdict_fs.png){width=6.3in}

![Figure 27: FSS earth station: one-at-a-time sensitivity of the worst case, and the margin to each criterion.](figures/ground/tg10_verdict_fss.png){width=6.3in}

Changes to the upper long-term aggregate for indoor traditional devices with no clutter loss inside 0.25 km:

| Change | Fixed link | FSS earth station |
| --- | --- | --- |
| Base | −20.0 dB | −15.7 dB |
| 0.25 km clutter loss held | −7.2 dB | −13.8 dB |
| Densities are totals at 5% activity | −8.0 dB | −8.5 dB |
| 50/50 building mix | −1.8 dB | −1.8 dB |
| Measured device EIRP (−0.54 dB) | −0.5 dB | −0.5 dB |
| Monte Carlo boundary at 10 km | +0.3 dB | +0.3 dB |
| Second random seed | +0.1 dB | −0.2 dB |

The last two rows show the run's own noise, about ±0.3 dB. The fixed link's indoor case is therefore at the criterion, not clearly above or below it. The density row used a 5% activity factor; ECC Report 327's is 1%, which the next section applies.

# The densities, checked against ECC Report 327

The densities 7 and 500 per km² come from paper 1, which took them from ECC Report 327 through the FiRa simulation report and coded both as active devices.[^fira] ECC Report 327 itself shows that only the outdoor value is an active count:[^ecc327]

- **Indoor.** Tables 18 and 41 list 2,500 indoor devices per km² at a 1% activity factor, 25 active, spread over five 500 MHz channels: 5 active per km² per channel under today's power limit (Tables 19 and 42). Another 5 high-power indoor devices at −31.3 dBm/MHz aren't allowed under 47 CFR 15.517. The 500 is the per-channel total before the activity factor.
- **Outdoor.** The 7 per km² is already active and per channel, but it counts every outdoor class (Tables 22 and 43). Only 0.8 per km² are portable devices at 1.5 m; the rest are parking, logistics, access-control, and vehicle units, most mounted at 5-10 m.

Rerun on ECC Report 327's densities under U.S. rules (0.8 handheld and 5 indoor active devices per km², `matlab/example_ground_ecc327_rev1.m`), worst population at the upper end, no clutter loss within 250 m:

| Receiver | Criterion | Worst upper I/N, ECC 327 densities | Margin | Margin, 0.25 km loss held | Margin, devices doubled (uneven channels) |
| --- | --- | --- | --- | --- | --- |
| Fixed link | Long-term, F.758 (I/N −20 dB, 20% of time) | −25.7 dB | +5.7 dB | +20.5 dB | +4.6 dB |
| Fixed link | Short-term, ECC 251 (I/N +19 dB, 0.00045% of time) | −18.4 dB | +37.4 dB | +51.9 dB | +36.3 dB |
| Fixed link | Short-term, ECC 327 (I/N +19 dB, 4.5×10⁻⁵% of time) | −18.4 dB | +37.4 dB | +51.8 dB | +36.3 dB |
| FSS earth station | Long-term, S.1432 (I/N −20 dB, 20% of time) | −22.0 dB | +2.0 dB | +20.7 dB | +1.1 dB |
| FSS earth station | Long-term, -10.5 dB (I/N −10.5 dB, 20% of time) | −22.0 dB | +11.5 dB | +30.2 dB | +10.6 dB |
| FSS earth station | Short-term, -6 dB (I/N −6 dB, 0.03% of time) | −14.7 dB | +8.7 dB | +27.4 dB | +7.8 dB |
| FSS earth station | Short-term, ECC 327 (I/N −1.33 dB, 0.005% of time) | −14.7 dB | +13.4 dB | +32.1 dB | +12.5 dB |

Every criterion at both receivers is met. The worst case becomes a handheld device outdoors near the dish, not the indoor population. The density basis is still an open item with DoW.

# From I/N to link performance

The criteria above assume interference that acts like added Gaussian noise. Paper 2 tested that assumption for a drone, rung by rung. This section repeats the rungs for ground devices, on the same radio, receiver, and code models (paper 2, "From I/N to link performance").

| Rung | Method | What it answers | Ground-device result |
| --- | --- | --- | --- |
| 1 | I/N against the ITU-R criterion | Does interference exceed the sharing criterion? | Steps 9-10 |
| 2 | Threshold degradation, 10 log10(1 + I/N) | How much fade margin does it cost? | Below |
| 3-4 | SINR and adaptive modulation (fixed link) | How much throughput is lost? | Figure 28 |
| 5 | Is the aggregate noise-like inside the receiver? | Is the I/N criterion the right yardstick? | Figures 30 and 31 |
| 6 | Uncoded symbol errors with the aggregate waveform | How much worse than Gaussian noise? | Below |
| 7 | Forward error correction | Does coding absorb it? | Figure 29 |

## Rungs 2-4: fade margin and adaptive modulation at the fixed link

The fixed link runs the Cambium PTP 820C NTIA adaptive modulation from paper 2: a 40 km link at 7400 MHz, 30 MHz channel, 2048 QAM in clear sky with 17.4 dB of margin.[^ptp820c] Ground devices are many and mostly fixed, so their aggregate is quasi-static, unlike a drone crossing. The analysis holds each case's I/N for a sweep of fade depths from 0 to 50 dB and records where the radio steps down (`matlab/example_ground_link_rev1.m`).

![Figure 28: Fixed-link adaptive modulation with the ground aggregate held over a fade sweep.](figures/ground/lp01_acm_fs.png){width=6.3in}

| Case | I/N | Threshold rise | Mode change at 0, 20, 30 dB fade | Fade depths with a step down (0-40 dB) | Average throughput lost |
| --- | --- | --- | --- | --- | --- |
| Long-term upper, no clutter < 0.25 km | −20.0 dB | 0.04 dB | same, same, same | 0.9% | 0.18 Mbit/s |
| Long-term upper, 0.25 km loss held | −27.2 dB | 0.01 dB | same, same, same | 0.0% | 0.00 Mbit/s |
| Long-term upper, ECC 327 densities | −25.7 dB | 0.01 dB | same, same, same | 0.0% | 0.00 Mbit/s |
| Short-term upper (in-packet), no clutter < 0.25 km | −12.6 dB | 0.23 dB | same, same, same | 3.5% | 0.73 Mbit/s |
| Long-term median, no clutter < 0.25 km | −22.3 dB | 0.03 dB | same, same, same | 0.0% | 0.00 Mbit/s |

At the worst case, the thresholds rise 0.04 dB. The radio holds its clear-sky mode, and its mode in 20 dB and 30 dB fades. It drops one step only when a fade sits within 0.04 dB of a step boundary: 0.9% of fade depths, an average loss of 0.18 Mbit/s. With the 0.25 km loss held, on ECC Report 327's densities, or at the median location, it never changes mode.

**Worst case.** The I/N is held constant for the whole sweep, at the upper end of the location realizations.

## Rung 7: what the FSS earth station's decoder sees

Paper 2 found where the DVB-S chain and the DVB-S2 LDPC code fail with the real HRP waveform in the 25 MHz FSS receiver at Es/N0 = 6 dB.[^dvbs][^dvbs2] The ground aggregate against those points:

![Figure 29: FSS earth station: aggregate I/N against the post-FEC failure points.](figures/ground/lp03_fec_fss.png){width=6.3in}

| Case | I/N | Noise rise | Margin to DVB-S error-free limit | Margin to LDPC 1/2 failure | Margin to LDPC 3/4 failure |
| --- | --- | --- | --- | --- | --- |
| Long-term upper, no clutter < 0.25 km | −15.7 dB | 0.12 dB | 16.7 dB | 18.7 dB | 13.7 dB |
| Long-term upper, 0.25 km loss held | −29.5 dB | 0.00 dB | 30.5 dB | 32.5 dB | 27.5 dB |
| Long-term upper, ECC 327 densities | −22.0 dB | 0.03 dB | 23.0 dB | 25.0 dB | 20.0 dB |
| Short-term upper (in-packet, 0.03%), no clutter < 0.25 km | −8.4 dB | 0.59 dB | 9.4 dB | 11.4 dB | 6.4 dB |
| Short-term upper (in-packet, 0.005%), no clutter < 0.25 km | −8.4 dB | 0.59 dB | 9.4 dB | 11.4 dB | 6.4 dB |

The everyday worst case raises the noise floor 0.12 dB and sits 13.7 dB below the most fragile modeled failure point (LDPC rate 3/4). The rare-peak worst case, at full in-packet power, sits 6.4 dB below it. The satellite operating point is assumed. [CONFIRM: modem and C/N.]

## Rungs 5-7: is a crowd of ground devices noise-like?

One HRP packet in a 25-30 MHz receiver has a heavier tail than Gaussian noise (paper 2, rung 5). Ground devices raise a different question: the interference is the sum of many devices. The analysis takes the 21 realizations around the 97.5th percentile of each receiver's worst case. It records each device's share of the total (`ground_aggregate_rev1`, field `top_p`) and builds the aggregate waveform from independent 802.15.4z packets at those shares, with random time offsets. Gaussian noise stands in for the remainder.

![Figure 30: Fixed link: peak-to-average ratio of the aggregate waveform against the strongest device's share.](figures/ground/lp02_waveform_fs.png){width=6.3in}

![Figure 31: FSS earth station: peak-to-average ratio of the aggregate waveform against the strongest device's share.](figures/ground/lp02_waveform_fss.png){width=6.3in}

| Measure | Fixed link | FSS earth station |
| --- | --- | --- |
| Strongest device's share, worst-case realizations (median) | 21% | 22% |
| 99.99% peak-to-average, aggregate (median) | 10.8 dB | 10.2 dB |
| 99.99% peak-to-average, one device | 15.1 dB | 15.6 dB |
| 99.99% peak-to-average, Gaussian noise | 9.6 dB | 9.6 dB |
| Symbols more than 10 dB above the mean, aggregate (median) | 0.05% | 0.03% |
| Same, one device | 0.59% | 0.48% |

- **Rung 6, uncoded symbols (fixed link, 1024 QAM light FEC, 3 dB above threshold).** At I/N = −6 dB, the least noise-like worst-case aggregate costs 0.29 dB against Gaussian noise of equal power. One device costs 0.99 dB.
- **Rung 7, LDPC (FSS earth station, Es/N0 = 6 dB, floor-tracking receiver).** The rate 1/2 code first fails at I/N = +3.0 dB with the aggregate and +3.0 dB with one device. Rate 3/4 fails at −2.0 dB and −2.0 dB.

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

| Scenario | Power | Polarization loss | Recreated: time above −20 dB (median) | Published | Ratio | Recreated: time above +5 dB | Published |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1a | mean | 0 dB | 1.42% | 0.93% | 1.53 | 0.00% | 0.00% |
| 1b | mean | 0 dB | 3.56% | 1.80% | 1.98 | 0.00% | 0.00% |
| 2a | peak | 0 dB | 0.71% | 0.06% | 11.76 | 0.00% | 0.0026% |
| 2b | peak | 0 dB | 1.39% | 0.12% | 11.56 | 0.0067% | 0.0051% |
| 1a, 3 dB polarization | mean | 3 dB | 0.24% | 0.93% | 0.26 | 0.00% | 0.00% |

The mean-power scenarios reproduce within the registered factor of 2 (ratios 1.5 and 2.0). The peak-power scenarios don't: their long-term exceedance is 11.8 and 11.6 times the published value. On the peak criterion, scenario 2b gives 0.0067% against the published 0.0051%. The likely cause, not proven: in the recreation a device at peak power is 22.1 dB stronger but active 0.62% as often, so it reaches the criterion from about 160 times the area and the exceedance barely changes from the mean-power case; the published peak results fall by a factor of 15, which points to a detail of Study B's peak model that the report doesn't state. This is a miss against the registered check. A 3 dB polarization loss, which Study B doesn't state, changes scenario 1a from 1.42% to 0.24%: the result is steep in any fixed loss. Every recreated and published value is far inside the 20% of time the long-term criterion allows.

Paper 2 also recreated ECC Report 327's single-device MCL results for an outdoor device into a fixed link (Table 14) and an FSS earth station (Figures 42 and 43). The fixed-link line-of-sight case reproduced within 1.1%. The FSS figures reproduced only with the receiver's excess noise in place of its physical noise.

# Plain-language views

The ten figures in this section restate the results for readers who aren't engineers, and each one is built to stand alone as a slide. They use the same result files as Steps 1 to 10, on the base-case (worst-case) densities. Each headline is computed from the data, so it changes if the results change. The figures use four plain terms:

- **Everyday limit:** a long-term criterion, which interference may exceed no more than 20% of the time.
- **Rare-peak limit:** a short-term criterion, which applies to a tiny fraction of the time at full in-packet power.
- **Cautious:** no clutter loss for devices within 250 m of the receiver.
- **Buildings counted:** the 0.25 km clutter loss held for devices closer than 250 m.

![Figure 32: How close one phone must be to reach the everyday limit.](figures/ground/nv01_distance.png){width=6.3in}

**Takeaway:** One phone can only reach the everyday limit if it is in the open and close: 7.4 km on the fixed link's path, 185 m from the dish.

![Figure 33: What weakens one phone's signal on the way to the fixed link.](figures/ground/nv02_weaker.png){width=6.3in}

**Takeaway:** Buildings and trees alone make a phone's signal 1,600 times weaker before it reaches the fixed link.

![Figure 34: Room left under every limit, under both short-path assumptions.](figures/ground/nv03_margin.png){width=6.3in}

**Takeaway:** Ground devices stay under 6 of 7 limits even with the most cautious assumption; the exception, the dish's −20 dB everyday limit, has 9.5 dB of room once nearby buildings count.

![Figure 35: How much the worst case raises each receiver's noise floor.](figures/ground/nv04_noise.png){width=6.3in}

**Takeaway:** Even the worst ground case raises the satellite dish's noise floor by 0.12 dB, about 3%, for 20% of the time.

![Figure 36: Share of 1,000 neighborhood layouts that go over the everyday limit.](figures/ground/nv05_share.png){width=6.3in}

**Takeaway:** In 8 of 12 cases, none of 1,000 neighborhood layouts goes over the everyday limit; every case that does go over assumes no clutter loss within 250 m.

![Figure 37: Where the interference comes from, by distance from the receiver.](figures/ground/nv06_where.png){width=6.3in}

**Takeaway:** At the satellite dish, devices within 250 m make up 99% of the indoor-device interference under the cautious assumption; the question is what is next door, not what is across town.

![Figure 38: How many phones it would take to reach the everyday limit.](figures/ground/nv07_phones.png){width=6.3in}

**Takeaway:** It would take about 1,100 phones transmitting at once, all 1 km from the fixed link on its path, to reach its everyday limit, and about 17,000 for the satellite dish.

![Figure 39: A phone on the ground compared with a drone at the same distance.](figures/ground/nv08_drone.png){width=6.3in}

**Takeaway:** At 2 km a drone flying in the fixed link's beam is 42 dB stronger at the fixed link than a phone on the ground at the same distance.

![Figure 40: The worst case as cautious assumptions are relaxed one at a time.](figures/ground/nv09_ladder.png){width=6.3in}

**Takeaway:** The satellite dish's worst case falls from −15.7 dB to −32.4 dB, 12 dB under the limit, as three cautious assumptions are relaxed, and to −41.7 dB if the densities count all devices.

![Figure 41: Scorecard of every limit under both short-path assumptions.](figures/ground/nv10_scorecard.png){width=6.3in}

**Takeaway:** Ground UWB devices are under the limit in 12 of 14 checks; the other 2 depend on assuming nothing blocks devices within 250 m.

# What this means

- On the base case, which stacks worst-case assumptions, ground UWB devices legal today use most of the long-term allowance at both receivers, and they can exceed the FSS earth station's −20 dB criterion. They meet the −10.5 dB long-term criterion and every short-term criterion.
- On ECC Report 327's densities, every criterion at both receivers is met. A recreation of ECC Report 327's own fixed-link Monte Carlo study reproduces its mean-power results within a factor of 2, though not its peak-power results.
- What the link loses is small: at the fixed link's worst case, one modulation step at 0.9% of fade depths; at the FSS earth station, 13.7 dB below where the most fragile modeled decoder fails.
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
[^ecc327]: ECC Report 327, *Technical studies for the update of the Ultra Wide Band (UWB) regulatory framework in the band 6.0 GHz to 8.5 GHz* (October 1, 2021): sections 4.1.2-4.1.4 and 5.2.1, Tables 8, 9, 13, and 14 (pages 35-44); sections 5.3.1-5.3.2, Tables 37 and 38, and Figures 42-43 (pages 70-75), https://docdb.cept.org/download/3511.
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
