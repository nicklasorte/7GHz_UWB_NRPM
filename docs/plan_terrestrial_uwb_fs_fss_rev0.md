---
title: "Plan: terrestrial UWB devices into the fixed link and FSS earth station"
subtitle: "Rev 0 — DRAFT//PRE-DECISIONAL"
date: "December 3, 2026"
---

DRAFT//PRE-DECISIONAL

# Question

What do UWB devices on the ground, such as a person holding a phone or a tag, do to paper 2's fixed link and FSS earth station? How does that compare with drones?

Ground devices are already legal today (47 CFR 15.517 indoor, 15.519 handheld). They give the baseline that drone interference adds to, and they answer the plan item F2 in `plan_further_analyses_fs_fss_rev1.md`.

# Scenarios

| Device | Rule | Height | Where | EIRP | Activity |
| --- | --- | --- | --- | --- | --- |
| Handheld (phone, tag) outdoors | 47 CFR 15.519 | 1.5 m | Street level in urban or suburban clutter | −41.3 dBm/MHz | Activity factors from ECC Report 327 (cited by paper 1) |
| Indoor device | 47 CFR 15.517 | 1.5 m above floor, ground floor | Inside buildings | −41.3 dBm/MHz | As above |

Receivers: paper 2's fixed link (7400 MHz, 1.8 m CommScope dish at 55 m, ITU-R F.699 pattern, pointing along a 40 km link) and FSS earth station (7575 MHz, 1.2 m dish at 25 m, Appendix 7/8 pattern, 10° elevation). Both UWB channels 8 and 9, with channel 9 only through its skirt (plan A4).

# Propagation

Basic transmission loss from the device to the receiver:

L = L_ITM(d, time %) + L_clutter(d, location %)

- **ITM over flat terrain.** NTIA ITM v1.4 point-to-point mode, from `nicklasorte/matlab_itm` (`itm_p2p_rev1`, a port matched to the NTIA C++ reference). The terrain profile is flat: all elevations 0 m, spacing d/np. Settings: climate 5 (continental temperate), N₀ = 301, vertical polarization, ground permittivity 25 and conductivity 0.02 S/m (the repo's defaults), confidence 50%.
- **Time percentage.** ITM reliability equals the time percentage at which the loss is not exceeded. Long-term criterion (20% of time): reliability 20%. Short-term criteria: the criterion's time percentage.
- **P.2108 clutter at the device end.** ITU-R P.2108-1 section 3.2 terrestrial statistical model from `nicklasorte/itu_p2108` (`p2108_terrestrial_rev1`), for paths of 0.25 km or more. The receivers are above the clutter, so clutter applies at one end only. Location percentages: 50% and 5% (5% gives less loss).
- **Variability.** ITM location variability is removed (mode 13) because P.2108 supplies the location statistics.
- **Short paths.** ITM is valid from 1 km. Below 1 km: free space, plus P.2108 where d ≥ 0.25 km. Below 0.25 km: free space with no clutter loss (paper 1's conservative rule), and the 0.25 km clutter loss held as a sensitivity.
- **No P.452.**

# Analyses

| ID | Analysis | Method | Output |
| --- | --- | --- | --- |
| T1 | One handheld device near each receiver | I/N against distance along the receiver's azimuth and at 90° off it, for location 50% and 5%, time 50% and 20% | Distance at which I/N reaches each criterion |
| T2 | Aggregate of ground devices | Monte Carlo over the area out to the radio horizon, Poisson devices at paper 1's densities (7 per km² handheld outdoors; 500 per km² indoors with 17 dB building loss), random location percentage per device, activity factor, power sum in mW | I/N at each criterion's percentile, 95% interval |
| T3 | Ground compared with drones | Ratio of T2 to the drone aggregate (plan B3) and to the single-drone results | dB difference |
| T4 | ITM against free space | Same paths with free space only | dB difference by distance, to show what ITM and flat terrain add |

# Code

**Dependencies.** P.2108 comes only from `nicklasorte/itu_p2108` (`src/p2108_terrestrial_rev1`), and ITM only from `nicklasorte/matlab_itm` (`itm_p2p_rev1`). Both are cloned next to this repo and added to the path, the way `aggregate_drone_mc_rev4.m` loads `itu_p2108` (a `p2108_src` option defaulting to the sibling clone, with an error naming the repo if it's missing). The older local copy `matlab/p2108_terrestrial_clutter_rev1.m` isn't used by the new code.

- `ground_path_loss_rev1.m`: flat profile, ITM, short-path rules, P.2108. Vectorized over distance and location percentage.
- `ground_victim_interference_rev1.m`: device position to receiver off-axis angle and gain (reusing the geometry of `fixed_victim_interference_rev1`), then I/N.
- `example_ground_uwb_rev1.m`: T1-T4, writing `docs/dow_results/ground/*.csv`.
- `viz/viz17_ground_uwb_rev1.m`: I/N against distance for both receivers with and without clutter; aggregate CDF.
- Tests first (`tests/test_ground_path_loss_rev1.m`), with hand-worked values: free space below 1 km; P.2108 at 1 km, 7.4 GHz, 50% against the NTIA test vectors in `itu_p2108`; ITM flat at 1 km against free space within the two-ray envelope.

# Paper section

"Terrestrial UWB devices," after "Drone displays": the devices and rules, the propagation chain, T1 for both receivers, T2, the comparison with drones, and limitations.

# Order of work

1. Tests, then `ground_path_loss_rev1` and `ground_victim_interference_rev1`.
2. T4 and T1 (quick), then T2.
3. Figure and paper section.

DRAFT//PRE-DECISIONAL
