---
title: "Plan: terrestrial UWB devices into the fixed link and FSS earth station"
subtitle: "Rev 1 — DRAFT//PRE-DECISIONAL"
date: "December 3, 2026"
---

DRAFT//PRE-DECISIONAL

# Question

What do UWB devices on the ground, such as a person holding a phone or a tag, do to paper 2's fixed link and FSS earth station? How does that compare with drones?

Ground devices are already legal today (47 CFR 15.517 indoor, 15.519 handheld). They set the baseline that drone interference adds to. This plan is analysis F2 of `plan_further_analyses_fs_fss_rev1.md` and follows that plan's criteria, outcome rule, and pre-registration.

Rev 1 fixes the red team review in `reviews/red-team/2026-12-03-terrestrial-plan.md` (findings RT-01 to RT-13, cited where each fix appears).

# Scenarios

| Device | Rule | Height | Where | EIRP |
| --- | --- | --- | --- | --- |
| Handheld (phone, tag) outdoors | 47 CFR 15.519 | 1.5 m | Street level, urban and suburban clutter | −41.3 dBm/MHz average; in-packet up to +7.3 dB for short-term criteria (15.521(d), (g)); peak 0 dBm in 50 MHz (15.519(e)) for the peak criterion |
| Indoor device, ground floor | 47 CFR 15.517 | 1.5 m | Inside buildings | As above |
| Indoor device, upper floors (RT-11) | 47 CFR 15.517 | 1.5 m above floors 2-10 (3 m per floor) | Buildings near the receivers, including rooftop neighbors of the 25 m earth station | As above |

**Densities and activity (RT-02).** Paper 1's densities, 7 per km² handheld outdoors and 500 per km² indoors (urban, ECC Report 327 via FiRa), are coded in paper 1 as *active* devices (`aggregate_drone_mc_rev4.m` line 21). No activity factor is applied on top of them. Before T2 runs, the ECC Report 327 text is checked to confirm the densities are active, not total. If they're total, activity is applied once, from the same table. Suburban runs use ECC Report 327's suburban densities (RT-13).

**Body loss (RT-11).** 0 dB in the base case, which is conservative. A body-loss value from ECC Report 327 is a labeled sensitivity [CONFIRM: value and source].

Receivers: paper 2's fixed link (7400 MHz, 1.8 m CommScope dish at 55 m, ITU-R F.699 pattern, pointing along a 40 km link) and FSS earth station (7575 MHz, 1.2 m dish at 25 m, Appendix 7/8 pattern, 10° elevation). Channel 8 co-channel; channel 9 through its skirt as computed in plan A4 (RT-12).

# Propagation

## Long-term (20% and 50% of time)

L = max(L_ITM(d, time %), L_FS(d)) + L_clutter(d, location %) + L_building

- **ITM over flat terrain.** NTIA ITM v1.4 point-to-point mode from `nicklasorte/matlab_itm` (`itm_p2p_rev1`). The profile is flat: all elevations 0 m, spacing d/np. Settings: climate 5, N₀ = 301, vertical polarization, permittivity 25, conductivity 0.02 S/m (repo defaults), confidence 50%, mode 13. With flat terrain, ITM's location spread is already 0, so there's no double count with P.2108 (red team P3).
- **Time convention.** In the port, loss rises with reliability: reliability r returns the loss not exceeded r% of the time. The level exceeded 20% of the time uses r = 20 (red team P2, checked in `itm_percentiles.m`).
- **Free-space floor (RT-03).** max(ITM, free space), matching the floor rule in `plan_further_analyses_fs_fss_rev1.md`. Output records how often the floor binds.
- **Validity.** `validity="error"`: paths under 1 km use free space (below), not ITM. Every `itm:validity:Caution` warning is logged in the run log.
- **No P.452.**

## Short-term criteria (RT-01)

Short-term levels are computed two ways, and both are reported. **Decision (Nick, December 3, 2026): ITM may be used for short-term; no multipath or anomalous-propagation enhancement; no ITU-R P.2001.**

- **ITM estimate.** ITM over flat terrain at the criterion's time percentage (0.005%, 0.00045%, 4.5×10⁻⁵%), with the free-space floor, plus clutter, at in-packet power. These percentages are in ITM's far tail: the port raises `itm:validity:Caution` below about 0.1% (README; core line 826), and every such warning is logged. On paths of a few kilometres ITM's time variability is almost zero, so the estimate there is close to the median loss.
- **Free-space bound.** Free space plus clutter (a location statistic, independent of time), at in-packet power. With the floor, the ITM estimate can never show more interference than this bound.

The paper states that neither has an enhancement term, and gives the verdict under both; a verdict that differs between them is reported as depending on the short-term propagation model.

## Clutter

ITU-R P.2108-2 (November 2026; section 3.2 unchanged from P.2108-1) terrestrial statistical model, from `nicklasorte/itu_p2108` only (`src/p2108_terrestrial_rev1`), at the device end. The receivers are above the clutter (tower at 55 m; earth station at 25 m against representative clutter heights of 10-20 m), so the one-terminal-in-clutter model applies (red team P5) (RT-13).

**Overlap with ITM's near-ground loss (RT-07).** P.2108 section 3.2 may be added to basic transmission loss but not to a model that already accounts for clutter; its data used terminals up to 6 m. Over flat ground with a 1.5 m terminal, ITM adds near-ground loss beyond the two-ray breakpoint (about 8 km here). So every result is also run as free space plus P.2108 (T4b), and the paper reports both. The reference loss behind P.2108's statistics is checked in ITU-R Report P.2402 [CONFIRM].

## Short paths (RT-06)

- Under 0.25 km, P.2108 doesn't apply. Two rules bracket every verdict: (a) no clutter loss (paper 1's conservative rule); (b) the 0.25 km clutter loss held. Both are reported; a verdict that differs between them is reported as depending on this assumption.
- Under 1 km, free space replaces ITM. A continuity check at 1 km reports the jump.
- Inside the fixed-link dish's far-field distance (2D²/λ = 160 m), far-field gain is flagged as an upper bound (plan C3).

## Building entry loss (RT-09)

Drawn per device from ITU-R P.2109 with `nicklasorte/BEL_itu_p2109`, at 7.4-7.6 GHz and the device-to-receiver elevation angle. Building mix: all traditional, and 50/50 traditional and thermally efficient [proposed; frozen in the pre-registration]. The fixed 17 dB is kept only for the regression check (T6).

# Criteria and decision rule (RT-05)

From `plan_further_analyses_fs_fss_rev1.md`:

| Receiver | Long-term | Short-term |
| --- | --- | --- |
| Fixed link | I/N −20 dB, 20% of time | I/N +19 dB at 0.00045% of a year (ECC 251) and at 4.5×10⁻⁵% (ECC 327, worst month [CONFIRM]) |
| FSS earth station | I/N −20 dB, 20% | I/N −1.33 dB, 0.005% |

- Apportionment cases 0, 10, and 20 dB (F1). Time base: year and worst month (RT-12).
- Outcome rule: pass if the upper end of the 95% interval is below the threshold, fail if the lower end is above it, inconclusive if it straddles.
- **How the ground result enters the verdict.** Ground devices are legal today, so their result isn't a verdict on drones. It sets how much of each criterion is already used. The drone core analyses (B1-B3) are then judged against what's left: allowance × apportionment − ground share. If the ground share alone fails a criterion, that's reported as a finding about existing rules, separately.
- **Single-device activity rule (RT-12).** A single device active less than 20% of the time can't by itself exceed a 20%-of-time criterion (paper 1); T1's long-term distances are therefore "if the device transmits at least 20% of the time."

# Analyses

| ID | Analysis | Method | Output |
| --- | --- | --- | --- |
| T1 | One device near each receiver | I/N against ground distance along the receiver's azimuth and at 90° off it, handheld and indoor (each floor), location 50% and 5%, both short-path rules, long-term (ITM) and short-term (ITM estimate and free-space bound) | Distance at which I/N reaches each criterion; the main-beam band (fixed link: depression under 0.75° beyond about 4.2 km, out to the 35.6 km radio horizon) reported separately (RT-11) |
| T2 | Aggregate of ground devices | Rings out to the horizon and beyond until a ring adds under 0.1 dB to the total. Inner rings (to 5 km): Monte Carlo with Poisson devices. Outer rings: the ITU-R SM.1757 integral (mean) method, since millions of devices make the sum converge to its mean (RT-04). | I/N at each criterion's percentile with a 95% interval |
| T3 | Ground compared with drones | On a common propagation basis (free space plus clutter for both) and on the mixed basis (RT-08) | dB difference |
| T4 | ITM against free space | T4a: ITM flat against free space, no clutter. T4b: free space plus P.2108 against ITM plus P.2108 (RT-07) | dB difference by distance; how often the floor binds |
| T5 | Elevated device (RT-11) | A device on high ground or an upper floor with a line-of-sight path into the main-beam band: free space, no clutter | Shows that flat terrain isn't always conservative |
| T6 | Regression against paper 1 (RT-08) | Rerun paper 1's Step 9 setup (P.528, 20 km handheld and 5 km indoor cutoffs, 17 dB) through the new code with P.528 swapped in | Paper 1's margins reproduced within 0.2 dB, or the difference explained |

## Monte Carlo design (RT-04)

- **Loss table.** With flat terrain, ITM depends only on distance and time percentage. L(d, p_time) is precomputed once on a log-distance grid and interpolated (`griddedInterpolant`).
- **Time.** One time percentage per iteration, shared by every device: atmospheric variability is common to all paths. (Paper 1 drew it per device, which smooths the tail.)
- **Location.** One clutter and building-loss draw per device per iteration, which treats each iteration as one realization of where devices are. The spread across realizations is reported separately from the time distribution.
- **Iterations.** The long-term criteria need the 80th percentile: at least 10 samples beyond it means 50 iterations; the plan uses 5,000. Short-term uses the free-space bound, which doesn't vary with time, so its distribution is over location realizations only, with the same count.
- **Tails reported.** Each run logs the number of samples beyond each percentile used.

# Code

**Dependencies.** P.2108 only from `nicklasorte/itu_p2108` (`src/p2108_terrestrial_rev1`), ITM only from `nicklasorte/matlab_itm` (`itm_p2p_rev1`), building loss from `nicklasorte/BEL_itu_p2109`. Each is cloned next to this repo and added to the path the way `aggregate_drone_mc_rev4.m` loads `itu_p2108` (a source-folder option defaulting to the sibling clone, with an error naming the repo if it's missing). The older local copy `matlab/p2108_terrestrial_clutter_rev1.m` isn't used.

- `ground_path_loss_rev1.m`: flat profile, ITM with the free-space floor, short-path rules, P.2108, optional building loss; vectorized over distance and percentages.
- `ground_victim_interference_rev1.m`: device position to receiver off-axis angle and gain (geometry of `fixed_victim_interference_rev1`), then I/N.
- `ground_aggregate_rev1.m`: rings, Monte Carlo inner region, integral outer region.
- `example_ground_uwb_rev1.m`: T1-T6, writing `docs/dow_results/ground/*.csv` and a run log.
- `viz/viz17_ground_uwb_rev1.m`: I/N against distance for both receivers (long-term and short-term, both short-path rules); aggregate CDF; ground against drone.

## Tests (written and committed first; expected values worked by hand) (RT-10)

- Free space: 109.83 dB at 1 km and 7400 MHz; 110.04 dB at 1 km and 7575 MHz; 97.79 dB at 0.25 km and 7400 MHz.
- P.2108 section 3.2 at 1 km and 7.4 GHz: 32.17 dB at 50% of locations and 24.79 dB at 5% (σ_cb = 4.49 dB); and every row of `itu_p2108/tests/TerrestrialStatisticalModelTestData.csv` reproduced within 0.1 dB through the wrapper.
- Free-space floor: the wrapper's loss is never below free space at any distance or time percentage.
- Continuity at 1 km: the jump from free space to ITM is reported, and the test fails if it exceeds 3 dB.
- Short-path step: under rule (a) the loss at 0.249 km has no clutter; under rule (b) it equals the 0.25 km clutter loss.
- Flat profile: the profile has np + 3 elements, all elevations 0.
- One time draw per iteration: all devices in an iteration share it.

# Paper section

"Terrestrial UWB devices," after "Drone displays": the devices and rules, the propagation chain and its limits (ITM long-term only, the short-term bound, the free-space floor, the short-path bracket), T1 for both receivers, T2, T5, the comparison with drones (T3) on both bases, the regression check (T6), and limitations.

# Order of work

1. Confirm the densities are active (ECC Report 327).
2. Tests, then `ground_path_loss_rev1` and `ground_victim_interference_rev1`.
3. T6 (regression) and T4, then T1, T5, T2, T3.
4. Figure and paper section.

DRAFT//PRE-DECISIONAL
