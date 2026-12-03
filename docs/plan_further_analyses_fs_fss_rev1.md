---
title: "Plan: further analyses of UWB drones, FSS earth stations, and fixed links"
subtitle: "Rev 1 — DRAFT//PRE-DECISIONAL"
date: "December 3, 2026"
---

DRAFT//PRE-DECISIONAL

# Purpose

Paper 2 (`working_paper_uwb_fs_fss_rev0.md`) answers the Department of War (DoW) concerns with one drone, at the regulatory limit, in the worst geometry. This plan lists the further analyses that would show whether harmful interference to FSS earth stations and fixed links is likely in real operations, and what conditions, if any, would prevent it.

The plan is a test with three possible answers for each receiver and UWB channel: no interference expected, interference possible but prevented by a stated condition, or interference likely, which leads to recommending against drone UWB on that channel. Analyses that can make the answer worse carry the same weight as those that can make it better.

No ITU-R P.452 is used anywhere in this plan.

Rev 1 fixes the findings of the red team review in `reviews/red-team/2026-12-03-further-analyses-plan.md` (branch `red-team/2026-12-03-further-analyses-plan`). The finding IDs (RT-01 to RT-16) are cited where each fix appears.

# How the decision rules work

## Freezing (RT-01, RT-02)

Before any run, NTIA and DoW sign a pre-registration for this plan, in the form of paper 1's `preregistration_protocol_rev0.md` and `joint_assumptions_agreement_rev0.md`. It fixes:

- The criteria and time bases (next section).
- The apportionment case used for the verdict (F1).
- The reference drone densities (B3).
- Every threshold this plan leaves as a proposal.

Changes after signing go in an amendment log with the date, the reason, and both signatures. A result computed before an amendment is reported under the rule in force when it ran.

## One outcome rule for every analysis (RT-01)

Each analysis produces a metric with a 95% interval (a Monte Carlo interval or a sensitivity range). Its threshold is in the table.

- **Pass:** the upper end of the interval is below the threshold.
- **Fail:** the lower end is above the threshold.
- **Inconclusive:** the interval contains the threshold. The analysis is rerun with more samples or narrower inputs once, and stays inconclusive if it still straddles.

## Combining results into a verdict (RT-01, RT-02)

For each receiver (fixed link, FSS earth station) and each UWB channel (8, 9):

1. **No interference expected:** every core analysis passes. The core analyses are B1, B2, B3, C4, F1 at the frozen apportionment case, every row of the worse-case set W, and G1-G2 when drone displays are in scope.
2. **Interference possible, preventable:** a core analysis fails, and the core set passes again with one or more conditions from E2 applied. The verdict names the conditions.
3. **Interference likely:** no tested condition makes the core set pass. The verdict recommends against drone UWB on that channel for that receiver class.
4. **Inconclusive:** any core analysis is inconclusive after its rerun. The verdict says which one and what data would settle it (often D1).

Supporting analyses (A, C1-C3, C5, D, E1) change inputs to the core set. They don't produce verdicts on their own.

# Criteria and time bases (RT-03, RT-04, RT-11)

| Receiver | Long-term | Short-term (both run; the stricter decides unless the pre-registration says otherwise) |
| --- | --- | --- |
| Fixed link | I/N −20 dB, 20% of time (ITU-R F.758-8 Table 4) | (a) I/N +19 dB, 0.00045% of a year, 142 s (ECC Report 251 sec. 2.1.1, from SF.1650). (b) I/N +19 dB, 4.5×10⁻⁵% (ECC Report 327 sec. 4.1.2, a factor of 10 below SF.1650), about 1.2 s if applied per month [CONFIRM: ECC 327 sec. 5.2.2 month basis] |
| FSS earth station | I/N −20 dB, 20% (S.1432 allots 1% to all other sources) | I/N −1.33 dB, 0.005% (ECC Report 327 Table 38), and DoW's own criterion if it provides one |

Paper 2 used (a). If (b) applies per month, paper 2's fixed-link short-term statements need revision. That's logged as an open item for paper 2, not changed here.

Error-performance objectives come from ITU-R F.1668. Their apportionment to interference comes from ITU-R F.1094 (the Z% for other sources) [CONFIRM: current edition and Z value, fixed in the pre-registration].

# Where paper 2 could be too conservative, and where too lenient (RT-02, RT-05, RT-12, RT-13)

| Assumption in paper 2 | Could be less severe | Could be more severe |
| --- | --- | --- |
| EIRP at −41.3 dBm/MHz | Measured devices; the one public measurement (AirTag, −41.84) is only 0.54 dB below, so this is small | The limit stays the base case: a certified device may sit at it. In-packet power can be up to 7.3 dB above the 1 ms average (47 CFR 15.521(d), (g); `assumptions_and_red_team_rev0.md` U4-U5) |
| One UWB radio per drone | — | Several radios per drone (ranging to multiple anchors) |
| Continuous transmission | Activity of 0.01-5% for ground uses (ECC Report 327 Table 18), as a proxy only | Continuous two-way positioning during flight (research note, use-case table). CEPT doesn't permit UWB in flying models (ECC Decision (06)04, as amended 2022), so no European drone data exist |
| Isotropic antenna | Airframe blockage toward the ground | Antenna gain above 0 dBi toward the receiver |
| Polarization loss 0 dB | Random polarization in aggregate runs (ECC Report 302 value [CONFIRM]); 3 dB linear-to-circular if the FSS terminal polarization is public | 0 dB stays for single-entry runs (ECC Report 327 Table 13) |
| 1.2 m FSS dish, 31.5 dBi | — | Up to 9 m, 49.2 dBi, 71 K (ECC Report 327 Table 37; paper 2's recreation gives 25,386 m main beam to main beam) |
| FSS elevation 10° | Higher elevations at southern sites | 5.3° at 45°N for a satellite 70° away in longitude (derived); lower for some slots |
| Fixed-link noise −109 dBm/MHz | — | Down to −111.5 dBm/MHz (ITU-R F.758-8 Table 9) |
| Fixed-link antenna 40.1 dBi | — | 48.6 dBi dishes (`plan_dow_fss_fs_rev0.md`) |
| Far-field gain inside 160 m | Lower on-axis gain in the near field | Near-field sidelobes above the F.699 envelope off axis |
| Satellite link at Es/N0 = 6 dB, fixed MODCOD | — | An ACM link runs with 1-2 dB of margin, so it fails at a much lower I/N (−5.9 dB for 1 dB of margin, derived) |
| No BCH outer code | BCH, t = 12 at rates 1/2 and 3/4 (EN 302 307-1 Table 5a) | — |
| Free space | Terrain at real sites | Free space is the floor; no model that gives less than free-space loss is used. ITU-R P.452 isn't used in this plan (its short-term terms give less loss than free space and it isn't meant for airborne terminals) |

# Analyses

Effort: S (under a day), M (a few days), L (weeks or outside help). Every threshold marked "proposed" is frozen in the pre-registration.

## A. The emitter (supporting)

| ID | Analysis | Method | Direction | Metric and threshold |
| --- | --- | --- | --- | --- |
| A1 (RT-08) | Activity factor by use, with a branch for continuous use | Packet rate × packet length, swept over HRP settings (BPRF and HPRF, payload 0-127 bytes, STS on and off) with `lrwpanHRPConfig`. Ground activity factors labeled as proxies | Either | Activity factor per use. Uses at or above 20% go to the continuous branch of B1-B3 |
| A2 | Highest measured EIRP of HRP modules | FCC equipment authorization test reports (public) for drone-relevant UWB modules | Either (small) | Highest value found replaces the limit only in a labeled sensitivity case |
| A3 | Drone-mounted antenna pattern | Antenna Toolbox monopole or patch on a ground plane (`patchMicrostrip`, `pattern`) | Either | Maximum gain toward the receiver per elevation |
| A4 (RT-10) | Channel 9 emissions across 7250-7750 MHz | 802.15.4 HRP transmit mask as a function of victim frequency (breakpoints at 0.65 and 0.8 × 499.2 MHz from 7987.2 MHz, so no attenuation above 7662.7 MHz) | Either | Attenuation per victim frequency. Credited only as a device condition, since 47 CFR 15.519 allows −41.3 dBm/MHz across 3.1-10.6 GHz |
| A5 (RT-14) | BCH outer code on the LDPC runs | Errors in the N_bch bits (32,400 or 48,600) after LDPC decoding ≤ 12 → frame decodes | Better (small) | Change in first failing I/N |

## B. Where drones are (core: B1-B3)

| ID | Analysis | Method | Direction | Metric and threshold |
| --- | --- | --- | --- | --- |
| B1 (RT-03, RT-07) | Time a drone population puts the fixed link above each criterion | Monte Carlo with paper 1's density chain and the exceedance volume from `fs_drone_approach_rev1`. Include hovering and tower-inspection drones as their own classes | Either | Time above each criterion (year and worst month) ÷ the apportioned allowance. Pass below 1 |
| B2 | Same for the FSS earth station, over the dish and elevation ranges in the table above | As B1 | Either | As B1 |
| B3 (RT-07) | Aggregate drones | Paper 1's aggregate Monte Carlo with the FS and FSS patterns, power sum in mW. Percentile per criterion: 80th (long-term), 99.995th (FSS short-term), 99.99955th (fixed link, ECC 251), 99.999955th (ECC 327). At least 10 samples beyond each: 2.2 million and 22 million iterations for the fixed-link tails | Either | Percentile I/N against the criterion at three frozen reference densities (proposed: paper 1 average hour, peak hour, and 10 times peak for growth) |
| B4 (RT-06) | FSS elevation from real latitudes | `elevation` from public orbital positions of X-band GEO satellites over CONUS sites | Either | 5th-percentile elevation feeds B2 and W |
| B5 (RT-06) | Terrain shielding at representative public sites | Free space plus knife-edge diffraction (ITU-R P.526) over a public DEM (3DEP or SRTM), never below free-space loss. No P.452 | Either | Per site only; never applied to the generic case |

## C. Receiver performance (core: C4)

| ID | Analysis | Method | Direction | Metric and threshold |
| --- | --- | --- | --- | --- |
| C1 (RT-11) | Errored seconds per year (rung 8) | P.530 fade distribution × drone occupancy from B1, ACM mode per second | Either | Added errored seconds ÷ F.1094 interference allotment of the F.1668 objective. Pass below 1 |
| C2 (RT-06) | Satellite downlink at realistic margins | DVB-S2 MODCOD table (EN 302 307-1 Table 13), margin swept 0.5-5 dB, with and without ACM; LDPC model from paper 2 | Either | First failing I/N per margin, compared with the I/N the drone produces in B2 |
| C3 (RT-15) | Near-field gain of the fixed-link dish | `reflectorParabolic` with physical optics; validate first against 40.1 dBi and the CommScope pattern envelope; then `EHfields` at 30-160 m on and off axis | Either | Applied to every case inside 160 m (80 m crossing, 89 m and 108 m distances) only if validation is within 1 dB |
| C4 | Peak criterion with the real waveform | I_P50/N_A50 in 50 MHz from the HRP generator (ECC Report 327 sec. 5.2.1.5, from ITU-R SM.2057) | Either | Threshold +5 dB, at the distances where paper 2 finds the long-term criterion exceeded |
| C5 | Radio's own FEC and frame size | Vendor request; until then, bracket with DVB-S2 LDPC short (16,200) and normal frames | Either | Spread between frame sizes is reported as uncertainty |

## D. Measurement (supporting)

| ID | Analysis | Method | Direction | Metric and threshold |
| --- | --- | --- | --- | --- |
| D1 (RT-09) | Laboratory injection | First write an FS/FSS annex to `its_test_plan_rev0.md` (which covers only channel 9 into EESS demodulators): channel 8 and 9 HRP signals into a PTP 820C-class radio and a WGS-certified DVB-S2 modem | Either | Metric frozen in the annex before testing (proposed: BER 10⁻⁶ threshold degradation and ACM step, matching the datasheet's sensitivity convention) |
| D2 | Recreate NTIA TR-06-437 with the HRP waveform | Model the measured C-band DTV thresholds with the HRP waveform | Either | HRP case against the report's worst UWB signal type |

## E. Precedent and conditions

| ID | Analysis | Method | Direction | Metric and threshold |
| --- | --- | --- | --- | --- |
| E1 | Interference record of UWB in 7-8.5 GHz | FCC and NTIA public records since 2002 | Weak | Reported as context; absence of complaints isn't evidence of no interference, and 15.521(a) has kept UWB off aircraft |
| E2 (RT-16) | Candidate conditions | Activity limit, channel 9 only (above 7662.7 MHz it gives no protection, A4), altitude ceiling, distance from listed sites, manufacturer geofencing or Remote ID-based enforcement (Remote ID itself is broadcast identification, 14 CFR Part 89) | — | Each condition is sized by the core analysis it fixes |

## F. Apportionment and baseline (core: F1) (RT-04)

| ID | Analysis | Method | Direction | Metric and threshold |
| --- | --- | --- | --- | --- |
| F1 | Share of the criterion given to drone UWB | Run B1-B3 and C1 at 0, 10, and 20 dB apportionment | Worse at 10 and 20 dB | The frozen case decides; the others are reported |
| F2 | Ground UWB baseline | Existing indoor and handheld UWB near fixed links and earth stations, as paper 1's Question 3 did for EESS | Either | Drone contribution compared with the baseline |

## W. Worse-case set (core) (RT-05)

Each row is a rerun of B1-B3 with one input at its severe end from the table above: 9 m FSS dish at 71 K; fixed-link noise −111.5 dBm/MHz; 48.6 dBi fixed-link dish; 5th-percentile FSS elevation; in-packet power +7.3 dB for the short-term criteria; several radios per drone; continuous activity; ACM satellite margin 1 dB (C2). Each row uses the same outcome rule.

## G. Drone displays: many drones in a small area (core when the scenario is in scope)

Large shows put 100 to several thousand drones in a volume a few hundred metres across. How much they add depends on how the swarm positions itself, more than on the drone count:

- **Outdoor shows today use RTK GNSS,** not UWB (Verge Aero documentation). They add no UWB emission unless a future system adopts UWB.
- **UWB swarms in time-difference-of-arrival (TDoA) mode:** fixed ground anchors transmit and the drones only listen (Bitcraze Loco Positioning System), so the swarm adds no airborne emission. The anchors are ground UWB (F2).
- **UWB swarms in two-way ranging:** drones transmit in time slots on a shared channel, so adding drones divides the airtime rather than adding power (Bitcraze). The cluster then acts like at most one continuously transmitting drone per UWB channel and network in use.
- **Uncoordinated transmitters:** N drones transmitting independently add 10·log10(N × activity) dB over one continuous drone.

Bounding arithmetic from paper 2's link (derived, centreline, free space):

| Case | Equivalent to | I/N reaches −20 dB | I/N reaches +19 dB |
| --- | --- | --- | --- |
| One drone continuous; 100 drones at 1% activity; one TDMA swarm on one channel | 0 dB over one continuous drone | 7.9 km | 89 m |
| 100 drones transmitting independently and continuously, all in the beam | +20 dB | 79 km, beyond the 76 km radio horizon for 122 m and 55 m antennas, so line-of-sight-limited | 890 m |

The beam is 52 m wide at 2 km, 209 m at 8 km, and 524 m at 20 km (1.5° beamwidth), so a whole show fits inside the beam only beyond several kilometres.

| ID | Analysis | Method | Direction | Metric and threshold |
| --- | --- | --- | --- | --- |
| G1 | Show cluster against the fixed link and FSS earth station | N = 100, 500, and 2,000 drones placed in a show volume (proposed 300 m × 300 m × 100 m, base 20 m) at distances and offsets around each receiver; power sum in mW with `fs_drone_approach_rev1`; four MAC cases above (none, TDoA, TDMA per channel, independent at activity a) | Either | Time above each criterion per year ÷ apportioned allowance, with show duration and shows per year near a site frozen in the pre-registration. Same outcome rule |
| G2 | Short-term criterion during one show | Peak cluster I/N over a show's duration (minutes) against the short-term allowances (142 s a year, ECC 251; 4.5×10⁻⁵%, ECC 327) | Worse | Pass only if one show can't use the whole short-term allowance at the frozen distances |
| G3 | Aggregate method cross-check | Compare G1's Monte Carlo with the ITU-R SM.1757 section 2.3 aggregation methods (integral, Monte Carlo, summation, airborne model) | Either | Agreement within 1 dB, or the difference explained |

How others treat many devices: ITU-R SM.1757 section 2.3 gives integral, Monte Carlo, and summation methods for aggregates of UWB devices, including an airborne aggregate model. ECC Report 64 sets aggregate interference objectives for fixed links in the 7 and 8 GHz bands, apportioned under ITU-R F.1094. ECC Report 327 models outdoor UWB by density (for example up to 400 devices per km² for fixed outdoor installations) and activity factor. Academic work on UAV swarms sharing 6 GHz with fixed links and FSS (SwarmShare, IEEE 2021) found no closed-form model for the swarm's aggregate interference and used Monte Carlo instead.

# Regulatory scenarios (P8)

Results are reported for each scenario the NPRM raises, because the verdict can differ:

- Today's rules: 47 CFR 15.521(a) prohibits UWB on aircraft, so the baseline is no drone UWB.
- The NPRM's drone question (paragraph 28: altitude, power, and duty-cycle limits).
- The NPRM's new low-power category (under 1% duty in 24 hours; installations up to 20 m, paragraphs 37-38).

# Uncertainty and sensitivity

- Monte Carlo intervals use enough iterations for the tails (B3).
- A sensitivity (tornado) chart ranks the inputs that move each core metric most. Inputs that can flip a verdict are listed in the verdict.
- Every verdict states its stratum (receiver, channel, scenario, density). No pooled verdict across receivers.

# Order of work

1. Draft and sign the pre-registration (criteria, apportionment, densities, thresholds).
2. S items: A1, A4, A5, B4, C2, C4.
3. Core runs: B1-B3, F1, the W set; then C1, C3, B5.
4. In parallel: the D1 annex and the request to NTIA ITS; vendor request for C5.
5. Verdicts, then E2 conditions and their reruns.

# Deliverables

- A verdict table per receiver, channel, and scenario, in the form above.
- A conditions memo only if a verdict is "interference possible, preventable"; a recommendation against drone UWB on a channel if a verdict is "interference likely."
- Reviews: a statistician on the Monte Carlo design, a federal operations planner on the stand-in receivers, and DoW engineers on the pre-registration before the runs, not only on the results.

# Data handling

Public and cleared sources only. If DoW offers its own receiver parameters or criteria, they're used only under DoW's handling rules and kept out of this public repository; the plan would then carry a public stand-in and a note that a nonpublic case was run.

DRAFT//PRE-DECISIONAL
