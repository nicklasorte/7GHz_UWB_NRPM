DRAFT//PRE-DECISIONAL

# Plan: UWB channels 8 and 9 drones against FSS earth stations and fixed point-to-point links

Plan Rev 0, December 2, 2026. Working paper to follow: `docs/working_paper_uwb_fs_fss_rev0.md`.

## Purpose

The Department of War (DoW) is concerned that drones carrying ultra-wideband (UWB) radios could interfere with two kinds of federal receivers:

- **Fixed-satellite service (FSS) earth stations** that receive in 7250-7750 MHz (space-to-Earth).
- **Fixed point-to-point (P-P) microwave links** in 7125-8500 MHz.

The first working paper (`working_paper_uwb_ch9_eess_rev1.md`) answered NASA's question for Earth exploration-satellite service (EESS) and meteorological-satellite (MetSat) earth stations. This plan applies the same method to the DoW receivers. It uses the same barbell structure: a worst case at one end, normal operating conditions at the other, and a bridge showing each step between them.

**Research question:** at what point does a drone, operating under normal conditions with a typical IEEE 802.15.4 HRP UWB radio on channel 8 or channel 9, cause interference above the ITU-R criteria to an FSS earth station receiver or a fixed P-P receiver?

**Scope:** UWB channels 8 and 9 only. Public and cleared sources only. No nonpublic federal system parameters, site locations, or link data.

## Why this case differs from the NASA case

The first paper's main finding was that geometry protects the EESS dish. A drone at 400 ft (121.92 m) can meet the boresight of a 5° pass only within 1.28 km, and the tracking beam sweeps past a hovering drone in about 8 seconds. Neither protection carries over in full:

| Feature | EESS tracking dish (paper 1) | FSS earth station (GSO) | Fixed P-P link |
| --- | --- | --- | --- |
| Beam pointing | Moves with the satellite | Fixed | Fixed, near horizontal |
| Can a drone stay in the main beam? | No: the beam passes in about 8 s | Yes, if it can reach the beam | Yes |
| Where the main beam meets the drone band (0-121.92 m) | Within 1.28 km for a 5° pass | Within about 0.64 km at 10° elevation and 0.11 km at 45° (derived) | Along the whole link: FS antennas sit at about 15-110 m, inside the drone band |
| Time the receiver is exposed | Only during passes (about 6% of the time) | All the time | All the time |
| Long-term criterion protected by duty cycle alone? | Yes, for one drone | Yes, for one drone (criterion allows 20% of the time) | Yes, for one drone (criterion allows 20% of the time) |

**The plan's working hypothesis:** for fixed links, the drone's distance from the receiver is not limited by geometry, so the answer depends on duty cycle, the short-term criterion, and how much drone traffic crosses the link's main beam. The analysis tests this hypothesis; it doesn't assume it.

## Frequencies in scope

IEEE 802.15.4 HRP channels have a 499.2 MHz bandwidth:

- **Channel 8:** center 7488.0 MHz, 7238.4-7737.6 MHz. [CONFIRM: IEEE Std 802.15.4-2020 HRP channel table.]
- **Channel 9:** center 7987.2 MHz, 7737.6-8236.8 MHz (paper 1, verified).

| Band (MHz) | Channel 8 overlap | Channel 9 overlap | Victim in this plan |
| --- | --- | --- | --- |
| 7125-7250 | 7238.4-7250 (11.6 MHz) | Skirt only | Fixed P-P |
| 7250-7750, FSS (space-to-Earth) | 7250-7737.6 (487.6 MHz), full in-channel power | 7737.6-7750 (12.4 MHz) in channel; the rest of the band sees the channel 9 skirt | FSS earth station; fixed P-P |
| 7750-7900 | Skirt only | 150 MHz | Fixed P-P (MetSat earth stations were covered in paper 1) |
| 7900-8025, FSS (Earth-to-space) | Skirt only | 125 MHz | Fixed P-P; FSS space station (bounding check only) |
| 8025-8236.8 | None | 211.8 MHz | Fixed P-P (EESS earth stations were covered in paper 1) |

[CONFIRM each row against the U.S. Table of Frequency Allocations, NTIA Manual Chapter 4. Paper 1 left the 7550-7750 MHz row marked [CONFIRM].]

**Channel 8 is the main FSS earth station case.** It puts full in-channel UWB power across almost the whole 7250-7750 MHz downlink band. Channel 9 reaches that band only through 12.4 MHz in channel and its skirt.

## ITU-R parameters

### FSS earth stations (7250-7750 MHz, space-to-Earth)

| Parameter | Value or range | Source |
| --- | --- | --- |
| Antenna pattern, single entry | 32 − 25 log φ dBi from φmin to 48°, −10 dBi beyond | ITU-R S.465-6 |
| Antenna pattern, design objective (sensitivity) | 29 − 25 log φ dBi | ITU-R S.580-6 |
| Dish diameter | 1.2, 1.8, 3, 4.5, 6, and 9 m | ECC Report 327, Table 37 (from ECC Report 278) |
| Gain at 7575 MHz | 31.5 dBi (1.2 m) to 49.2 dBi (9 m) | ECC Report 327, Table 37 |
| System noise temperature | 71 K (6 m and 9 m), 120 K (1.2 m), 150 K (1.8-4.5 m) | ECC Report 327, Table 37 |
| Insertion loss, antenna to receiver | 2 dB | ECC Report 327, sections 5.3.1.1 and 5.3.2.2 |
| Antenna height | 5.5 m (rural), 25 m (urban rooftop) | ECC Report 327, Table 38 |
| Elevation toward the geostationary satellite | Set by site latitude and orbital slot; this plan sweeps 10°-60° | Geometry; the plan uses no actual site or slot |
| Exclusion zone around the dish | 10 times the dish diameter | ECC Report 327, section 5.3.1.1 |

U.S. military X-band terminals aren't described in any ITU-R Recommendation. A public terminal standard might narrow the dish and noise ranges. [CONFIRM: whether MIL-STD-188-164 is public and cleared for this use. Until then, the ITU and ECC ranges above stand in.]

### Fixed P-P receivers (7110-7900 MHz and 7725-8500 MHz)

| Parameter | Value or range | Source |
| --- | --- | --- |
| Channel plans | ITU-R F.385 (7110-7900 MHz) and ITU-R F.386 (7725-8500 MHz) | ITU-R F.758-8, Table 9 |
| Channel spacing (receiver noise bandwidth) | 3.5-80 MHz (F.385); 1.25-80 MHz (F.386) | ITU-R F.758-8, Table 9 |
| Antenna gain | 12-48.6 dBi | ITU-R F.758-8, Table 9 |
| Feeder and multiplexer loss | 0-3 dB | ITU-R F.758-8, Table 9 |
| Receiver noise figure | 2.5-6 dB (up to 8 dB for some 7725-8500 MHz systems) | ITU-R F.758-8, Table 9 |
| Receiver noise power density | −141.5 to −138.0 dBW/MHz | ITU-R F.758-8, Table 9 |
| Antenna pattern, single entry | Peak envelope | ITU-R F.699-8 |
| Antenna pattern, aggregate | Average pattern | ITU-R F.1245-3 |
| Antenna height | 15-110 m, mode 55 m | ECC Report 327, Tables 8 and 9 (6 GHz data, used as a stand-in) |
| Link length | 10-80 km, mode 40 km | ECC Report 327, section 4.1.4 (CEPT data) |

Federal link counts, locations, and heights in 7125-8500 MHz are in the Government Master File, which isn't public. The plan uses the ITU ranges and synthetic links. A public band report could replace them later.

### FSS space station (7900-8025 MHz, Earth-to-space): bounding check only

ECC Reports 64 and 170 found interference into FSS satellite receivers negligible, so ECC Report 327 studied only the downlink. This plan runs one bounding check: all CONUS drones in aggregate into a geostationary satellite receiver, using ITU-R S.672 for the satellite antenna pattern. [CONFIRM: a public satellite G/T value; without one, the result will be reported as the G/T at which the criterion is just met.]

## Protection criteria

| Victim | Long term | Short term | Peak | Source |
| --- | --- | --- | --- | --- |
| FSS earth station | I/N = −20 dB (1% of clear-sky noise), not exceeded more than 20% of the time | I/N = −1.33 dB, not exceeded more than 0.005% of the time | I_peak/N ≤ +5 dB in 50 MHz | ITU-R S.1432-1 recommends 4, which allots 1% to "all other sources" (recommends 2 names unlicensed devices); ECC Report 327, sections 5.3.1.1 and 5.3.2.2 and Table 38 |
| Fixed P-P | I/N = −20 dB, not exceeded more than 20% of the time | I/N = +19 dB, not exceeded more than 0.00045% of the time (errored seconds) | I_peak/N ≤ +5 dB in 50 MHz | ITU-R F.758-8, Table 4 (−20 dB for UWB compatibility in 3-8.5 GHz, citing ITU-R SM.1757); ECC Report 251, section 2.1.1, from ITU-R SF.1650; ECC Report 64, Annex 1 |
| FSS space station | ΔT/T = 1% (I/N = −20 dB) | None | None | ITU-R S.1432-1 |

Three notes on the criteria:

- **The FSS short-term value is ECC's choice, not an ITU-R Recommendation.** S.1432 covers time-invariant interference only. The paper will report the short-term result against ECC's value and say so. [CONFIRM: whether DoW uses its own short-term criterion.]
- **The FS short-term value comes from a different scenario.** SF.1650 was written for ship earth stations at 5925-6425 MHz. ECC Report 251 applied it to aircraft UWB, which is the closest precedent for drones.
- **ITU-R F.758-8, Table 4, also allows −10 dB** for co-primary sharing above 3 GHz. UWB isn't co-primary, so −20 dB is the base case and −10 dB is a sensitivity case only.

## What others have done

| Study | What it did | Result relevant here |
| --- | --- | --- |
| ECC Report 251 (2016) | UWB aboard aircraft against FS links near airports and EESS earth stations, 6-8.5 GHz | Closest precedent. With two devices, 10 dB fuselage loss, and 45 dBi FS gain, the protection distance is 0.153 km for an aircraft in motion (short-term criterion) and 13.6 km for a stationary aircraft (long-term criterion). An interference event lasts about 1.7 s at 200 km/h. The report concluded that aircraft in motion cause no FS problem; stationary aircraft and helicopters were the open cases. |
| ECC Report 327 (2021) | Ground UWB against FS, FSS, EESS, and others, 6-8.5 GHz; MCL and SEAMCAT Monte Carlo | FS outdoor, main lobe, line of sight: 11,226 m (MCL). Monte Carlo: long-term threshold exceeded 1.7% of the time against a 20% limit. FSS line of sight: 25,386 m, falling to 156 m with vertical geometry and 34 m outside the main beam. FSS Monte Carlo: both criteria met in every scenario. |
| ECC Report 64 (2005) | First CEPT study of generic UWB below 10.6 GHz | Set the FS criteria still in use: I/N = −20 dB (RMS in 1 MHz) and I_peak/N = +5 dB (in 50 MHz). Annex 11 covers FSS. |
| ECC Report 175 | UWB aboard aircraft, 3.1-4.8 GHz and 6-8.5 GHz | Used the FS long-term criterion only; ECC Report 251 added the short-term case. [CONFIRM: FS results, not yet read.] |
| ITU-R SM.1757 and Report SM.2057 | ITU-R summary of UWB impact on each service | Source of the −20 dB FS value in F.758-8, Table 4. [CONFIRM: FS and FSS sections, not yet read.] |
| FiRa Consortium simulation report (2025) | Reran the ECC Report 327 workspaces for U.S. channel 9 and added 8.5-10.6 GHz | Found compatibility with both FS and FSS earth station receivers. |
| NTIA SP 01-43 (2001) | Single-device UWB against federal systems, including a 4 GHz FSS earth station | For an earth station at 5° and 20° elevation, I/N = −10 dB, and UWB at 2 m height, separations were 200-630 m. NTIA warned that UWB higher above the ground near low-elevation earth stations might need limits on power, operating time, or density. That is the drone case. |
| INL and ORNL SPARC testing (2024) | Measured Wi-Fi (not UWB) interference into a 7-8 GHz P-P link | Under the tested scenarios, interference made the link unusable for grid operations even when the Wi-Fi signal at the receiver was about 100 times weaker than the link's own signal. It argues for measured as well as simulated checks. It isn't a UWB result. |

**Gap in the literature:** no study found treats drone-borne UWB against fixed P-P links or FSS earth stations. ECC Report 251 comes closest, but its aircraft fly fixed approach paths at about 200 km/h with fuselage loss. A drone can hover, has no fuselage, and can fly anywhere below 400 ft.

## First-cut numbers (derived, to be replaced by the model)

These numbers come from free-space loss, the regulatory average limit of −41.3 dBm/MHz in channel, and the criteria above. They set expectations; they aren't findings.

| Case | Gain | Long-term distance (one drone, continuous) | Short-term distance |
| --- | --- | --- | --- |
| FS P-P, 8 GHz, N = −109 dBm/MHz | 38 dBi | 5.8 km | 64 m |
| FS P-P | 45 dBi | 12.9 km (ECC Report 251 gives 13.6 km at 6.77 GHz with a 6 dB blocking factor) | 144 m (ECC Report 251: 153 m) |
| FS P-P | 48.6 dBi | 19.5 km | 218 m |
| FSS earth station, 1.2 m dish, 7.5 GHz, 3 dB polarization loss | 37.6 dBi | 11.4 km | Not computed |
| FSS earth station, 2.4 m dish | 43.6 dBi | 20.5 km | Not computed |

For the FSS earth station, those distances are reachable only where the beam is below 400 ft: within about 635 m at 10° elevation, 307 m at 20°, and 112 m at 45° (4/3-Earth geometry, dish at 10 m). For the FS link, the full distance is reachable, because the beam runs horizontally at drone height.

## Method

The method keeps paper 1's structure so the two papers read as a set.

1. **Bookend A, the worst case.** One drone at the regulatory limit, hovering in the victim's main beam, transmitting continuously. This is hypothetical: it gives the largest interference and the largest distance.
2. **Bookend B, normal conditions.** The measured AirTag EIRP (−41.84 dBm/MHz), a 1% duty cycle (the NPRM's proposed limit), drone density from FAA flight hours and Census population, and every drone carrying UWB.
3. **Threshold distance by off-axis angle.** For each victim, the distance inside which one drone exceeds each criterion while it transmits, from 0° to 90° off boresight.
4. **Time to use up the short-term allowance.** The allowance divided by the duty cycle, plus the time a drone must spend inside the short-term distance:
   - FSS earth station: 0.005% of a year is about 26 minutes.
   - FS P-P: 0.00045% of a year is about 142 seconds.
5. **Crossing statistics for the FS link.** The fixed link is a long, thin target. The analysis computes the rate at which random drone traffic crosses the short-term volume around the link's main beam. It uses the crossing-budget relation from paper 1: exceedance time = ρ × u × A × T, which doesn't depend on drone speed.
6. **Aggregate Monte Carlo.** Drones placed at random around the victim using the FAA-derived density, with fixed victim pointing and the average patterns (S.465 for FSS, F.1245 for FS). Output: CCDFs of I/N at the 20% and short-term time percentages, with 95% intervals.
7. **The bridge.** A waterfall from Bookend A to Bookend B, then the two policy decisions measured from Bookend B: the −10 dB co-primary FS criterion, and whether FSS uses ECC's short-term criterion.
8. **Peak check.** In-packet peak power against I_peak/N = +5 dB in 50 MHz, reusing paper 1's pulse regimes. FS receivers up to 80 MHz wide approach the HRP mean pulse repetition frequency (62.4 MHz at BPRF), so the noise-like assumption needs checking there.

**Propagation:**

- Drone to victim: ITU-R P.528-5 (the validated port in `nicklasorte/itu_p528`), as in paper 1.
- Short ranges: free space when the slant range is below 1 km.
- Ground devices (baseline only): ITU-R P.452 with P.2108 clutter.

The FS geometry puts both terminals at similar heights. P.528 requires that the lower terminal be at least 1.5 m above ground; the table builder already orders terminals low and high (`matlab/p528_loss_table_rev1.m`, lines 51-53).

## MATLAB implementation

All new code is MATLAB R2025b. Each file gets a `_rev1` suffix, `arguments` blocks, error identifiers, and a cited source or TODO for every constant. Seeded `RandStream` substreams are used inside `parfor`.

### Built-ins verified in the live session (December 2, 2026)

| Step | Built-in | Toolbox |
| --- | --- | --- |
| Free-space loss | `fspl` | Shared channel (Communications, Phased Array) |
| Geometry, victim to drone | `geodetic2aer`, `aer2geodetic`, `wgs84Ellipsoid`, `reckon`, `distance` | Mapping, shared geodesy |
| Satellite elevation (GSO bound) | `satelliteScenario` | Satellite Communications |
| Gaseous absorption (check only) | `gaspl` | Shared channel |
| Interpolation of loss tables | `griddedInterpolant` | Base |
| Random draws | `RandStream` (mrg32k3a substreams), `poissrnd`, `unifrnd` | Base, Statistics |
| CCDFs and intervals | `ecdf`, `prctile` | Statistics, base |
| Root finding (threshold distance) | `fzero` | Base |

No built-in implements ITU-R S.465, S.580, F.699, or F.1245. `phased.CustomAntennaElement` can hold a pattern but doesn't compute one. These four patterns stay as custom functions, each with a one-line note naming the built-ins it considered.

### Assumptions about existing code, checked

| Assumption | Where it holds |
| --- | --- |
| `uwb_power_in_band_rev1` takes the channel center and chip rate from the `uwb` struct, so channel 8 needs only new parameter values | `matlab/uwb_power_in_band_rev1.m`, lines 18-21 |
| `device_interference_rev1` hard-wires the EESS earth station pattern (`es_gain_rev1`), so FS and FSS need a new revision | `matlab/device_interference_rev1.m`, line 48 |
| `device_interference_rev1` has 10 callers, so it stays unchanged | Repository search, December 2, 2026 |
| The geometry in `device_interference_rev1` already accepts any pointing elevation and azimuth, so it works for fixed pointing near 0° | `matlab/device_interference_rev1.m`, lines 37-47 |
| `aggregate_drone_mc_rev4` draws pointing from tracking samples in pass statistics, so fixed victims need a new function | `matlab/aggregate_drone_mc_rev4.m`, lines 72-77 |
| `f699_gain_rev1` implements F.699-5 for D/λ ≤ 100 only; FS dishes at 8 GHz with 48.6 dBi gain have D/λ near 100, so F.699-8 with both branches is needed | `matlab/f699_gain_rev1.m`, lines 1-20 |
| `p528_loss_table_rev1` orders terminals low and high, so FS victims above the drone work as they are | `matlab/p528_loss_table_rev1.m`, lines 51-53 |

### New files

| File | What it does |
| --- | --- |
| `matlab/uwb_fs_fss_params_rev1.m` | Inputs for channels 8 and 9, FS, FSS, and the criteria, each with its source |
| `matlab/s465_gain_rev1.m` | ITU-R S.465-6 earth station pattern |
| `matlab/s580_gain_rev1.m` | ITU-R S.580-6 design-objective pattern |
| `matlab/f699_gain_rev2.m` | ITU-R F.699-8, both D/λ branches |
| `matlab/f1245_gain_rev1.m` | ITU-R F.1245-3 average pattern for aggregate runs |
| `matlab/device_interference_rev2.m` | Rev 1 geometry with the gain passed in as a function handle (called with `feval`, so it runs inside `parfor`) |
| `matlab/fs_link_crossing_rev1.m` | Short-term volume around an FS main beam, and the crossing rate of random drone traffic |
| `matlab/aggregate_fixed_victim_mc_rev1.m` | Aggregate Monte Carlo for a victim with fixed pointing; `parallel_flag` support |
| `matlab/threshold_distance_fixed_rev1.m` | Threshold distance by off-axis angle for FS and FSS |
| `matlab/gso_uplink_bound_rev1.m` | CONUS aggregate into a geostationary FSS receiver |
| `matlab/example_dow_fs_fss_rev1.m` | Entry point: runs every step and writes `docs/dow_results/` |
| `matlab/tests/test_fs_fss_rev1.m` | Tests, committed and run before the code exists |

### Tests (written first; each expected value worked by hand beside its assertion)

- **Patterns:** S.465-6 gives 32 − 25 log10(10) = 7 dBi at 10° and −10 dBi at 60°. F.699-8 and F.1245-3 match hand values at 1°, 10°, and 100°. Each pattern is no higher than Gmax and falls with angle where the Recommendation says it does.
- **Channel power:** channel 8 power in a 10 MHz bandwidth at 7500 MHz equals −41.3 + 10 = −31.3 dBm. Channel 9 power at 7500 MHz comes from the skirt (−18 dBr) only.
- **ECC Report 251 replica:** with that report's inputs, the FS protection distance comes out at 0.153 km (in motion) and 13.627 km (stationary), within 1%.
- **ECC Report 327 replica:** with that report's FSS inputs (1.2 m dish, 10° uptilt, 20 m height difference), the separation with vertical geometry is 156 m.
- **Monte Carlo:** `parallel_flag` = 1 on a pool gives the same result as `parallel_flag` = 0 for the same seed. A partial cache is handled.
- **Coverage:** no drone sample is silently dropped by a distance or height cut. The count kept plus the count cut equals the count drawn.

## Workflow graph and checks

```
params ─┬─> patterns ──┐
        ├─> channel PSD ├─> single drone (A, threshold distance) ─┐
        └─> P.528 table ┘                                        ├─> bridge ─> figures ─> paper ─> review ─> gate
density (FAA, reused) ──> aggregate MC (B) ──────────────────────┘
crossing model ──────────> time to allowance ────────────────────┘
```

Patterns, channel power, and the P.528 tables are independent, so they run in parallel. Everything deterministic (dB arithmetic, ranking, the bridge) is code.

| Node | Output | Pass condition |
| --- | --- | --- |
| Parameters | `uwb_fs_fss_params_rev1.m` | Every numeric constant has a source or a TODO; a script check counts zero uncited constants |
| Patterns | Four pattern functions | Tests pass; `check_matlab_code` returns no messages |
| Channel power | Power in band for channels 8 and 9 | Matches the hand values in the tests |
| Replicas | ECC Report 251 and ECC Report 327 cases | Within 1% of the published distances before any new run |
| Single drone | Threshold-distance tables, `docs/dow_results/threshold_*.csv` | Distances fall with off-axis angle; the boresight value matches the first-cut table within the P.528-versus-free-space difference, which is reported |
| Crossing and time | `crossing_*.csv`, `hours_to_allowance_*.csv` | The crossing budget doesn't change when drone speed is doubled (an identity, labeled as one) |
| Aggregate | `aggregate_*.csv` with 95% intervals | A smoke run of the exact configuration finishes first; serial and parallel results agree; coverage check passes |
| Bridge | `bridge_*.csv` | Steps sum to the difference between the bookends (an identity, labeled as one) |
| Paper | `working_paper_uwb_fs_fss_rev0.md` and `.docx` | Every number is read from the result files by a script; every claim has a source; every [CONFIRM] is listed |
| Review | Red-team report | A separate agent checks claims against sources and stratum; every finding is fixed or listed |

**Stop condition:** all checks pass, or a check fails three times. In that case, the run stops and the failure is reported. **Human gate:** one, before the paper is finalized or shared outside NTIA.

## Deliverables

1. `docs/working_paper_uwb_fs_fss_rev0.md` and `.docx`, in the structure of paper 1, Rev 1.1.
2. `docs/dow_results/`: all result CSV files and the run log.
3. Figures, in the same NTIA style as paper 1:
   - The barbell for each victim.
   - A side view of an FS link with the drone band and the short-term volume.
   - A plan view of the FSS earth station exceedance region.
   - Threshold distance by angle.
   - Hours to use up the allowance.
   - The bridge.
4. A numbers ledger that ties every headline number to a result file.

## Open items

- [CONFIRM] IEEE 802.15.4-2020 channel 8 center frequency and transmit mask breakpoints. Paper 1 already carries a TODO on the mask.
- [CONFIRM] U.S. allocation rows for 7125-8500 MHz, NTIA Manual Chapter 4.
- [CONFIRM] whether MIL-STD-188-164 X-band terminal parameters are public and cleared for this use.
- [CONFIRM] whether DoW has its own short-term criterion for FSS earth stations.
- [CONFIRM] ECC Report 175 FS results and ITU-R SM.1757 and SM.2057 FS and FSS sections (not yet read).
- [CONFIRM] a public geostationary satellite G/T for the uplink bound.
- Data gap: federal FS link locations, heights, and gains aren't public. The model uses ITU ranges and synthetic links.
- Data gap: no public drone UWB transmit duty cycle. The plan carries over paper 1's citation table (0.006%-5%, NPRM 1%).

## From I/N to link performance: the analysis ladder (added December 2, 2026)

I/N criteria (−20 dB here; −6 dB or −10 dB in other federal studies) assume interference that behaves like added Gaussian noise. HRP UWB is pulsed, so each rung below tests that assumption one step closer to what the link actually delivers. Rungs 1-7 are built; rungs 8-10 are planned.

| Rung | Method | Metric | Needs | Status |
| --- | --- | --- | --- | --- |
| 1 | I/N against the ITU-R criterion | I/N (dB), threshold distance | Victim noise, gain, criterion | Built (`fixed_victim_interference_rev1`, Figures 1-2) |
| 2 | Threshold degradation | Fade margin lost, 10 log10(1 + I/N) | Rung 1 | Built |
| 3 | SINR against a fixed modulation | Margin to the receiver threshold | Wanted-link budget, radio thresholds | Built (`acm_link_budget.csv`) |
| 4 | Adaptive coding and modulation | Mode and throughput against time per crossing, and against fade depth | Per-mode power, threshold, and throughput (Cambium PTP 820C NTIA datasheet) | Built (`acm_select_rev1`, `viz13_fs_acm_rev1`) |
| 5 | Is the UWB signal noise-like in the victim receiver? | APD, 99.99% peak-to-average ratio, share of symbols hit, hit run lengths, against Gaussian noise | IEEE 802.15.4z HRP waveform (`lrwpanWaveformGenerator`), victim receive filter | Built (`uwb_hrp_fs_rx_rev1`) |
| 6 | Uncoded symbol errors with the real waveform | SER and the noise-equivalent I/N (penalty over Gaussian) | Rung 5 waveform, victim modulation | Built (`pulsed_vs_gaussian_ser_rev1`) |
| 7 | Coded performance (forward error correction) | Pre- and post-FEC BER, pulsed against Gaussian | FEC chain; recreate NTIA TR-02-393 first | Built for the DVB-S chain (`fec_pulsed_dvbs_rev1`); DVB-S2 LDPC planned |
| 8 | Availability and error performance | Added unavailability and errored seconds (ITU-R F.1668 objectives), from fade statistics (ITU-R P.530) and drone occupancy of the beam | Geoclimatic factor for a site (P.530), occupancy from the crossing model | Planned |
| 9 | Aggregate traffic | Distribution of throughput loss from many drones over a year | FAA density chain (paper 1), rungs 4 and 8 | Planned |
| 10 | Hardware measurement | Measured BER, errored seconds, and ACM steps with an 802.15.4z signal injected into a real fixed-link radio and an FSS modem | Laboratory, radios, vector signal generator (the NTIA ITS method of TR-05-419 and TR-06-437) | Recommended |

### Research on pulsed interference, forward error correction, and the FSS downlink

| Source | What it did | Bearing on this plan |
| --- | --- | --- |
| NTIA TR-02-393, Sanders (2002) | Injected co-channel pulses into an operational 4 GHz digital earth station (QPSK, about 20 Msps, Viterbi, Reed-Solomon, interleaving) | Low duty cycle pulses are tolerated far above the carrier; failure when more than about 5% of symbols are hit continuously. Recreated in rung 7. |
| NTIA TR-05-419 and TR-06-437, Cotton et al. (2005-2006) | Measured C-band satellite DTV receivers against dithered-pulse, direct-sequence, and multiband OFDM UWB | Some UWB signals act like Gaussian noise, some are more harmful; burst duration, burst interval, on-time, and peak-to-average ratio predict which. Caution for narrower receivers. |
| NTIA TR-03-402 (2003) | UWB into public safety P25 and analog radios | Average UWB power in the receiver bandwidth predicted interference; signal type mattered little. |
| JRC EUR 24833, Fuehrer et al. (2011) | Pulsed UWB short-range radar against a generated 28 MHz single-carrier QAM link at 26 GHz | No measurable impact at I/N −20 dB; at equal mean power, longer pulse intervals (higher peaks) hurt more. |
| ECC Report 327, sec. 5.2.1.5 and Annex 3 | Peak power criterion for FS, I_P50/N_A50 ≤ +5 dB, from Report ITU-R SM.2057 | ITU-R found both the mean (I/N) and the peak criteria needed to protect FS. The paper checks both. |
| Chiani and Giorgetti, Proc. IEEE 97(2), 2009 | Theory of UWB-narrowband coexistence | The pulse rate against the victim bandwidth decides whether UWB looks like noise or like pulses. |
| ECC Report 94 (2006); ITU-R SM.2022 | Measured low duty cycle UWB against a WiMAX link's services; BER of fixed links under interference against noise | Service-level measurement method; interference-limited planning. |
| LDPC decoding in impulsive noise (Savard et al., 2018-2019; PLOS One 2021) | Belief-propagation decoders fed Gaussian log-likelihoods degrade under impulsive interference; blanking or adapted log-likelihoods recover it | Bears on DVB-S2 FSS modems and LDPC fixed-link radios. |

[CONFIRM] Which modem and FEC the DoW X-band earth stations use (for example DVB-S2 or MIL-STD-188-165B); the plan assumes a public DVB-S2-like LDPC chain until told otherwise.

## Citations to the ECC reports

The working paper carries these as footnotes; the code that reproduces them is `matlab/ecc/`.

- **ECC Report 251 (April 29, 2016).** FS criteria: section 2.1.1 (I/N −20 dB for 20% of the time; I/N +19 dB for 0.00045% of the time, from ITU-R SF.1650). Event duration: section 2.1.2, Table 1 (1.7 s at 200 km/h). Inputs: section 2.1.5, Table 2 (6.77 GHz, N −109 dBm/MHz, G 45 dBi, two devices, 10 dB aircraft screening, 6 dB blocking). Distances: section 2.1.5.1 (0.153 km in motion, 13.627 km stationary). https://docdb.cept.org/download/1267
- **ECC Report 327 (October 1, 2021).** FS criteria: section 4.1.2 (I/N −20 dB for 20%; +19 dB for 4.5 × 10⁻⁵ %). FS parameters: Tables 8 and 9 (heights 15-110 m, mode 55 m). Link lengths: section 4.1.4. Propagation: section 5.2.1.2 (P.452 at 20% time, P.2108, P.2109). MCL inputs and results: Tables 13 and 14 (pages 42-44; LoS 11,226 m). FSS parameters: section 5.3.1.1 and Table 37 (dish 1.2-9 m, 71-150 K, 10° uptilt, 25 m, 2 dB loss, 7575 MHz). FSS results: Figures 42 and 43 (page 72; 156 m with vertical geometry, 25,386 m LoS for 9 m). FSS Monte Carlo inputs: Table 38 (S.465-6 pattern; short-term I/N −1.33 dB for 0.005%). https://docdb.cept.org/download/3511
- **ECC Report 64 (2005).** FS criteria: Annex 1 (I/N −20 dB RMS in 1 MHz; I_peak/N +5 dB in 50 MHz). https://docdb.cept.org/download/359

## Sources

- ECC Report 251, "The impact of UWB applications on board aircraft in the band 6-8.5 GHz on FS links used around airports and on EESS earth stations" (April 2016). https://docdb.cept.org/download/1267
- ECC Report 327, "Technical studies for the update of the UWB regulatory framework in the band 6.0 GHz to 8.5 GHz" (October 2021). https://docdb.cept.org/download/3511
- ECC Report 64, "The protection requirements of radiocommunications systems below 10.6 GHz from generic UWB applications" (2005). https://docdb.cept.org/download/359
- Recommendation ITU-R F.758-8 (02/2025). https://www.itu.int/rec/R-REC-F.758/en
- Recommendation ITU-R S.1432-1 (04/2006). https://www.itu.int/rec/R-REC-S.1432/en
- Recommendation ITU-R SM.1757-0 (05/2006). https://www.itu.int/rec/R-REC-SM.1757/en
- Recommendations ITU-R S.465-6, S.580-6, F.699-8, F.1245-3, SF.1650, S.672, P.528-5, P.452, P.2108 (to be cited by edition in the paper).
- Report ITU-R SA.2275 (2013), FS characteristics in 7-8 GHz. https://www.itu.int/pub/R-REP-SA.2275
- FiRa Consortium, Ultra-Wideband Simulation Report (2025). https://www.firaconsortium.org/sites/default/files/2025-11/FiRa%20Ultra-Wideband%20Simulation%20Report.pdf
- NTIA Special Publication 01-43, "Assessment of Compatibility Between Ultrawideband Devices and Selected Federal Systems" (2001). https://www.ntia.doc.gov/files/ntia/publications/uwb.pdf
- Idaho National Laboratory, "7-8 GHz Point-to-Point Testing: Summary" (October 2024). https://securecomms.ornl.gov/wp-content/uploads/2024/11/SPARC-7-8ghz-interference-testing-summary.pdf

DRAFT//PRE-DECISIONAL
