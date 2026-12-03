---
title: "Terrestrial UWB Devices, FSS Earth Stations, and Fixed Point-to-Point Links"
subtitle: "Working Paper, Rev 0 — DRAFT//PRE-DECISIONAL"
date: "December 3, 2026"
---

DRAFT//PRE-DECISIONAL

12-03-2026. Receivers: a fixed point-to-point (P-P) link and a fixed-satellite service (FSS) earth station. Interferers: ultra-wideband (UWB) devices on the ground, handheld outdoors and inside buildings, on channel 8.

This paper explains, step by step, what UWB devices on the ground do to the two receivers in the Department of War (DoW) working paper (`working_paper_uwb_fs_fss_rev0.md`). Ground devices are legal today under 47 CFR 15.519 (handheld) and 15.517 (indoor).[^cfr519][^cfr517] Their interference is the baseline that any drone UWB would add to. The method follows `plan_terrestrial_uwb_fs_fss_rev1.md`, which was red-teamed before the runs.

**Result:**

- **One device in the open.** A phone 1 km out on a receiver's azimuth gives I/N = −50.5 dB at the fixed link and −62.2 dB at the FSS earth station (Figure 6). Clutter does most of the work.
- **Fixed link, in aggregate.** Every short-term criterion is met by at least 31.6 dB. The long-term criterion is met by every population except indoor devices with no clutter loss within 250 m, which sit at the criterion (Figures 9 and 10).
- **FSS earth station, in aggregate.** Every short-term criterion is met, including I/N −6 dB at 0.03% of the time (2.4 dB margin), and so is the −10.5 dB long-term criterion (5.2 dB margin). The −20 dB long-term criterion is exceeded by up to 4.3 dB, but only if devices within 250 m of the dish get no clutter loss (Figures 11 to 13).
- **Two assumptions decide the answer (Figure 14).** Holding the 0.25 km clutter loss lowers the FSS worst case by 13.8 dB, and every criterion at both receivers is then met with at least 7.2 dB to spare. Counting the device densities as totals at 5% activity, not as active devices, lowers it by 8.5 dB.
- **What it means for drones.** Under the conservative short-path rule, ground devices already use most of the long-term allowance at both receivers. Drone UWB should be judged against what remains.

These are comparisons with ITU-R and ECC sharing criteria. They aren't a finding of harmful interference as defined in 47 CFR 2.1.

# The question and the approach

What do UWB devices on the ground do to a fixed P-P link and an FSS earth station, and which assumptions drive the answer? The analysis builds the answer in ten steps, one figure each:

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
| Feeder loss | 0 dB (all-outdoor radio) | 2 dB | ITU-R F.758-8; ECC Report 327 |

## Devices

| Parameter | Value | Source |
| --- | --- | --- |
| Channel | 8 (7238.4-7737.6 MHz), co-channel with both receivers | IEEE 802.15.4 HRP |
| Average EIRP | −41.3 dBm/MHz | 47 CFR 15.519(c) |
| In-packet power (short-term criteria) | +7.3 dB over the 1 ms average | 47 CFR 15.521(d), (g) |
| Height | 1.5 m | Handheld or ground-floor indoor use |
| Density | 7 per km² handheld outdoors; 500 per km² indoors (urban) | ECC Report 327 via FiRa, as used in paper 1 |
| Activity | None applied: paper 1 codes the densities as active devices | [CONFIRM: ECC Report 327 Table 1 lists density and activity factor separately] |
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

# Step 1: where a ground device sits

![Figure 1: Side views of the fixed link and the FSS earth station with ground devices at 1.5 m.](figures/ground/tg01_geometry.png){width=6.3in}

The fixed link's beam is aimed at a tower 40 km away, so near the receiver it slopes slightly toward the ground. A device at 1.5 m is inside the half-power beam from 3.5 km out. The FSS dish points 10° up, so its beam never comes down to the ground: a device 200 m out is 16.7° off the dish axis.

# Step 2: receiver gain toward the device

![Figure 2: Receiver gain toward a ground device against distance, on the azimuth and 90° off it.](figures/ground/tg02_gain.png){width=6.3in}

On its azimuth, the fixed link gives ground devices near-peak gain beyond 3.6 km. Off its azimuth, they sit in the far sidelobes. The FSS dish gives ground devices at most 12.0 dBi, 19.5 dB below its peak.

# Step 3: basic transmission loss

![Figure 3: ITM over flat terrain against free space, and what ITM adds.](figures/ground/tg03_loss.png){width=6.3in}

Over flat terrain at 20% of time, ITM gives the same loss as free space out to 26 km for the fixed link and 14 km for the FSS earth station. Beyond that it adds loss toward the radio horizons, at 35.6 km and 25.7 km. ITM therefore matters only for distant devices, which contribute little.

# Step 4: clutter loss

![Figure 4: P.2108 clutter loss against distance at 5, 50, and 95% of locations.](figures/ground/tg04_clutter.png){width=6.3in}

Clutter takes 32 dB off a device's signal at 1 km for the median location. P.2108 isn't defined below 0.25 km, so every result is computed twice: with no clutter loss inside 0.25 km (paper 1's conservative rule), and with the 0.25 km value held (21 dB at the median).

# Step 5: building entry loss

![Figure 5: P.2109 building entry loss distributions at 7.4 GHz.](figures/ground/tg05_bel.png){width=6.3in}

An indoor device loses a median 17 dB getting out of a traditional building and 33 dB from a thermally efficient one, with a wide spread. The spread matters in aggregate, because the few devices with low building loss dominate.

# Step 6: one device, end to end

![Figure 6: Link budget for one device 1 km out on each receiver's azimuth.](figures/ground/tg06_budget.png){width=6.3in}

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

# Step 7: where one device can exceed a criterion

![Figure 7: Plan view of single-device I/N around each receiver.](figures/ground/tg07_map.png){width=6.3in}

With clutter at 50% of locations, one outdoor device never reaches the long-term criterion at the fixed link: the peak is −27.2 dB, close to the tower on the link's azimuth. At the FSS earth station it reaches −20 dB only within about 0.2 km of the dish, where no clutter loss is applied. With no clutter loss at all (a device in the open on the azimuth), it reaches −20 dB out to 7.4 km at the fixed link, if it transmits at least 20% of the time.

# Step 8: which devices make up the aggregate

![Figure 8: Cumulative share of the mean aggregate against radius.](figures/ground/tg08_rings.png){width=6.3in}

Under the no-clutter rule, indoor devices within 250 m give 75% of the aggregate at the fixed link and 99% at the FSS earth station. With the 0.25 km loss held, the contribution spreads out: devices within 5 km give 35% at the fixed link and 95% at the FSS earth station. The aggregate is mostly a question about the nearest few hundred meters.

# Step 9: the aggregate against every criterion

Each receiver and criterion gets its own figure. Solid lines assume no clutter loss within 250 m; dashed lines hold the 0.25 km loss. The headline of each figure states the verdict for the worst population.

![Figure 9: Fixed link, long-term criterion (I/N −20 dB, 20% of time).](figures/ground/tg09a_fs_long.png){width=6.3in}

![Figure 10: Fixed link, short-term criterion (I/N +19 dB, 0.000045% of time, in-packet power).](figures/ground/tg09b_fs_short.png){width=6.3in}

![Figure 11: FSS earth station, long-term criteria (I/N −20 dB and −10.5 dB, 20% of time).](figures/ground/tg09c_fss_long.png){width=6.3in}

![Figure 12: FSS earth station, short-term criterion (I/N −6 dB, 0.03% of time, in-packet power).](figures/ground/tg09d_fss_short_6.png){width=6.3in}

![Figure 13: FSS earth station, short-term criterion (I/N −1.33 dB, 0.005% of time, in-packet power).](figures/ground/tg09e_fss_short_133.png){width=6.3in}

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

# Step 10: what moves the result

![Figure 14: One-at-a-time sensitivity of the worst cases, and the margin to each criterion.](figures/ground/tg10_verdict.png){width=6.3in}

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

The last two rows show the run's own noise, about ±0.3 dB. The fixed link's indoor case is therefore at the criterion, not clearly above or below it.

# Plain-language views

The ten figures in this section restate the results for readers who aren't engineers, and each one is built to stand alone as a slide. They use the same result files as Steps 1 to 10. Each headline is computed from the data, so it changes if the results change. The figures use four plain terms:

- **Everyday limit:** a long-term criterion, which interference may exceed no more than 20% of the time.
- **Rare-peak limit:** a short-term criterion, which applies to a tiny fraction of the time at full in-packet power.
- **Cautious:** no clutter loss for devices within 250 m of the receiver.
- **Buildings counted:** the 0.25 km clutter loss held for devices closer than 250 m.

![Figure 15: How close one phone must be to reach the everyday limit.](figures/ground/nv01_distance.png){width=6.3in}

**Figure 15 takeaway:** One phone can only reach the everyday limit if it is in the open and close: 7.4 km on the fixed link's path, 185 m from the dish.

![Figure 16: What weakens one phone's signal on the way to the fixed link.](figures/ground/nv02_weaker.png){width=6.3in}

**Figure 16 takeaway:** Buildings and trees alone make a phone's signal 1,600 times weaker before it reaches the fixed link.

![Figure 17: Room left under every limit, under both short-path assumptions.](figures/ground/nv03_margin.png){width=6.3in}

**Figure 17 takeaway:** Ground devices stay under 6 of 7 limits even with the most cautious assumption; the exception, the dish's −20 dB everyday limit, has 9.5 dB of room once nearby buildings count.

![Figure 18: How much the worst case raises each receiver's noise floor.](figures/ground/nv04_noise.png){width=6.3in}

**Figure 18 takeaway:** Even the worst ground case raises the satellite dish's noise floor by 0.12 dB, about 3%, for 20% of the time.

![Figure 19: Share of 1,000 neighborhood layouts that go over the everyday limit.](figures/ground/nv05_share.png){width=6.3in}

**Figure 19 takeaway:** In 8 of 12 cases, none of 1,000 neighborhood layouts goes over the everyday limit; every case that does go over assumes no clutter loss within 250 m.

![Figure 20: Where the interference comes from, by distance from the receiver.](figures/ground/nv06_where.png){width=6.3in}

**Figure 20 takeaway:** At the satellite dish, devices within 250 m make up 99% of the indoor-device interference under the cautious assumption; the question is what is next door, not what is across town.

![Figure 21: How many phones it would take to reach the everyday limit.](figures/ground/nv07_phones.png){width=6.3in}

**Figure 21 takeaway:** It would take about 1,100 phones transmitting at once, all 1 km from the fixed link on its path, to reach its everyday limit, and about 17,000 for the satellite dish.

![Figure 22: A phone on the ground compared with a drone at the same distance.](figures/ground/nv08_drone.png){width=6.3in}

**Figure 22 takeaway:** At 2 km a drone flying in the fixed link's beam is 42 dB stronger than a phone on the ground: the drone, not the phone, is what the limits need to manage.

![Figure 23: The worst case as cautious assumptions are relaxed one at a time.](figures/ground/nv09_ladder.png){width=6.3in}

**Figure 23 takeaway:** The satellite dish's worst case falls from −15.7 dB to −32.4 dB, 12 dB under the limit, as three cautious assumptions are relaxed, and to −41.7 dB if the densities count all devices.

![Figure 24: Scorecard of every limit under both short-path assumptions.](figures/ground/nv10_scorecard.png){width=6.3in}

**Figure 24 takeaway:** Ground UWB devices are under the limit in 12 of 14 checks; the other 2 depend on assuming nothing blocks devices within 250 m.

# What this means

- Under the conservative short-path rule, ground UWB devices legal today use most of the long-term allowance at both receivers, and they can exceed the FSS earth station's −20 dB criterion. They meet the −10.5 dB long-term criterion and every short-term criterion.
- The answer turns on devices within 250 m. A survey of what is actually within 250 m of a given earth station, or a validated short-path clutter model, would settle it.
- Drone UWB differs in two ways: drones get no clutter loss, and they can fly into the fixed link's main beam (DoW working paper). Drone results should be judged against what ground devices leave of each criterion, under the apportionment chosen with DoW.

# Scope and limitations

- **Flat terrain.** Real terrain can give a nearby device a clear path. A device 30 m up with line of sight reaches −20 dB out to 7.7 km at the fixed link (DoW working paper, terrestrial section).
- **Densities.** Treated as active devices. If they count all devices at 5% activity, the FSS worst case falls by 8.5 dB (Figure 23).
- **Short paths.** P.2108 isn't defined below 0.25 km; the two rules bracket the answer.
- **Antenna near field.** Far-field gain is used everywhere; inside 160 m of the fixed-link dish it's an upper bound.
- **No body loss.** Handheld devices have no body loss, which is conservative.
- **Urban densities only.** Suburban densities would be lower.

# Open items

- Whether the 7 and 500 per km² densities count active or total devices (ECC Report 327).
- The source document for the FSS criteria of −10.5 dB (80%) and −6 dB (99.97%).
- A regression check against paper 1's ground baseline (plan T6), and the ground-against-drone comparison on a common propagation basis (plan T3).
- A short-path clutter model or site data for devices within 250 m of an earth station.

# References

- Code: `matlab/ground_path_loss_rev1.m`, `ground_victim_interference_rev1.m`, `ground_aggregate_rev1.m`, `example_ground_figures_rev1.m`, `example_ground_plain_data_rev1.m`, and `matlab/viz/tg01`-`tg10` and `nv01`-`nv10` in nicklasorte/7GHz_UWB_NRPM. This paper is generated from the result files by `tools/build_terrestrial_paper_rev1.py`.
- Data: `docs/dow_results/ground_fig/`.

[^cfr519]: 47 CFR 15.519, technical requirements for hand-held UWB systems, https://www.ecfr.gov/current/title-47/chapter-I/subchapter-A/part-15/subpart-F/section-15.519.
[^cfr517]: 47 CFR 15.517, technical requirements for indoor UWB systems, https://www.ecfr.gov/current/title-47/chapter-I/subchapter-A/part-15/subpart-F/section-15.517.
[^ecc327]: ECC Report 327, *Technical studies for the update of the Ultra Wide Band (UWB) regulatory framework in the band 6.0 GHz to 8.5 GHz* (October 1, 2021): sections 4.1.2-4.1.4 and 5.2.1, Tables 8, 9, 13, and 14 (pages 35-44); sections 5.3.1-5.3.2, Tables 37 and 38, and Figures 42-43 (pages 70-75), https://docdb.cept.org/download/3511.
[^itm]: NTIA Irregular Terrain Model v1.4, https://github.com/NTIA/itm; MATLAB port at https://github.com/nicklasorte/matlab_itm (`itm_p2p_rev1`).
[^p2108]: Recommendation ITU-R P.2108-1, section 3.2 (unchanged in P.2108-2, November 2026); MATLAB port at https://github.com/nicklasorte/itu_p2108 (`p2108_terrestrial_rev1`).
[^p2109]: Recommendation ITU-R P.2109, *Prediction of building entry loss*; MATLAB port at https://github.com/nicklasorte/BEL_itu_p2109 (`bel_itu_p2109_rev1`).

DRAFT//PRE-DECISIONAL
