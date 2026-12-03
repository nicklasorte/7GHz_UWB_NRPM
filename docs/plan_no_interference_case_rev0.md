---
title: "Plan: further analyses to show whether UWB drones interfere with FSS earth stations and fixed links"
subtitle: "Rev 0 — DRAFT//PRE-DECISIONAL"
date: "December 3, 2026"
---

DRAFT//PRE-DECISIONAL

# Purpose

Paper 2 (`working_paper_uwb_fs_fss_rev0.md`) answers the Department of War (DoW) concerns with one drone, at the regulatory limit, in the worst geometry. This plan lists everything else we could analyze to show whether that worst case represents real operations, and whether harmful interference is likely.

The goal is a defensible answer, not a chosen one. Each analysis below has a decision rule, set before it runs, that says what result would count as "no interference expected," what would count as "interference possible," and what would be inconclusive. Results are reported whichever way they come out. Analyses that could make the answer worse are in the plan on purpose (section "Analyses that could cut the other way").

# Where the current paper is conservative

The paper's worst case stacks these assumptions. Each one is a candidate for a realistic replacement.

| Assumption in paper 2 | Realistic alternative | Basis for the alternative |
| --- | --- | --- |
| EIRP at the limit, −41.3 dBm/MHz | Measured device EIRP | Paper 1 AirTag measurement, −41.84 dBm/MHz |
| Isotropic UWB antenna, no airframe blockage | Measured or modeled drone-mounted antenna pattern | Not yet sourced |
| Continuous transmission | Activity factor of 1-5% | ECC Report 327 Table 18 (0.25-5%); NPRM paras. 37-38 (under 1% per 24 hours); paper 1 |
| Drone on the beam centreline | Drones distributed by FAA-derived density | Paper 1 density chain (0.03 airborne drones per km² in New York City, average hour) |
| No polarization loss | 3 dB for a randomly oriented linear antenna | ITU-R practice [CONFIRM: cite the Recommendation] |
| Far-field antenna gain at all ranges | Near-field gain inside 2D²/λ (160 m) | Physical optics of the reflector |
| FSS dish at 10° elevation | Elevation to the actual geostationary satellites from each latitude | Public orbital positions |
| Fixed DVB-S2 MODCOD at Es/N0 = 6 dB | ACM on the satellite downlink | WGS-certified modems support DVB-S2 with ACM |
| No BCH outer code | DVB-S2 BCH, t = 12 at rates 1/2 and 3/4 | EN 302 307-1 Table 5a |
| Free space | Terrain and site shielding at real or representative sites | P.452 with a public DEM |

# Analyses

Effort: S (under a day), M (a few days), L (weeks or outside help). "Direction" says which way the result can move the answer; "either" means it can make things worse.

## A. The emitter as it really is

| ID | Analysis | Method (MATLAB built-ins first) | Direction | Data | Effort | Decision rule (set before the run) |
| --- | --- | --- | --- | --- | --- | --- |
| A1 | Activity factor of drone UWB uses (ranging rate × packet length) | From the research note's use cases: packets per second × 168.4 µs HRP packet; apply to the 20% long-term criterion and to the ACM time-loss results | Better | Public: FiRa, ECC Report 327, NPRM, paper 1 | S | If every cited use is below 20% activity, report that one drone can't exceed the long-term criterion; report short-term separately |
| A2 | Measured EIRP of HRP devices | Reuse paper 1 AirTag result; search for other public measurements (FCC test reports in EAS for drone UWB modules) | Better | FCC EAS test reports (public) | S | Use the highest measured value found, not the mean |
| A3 | Drone-mounted antenna pattern and airframe blockage | Antenna Toolbox model of a UWB patch or monopole on a ground plane (`patchMicrostrip`, `pattern`); compare against any published pattern | Either | Public datasheets of UWB modules | M | Use the pattern's maximum toward the receiver at each elevation, not its average, unless the orientation statistics are sourced |
| A4 | Channel 9 skirt into the FSS and fixed-link channels | IEEE 802.15.4 HRP transmit mask applied at 587 MHz offset; note 47 CFR 15.519 allows −41.3 dBm/MHz across 3.1-10.6 GHz, so only the device mask, not the rule, limits the skirt | Better if drones are channel 9 only | IEEE 802.15.4-2020 mask [CONFIRM] | S | Report the mask attenuation and state that it holds only as a device or rule condition |
| A5 | BCH outer code on the LDPC runs | Per-frame error count ≤ 12 → frame decodes (EN 302 307-1 Table 5a) | Better (small) | Existing runs | S | Report the change in first failing I/N; expect none |

## B. Where drones actually are

| ID | Analysis | Method | Direction | Data | Effort | Decision rule |
| --- | --- | --- | --- | --- | --- | --- |
| B1 | Probability a drone is in the fixed link's exceedance volume | Monte Carlo with paper 1's density chain; volume where I/N ≥ −20 dB from `fs_drone_approach_rev1`; Poisson occupancy | Better | Paper 1 density | M | Report expected seconds per year above each criterion against the criterion's time percentage (20% and 0.00045%) |
| B2 | Same for the FSS earth station | As B1, with the FSS pattern | Better | Paper 1 density | M | As B1, against 20% and 0.005% |
| B3 | Aggregate drones (many at once) | Paper 1 aggregate Monte Carlo adapted to FS and FSS patterns; power sum in mW | Either | Paper 1 code | M | The 99.995th percentile of aggregate I/N against the short-term criterion; report the density at which it fails |
| B4 | FSS dish elevation from real latitudes | Elevation to public WGS and commercial X-band GEO slots for CONUS latitudes (`aer` from Mapping Toolbox) | Better | Public orbital positions | S | Recompute Figure 2 at the 5th-percentile elevation, not the median |
| B5 | Terrain and site shielding | P.452 with SRTM or 3DEP terrain at a few representative public sites; earth station berms or fences only if public | Better | Public DEM | M | Report per site; never apply shielding to a generic case |

## C. What the receivers actually lose

| ID | Analysis | Method | Direction | Data | Effort | Decision rule |
| --- | --- | --- | --- | --- | --- | --- |
| C1 | Errored seconds and unavailability per year (rung 8) | P.530 fade distribution for the 40 km link × drone occupancy from B1; ACM mode per second | Better | ITU-R P.530, F.1668 | M | Compare the added errored seconds with the F.1668 objective's apportionment to interference [CONFIRM value before the run] |
| C2 | Satellite downlink ACM | DVB-S2 MODCOD table (EN 302 307-1 Table 13) with a clear-sky Es/N0 spread; same method as the microwave ACM | Better | Public standard | S | Report time at a reduced MODCOD per crossing |
| C3 | Near-field gain of the fixed-link dish | Antenna Toolbox `reflectorParabolic` with physical optics, near-field `EHfields` at 30-160 m; compare with far-field gain | Better | Public dish size | M | Replace the 108 m throughput distance only if the computed near-field gain is below far-field at that range |
| C4 | Peak criterion with the real waveform | I_P50/N_A50 in 50 MHz from the HRP generator (ITU-R SM.2057 eq. 69 via ECC Report 327 sec. 5.2.1.5) | Either | Existing waveform code | S | Pass if ≤ +5 dB at the paper's worst-case distance |
| C5 | Radio's own FEC and frame size | Request from the vendor; until then run LDPC at short (16,200) and normal frames to bracket | Either | Vendor | S (bracket) | Report the spread between frame sizes as the uncertainty |

## D. Measurement

| ID | Analysis | Method | Direction | Data | Effort | Decision rule |
| --- | --- | --- | --- | --- | --- | --- |
| D1 | Laboratory injection (rung 10) | 802.15.4z signal into a PTP 820C-class radio and a WGS-certified DVB-S2 modem; measure BER, errored seconds, ACM steps; follow `its_test_plan_rev0.md` | Either | Hardware, NTIA ITS | L | Pass/fail metric set in the test plan before testing |
| D2 | Recreate NTIA TR-06-437 with the HRP waveform | Model the C-band DTV receivers' measured thresholds with the HRP waveform | Either | Public report | M | Report the HRP case against the report's worst UWB signal type |

## E. Precedent and policy

| ID | Analysis | Method | Direction | Data | Effort | Decision rule |
| --- | --- | --- | --- | --- | --- | --- |
| E1 | Interference record of existing UWB in 7-8.5 GHz | Search FCC and NTIA public records for interference complaints since 2002 | Weak either way | Public records | S | Report what is found; absence of complaints isn't evidence of no interference |
| E2 | Mitigation conditions | Turn results into candidate conditions: activity limit, channel 9 only, altitude ceiling, distance from listed sites, Remote ID geofencing | — | Results above | S | Each condition cites the analysis that sizes it |

# Analyses that could cut the other way

These run alongside the rest:

- **Tower and site inspection drones.** Drones that inspect microwave towers or earth stations fly in the main beam, close in, by design. Include this use case in B1-B3 and A1.
- **Hovering drones.** Photography and inspection drones hover. A hovering drone near the beam produces a long exceedance, unlike the 15 mph crossing.
- **Aggregate at peak density** (B3).
- **Peak criterion** (C4).
- **Narrower victim receivers** (a few MHz), where HRP bursts resolve into pulses and the LDPC weakness found in paper 2 applies.

# Order of work

1. S items first: A1, A2, A4, A5, B4, C2, C4.
2. Then B1-B3 (they need A1), C1 (needs B1), C3, B5.
3. D1 and D2 need outside resources; start the request now.
4. E2 last, from the results.

# Ambition upgrade

- **Altitude:** the deliverable that matters is a short memo of conditions NTIA could recommend to the FCC, each sized by an analysis here (E2).
- **Range:** a statistician reviews the Monte Carlo design (B1-B3); a federal operations planner checks the fixed-link and earth station stand-ins; a DoW engineer red-teams the conclusions.

DRAFT//PRE-DECISIONAL
