---
title: "UWB Channels 8 and 9 Drones, FSS Earth Stations, and Fixed Point-to-Point Links"
subtitle: "Working Paper, Rev 0 — DRAFT//PRE-DECISIONAL"
date: "December 2, 2026"
---

DRAFT//PRE-DECISIONAL

12-02-2026. Receivers: a fixed point-to-point (P-P) link and a fixed-satellite service (FSS) earth station. Interferer: one drone carrying an IEEE 802.15.4 HRP ultra-wideband (UWB) radio on channel 8 (7238.4-7737.6 MHz) or channel 9 (7737.6-8236.8 MHz).

This paper answers the Department of War (DoW) concerns about interference to FSS earth station receivers and to fixed P-P links. It follows the first working paper on NASA EESS receivers (`working_paper_uwb_ch9_eess_rev1.md`) and the plan in `plan_dow_fss_fs_rev0.md`.

**Result:**

- **Fixed link:** one drone flying in the link's main beam, transmitting at the regulatory limit, exceeds the long-term criterion out to 7.9 km. From 3.6 to 5.4 km out, the beam fills the whole band in which drones fly, so altitude limits don't keep a drone out of it. A drone crossing the beam at 15 mph is above the long-term criterion for 11-22 seconds per crossing. It exceeds the short-term criterion only within about 89 m of the receiver, and then for 0.15 seconds per crossing.
- **FSS earth station:** the long-term free-space distance on boresight is 3.4 km. But at 400 ft, a drone meets the beam of a dish pointed at 10° only 550 m out, and it crosses that beam in about 21 seconds. Below 400 ft, the dish's side lobes reach 1.0 km.
- **What the link actually loses (adaptive modulation).** With a public federal-band radio (Cambium PTP 820C NTIA), a drone 80 m out in the beam drops the link one modulation step, from 260 to 238 Mbit/s, for 0.35 seconds in clear sky. During a 30 dB fade it drops to QPSK for 2.55 seconds, without losing the link. A drone 2 km out matters only if a fade happens to sit within 0.6 dB of a modulation step.
- **A drone flying toward the link.** On the beam centreline, a drone meets the long-term criterion 7.9 km out, but the radio first loses throughput only 108 m out in clear sky (1.3 km in a 30 dB fade). Across the link, the drone is above the criterion only within about 54 m of the path.
- **UWB pulses inside these receivers.** A real IEEE 802.15.4z packet is spikier than noise inside a 25-30 MHz receiver, but its hard hits are short (at most 3 symbols). Uncoded, it acts like noise 0.6-0.9 dB stronger. After FEC, including the DVB-S2 LDPC code used by current FSS modems, it acts like noise of equal power. LDPC receivers do need blanking against rare, strong pulses, which HRP doesn't produce at these bandwidths. The I/N criterion is close to the right yardstick for these receivers.
- **Drone displays.** Today's outdoor shows use satellite positioning and emit no UWB. A UWB swarm that only listens adds nothing. A swarm taking turns on one channel acts like one drone transmitting continuously. Only 100 drones transmitting independently and continuously add 20 dB, and a whole display fits in the fixed link's beam only several kilometers out.
- **Ground devices legal today.** Phones and indoor devices, with ITM over flat terrain and P.2108 clutter, stay below the long-term criterion at the fixed link and reach it at the FSS earth station only if devices within 250 m get no clutter loss. Holding the 0.25 km clutter loss puts every case at least 7.2 dB below. All short-term criteria are met.
- **Time, not distance, is what protects either receiver.** The long-term criteria allow interference for 20% of the time. A drone that transmits less than 20% of the time can't exceed them on its own, at any distance. Every cited study in this band assumes average activity of 5% or less.

These are threshold distances against ITU-R sharing criteria for one drone. They aren't a finding of harmful interference as defined in 47 CFR 2.1.

![Figure 1: A drone crossing the main beam of a generic fixed P-P link: side view, plan view, and I/N against time for each crossing.](figures/viz/viz11_fs_crossing.png){width=6.3in}

![Figure 2: A drone crossing the main beam of an FSS earth station (the ECC Report 327, Figure 42 receiver).](figures/viz/viz12_fss_crossing.png){width=6.3in}

# Inputs

## UWB device and drone

| Parameter | Value | Source |
| --- | --- | --- |
| Channel 8 | Center 7488.0 MHz, 499.2 MHz wide (7238.4-7737.6 MHz) | IEEE 802.15.4 HRP [CONFIRM: IEEE Std 802.15.4-2020 channel table] |
| Channel 9 | Center 7987.2 MHz, 499.2 MHz wide (7737.6-8236.8 MHz) | IEEE 802.15.4 HRP (paper 1) |
| Average EIRP | −41.3 dBm/MHz | 47 CFR 15.519(c)[^cfr519] |
| Measured device EIRP (sensitivity) | −41.84 dBm/MHz | AirTag measurement (paper 1) |
| Polarization loss | 0 dB | ECC Report 327, Table 13[^ecc327] |
| Drone height | Up to 400 ft (121.92 m) | 14 CFR 107.51(b) |
| Drone speed | 15 mph (6.7 m/s) | ASSURE A83 speed bin (paper 1 research note) [CONFIRM against the A83 report] |
| Duty cycle | Not used for distance; sets the time a drone must stay close | Paper 1, Assumption 2 (cited range 0.006%-5%; FCC NPRM proposes under 1%)[^nprm] |

## Fixed P-P link (generic smooth-earth link, commercial equipment)

| Parameter | Value | Source |
| --- | --- | --- |
| Geometry | 40 km link over smooth earth (4/3 Earth), both ends 55 m above ground; the receiver points at the far end | Link length and height: modes of the CEPT data in ECC Report 327, sections 4.1.3-4.1.4 and Tables 8-9[^ecc327] (6 GHz data used as a stand-in) |
| Frequency | 7400 MHz (inside channel 8) | Inside the Aviat WTM 4100 7 GHz tuning range, 7352-7443 MHz[^aviat] |
| Radio, interference geometry | All-outdoor, mounted directly on the antenna | Aviat WTM 4100, 7 GHz (part W41-7H06-DP2)[^aviat] |
| Radio, adaptive modulation | QPSK to 2048 QAM, 30 MHz channel; per-mode transmit power, receive threshold, and throughput | Cambium PTP 820C NTIA specification sheet, Rev08152018 (the Aviat datasheet doesn't publish per-mode thresholds)[^ptp820c] |
| Receiver filter roll-off | 0.25 (assumed; 24 Msps in 30 MHz) | TODO: vendor value |
| Antenna | CommScope VHLP6-7W, 1.8 m (6 ft), 7.125-8.500 GHz | CommScope datasheet[^commscope] |
| Peak gain | 40.1 dBi (low band); 40.8 dBi (mid band, 7.813 GHz) | CommScope datasheet[^commscope] |
| Beamwidth | 1.5° (horizontal and vertical) | CommScope datasheet[^commscope] |
| Front-to-back ratio | 67 dB | CommScope datasheet[^commscope] |
| Pattern used | ITU-R F.699 envelope for D/λ ≤ 100 (D/λ = 44 at 7400 MHz), with Gmax set to the datasheet gain | ITU-R F.699[^f699]; the datasheet radiation pattern envelope isn't machine-readable |
| Feeder loss | 0 dB | ITU-R F.758-8, section 4.6: 0 dB for full outdoor systems[^f758] |
| Receiver noise | −109 dBm/MHz | ECC Report 251, Table 2, from ITU-R F.758[^ecc251]; ITU-R F.758-8, Table 9, gives −141.5 to −138.0 dBW/MHz for 7110-8500 MHz[^f758] |

## FSS earth station

| Parameter | Value | Source |
| --- | --- | --- |
| Receiver | 1.2 m dish, the smallest in ECC Report 327 | ECC Report 327, Figure 42 and Table 37[^ecc327] |
| Frequency | 7575 MHz (inside channel 8) | ECC Report 327, section 5.3.1.1[^ecc327] |
| Peak gain | 31.5 dBi | ECC Report 327, Figure 42[^ecc327] |
| Pattern | Radio Regulations Appendix 7/8 reference pattern | ECC Report 327, Table 37[^ecc327] |
| Pointing | North, 10° elevation | ECC Report 327, section 5.3.1.1[^ecc327] |
| Antenna height | 25 m (urban rooftop) | ECC Report 327, section 5.3.1.1[^ecc327] |
| Noise figure | 1.5 dB, so N = −174 + 60 + 1.5 = −112.5 dBm/MHz | ECC Report 327, Figure 42[^ecc327] |
| Feeder loss | 2 dB | ECC Report 327, section 5.3.1.1[^ecc327] |

ITU-R S.465-6 is the ITU-R earth station pattern for sharing studies.[^s465] It is coded in the repository for the aggregate runs in the plan. This paper uses the Appendix 7/8 pattern so that the receiver matches ECC Report 327, Figure 42, exactly.

## Protection criteria

| Receiver | Long term | Short term | Source |
| --- | --- | --- | --- |
| Fixed P-P | I/N = −20 dB, not exceeded more than 20% of the time | I/N = +19 dB, not exceeded more than 0.00045% of the time (errored seconds) | ITU-R F.758-8, Table 4: −20 dB for UWB compatibility in 3-8.5 GHz, citing ITU-R SM.1757[^f758][^sm1757]; ECC Report 251, section 2.1.1, from ITU-R SF.1650[^ecc251] |
| FSS earth station | I/N = −20 dB (1% of clear-sky noise), not exceeded more than 20% of the time | I/N = −1.33 dB, not exceeded more than 0.005% of the time | ITU-R S.1432-1, recommends 4, gives 1% "for all other sources of interference," and recommends 2 lists unlicensed devices among the sources[^s1432]; ECC Report 327, section 5.3.1.1 and Table 38[^ecc327] |

The FSS short-term value is ECC's choice. ITU-R S.1432 covers time-invariant interference only.

# Path loss

Free-space loss on the slant range from the drone to the receiver, from the MATLAB `fspl` function. Every path in this paper is a line-of-sight path from a drone within a few kilometers, so free space is the right model there. The geometry uses a smooth 4/3 Earth: the drone's height relative to the receiver's horizontal plane drops by d²/(2 × 4/3 × 6371 km), which is 2.4 m at 6 km.

The ECC recreations below use ITU-R P.452-18 for terrestrial paths, through the port in `nicklasorte/matlab_itu_p452`,[^p452] and ITU-R P.2108-1 for clutter, through `nicklasorte/itu_p2108`.[^p2108]

# Compute the interference and compare it to the threshold

For each drone position, the interference at the receiver input is the UWB EIRP, plus the receiver gain toward the drone, minus the free-space loss, polarization loss, and feeder loss:

**I (dBm/MHz) = EIRP (dBm/MHz) + G(φ) (dBi) − L_fs (dB) − L_pol (dB) − L_feeder (dB)**

φ is the angle between the receiver boresight and the direction to the drone. The threshold is the receiver noise plus the I/N criterion.

# Link budget

| Line item | Fixed P-P, long term | Fixed P-P, short term | FSS, long term | FSS, short term |
| --- | --- | --- | --- | --- |
| UWB EIRP (dBm/MHz) | −41.3 | −41.3 | −41.3 | −41.3 |
| Receiver peak gain (dBi) | +40.1 | +40.1 | +31.5 | +31.5 |
| Feeder loss (dB) | 0 | 0 | −2 | −2 |
| Receiver noise (dBm/MHz) | −109 | −109 | −112.5 | −112.5 |
| I/N criterion (dB) | −20 | +19 | −20 | −1.33 |
| Interference threshold (dBm/MHz) | −129 | −90 | −132.5 | −113.83 |
| Largest loss that still exceeds, main beam (dB) | 127.8 | 88.8 | 120.7 | 102.0 |
| Free-space distance, main beam | 7.9 km | 89 m | 3.4 km | 398 m |
| Where a drone at 400 ft or below can be in the main beam | Along the whole link | Along the whole link | Within 550 m (10° pointing) | Within 550 m |

The free-space distances in the last two rows are derived from the line above them (free-space loss at 7400 MHz and 7575 MHz).

# A drone crossing the main beam

Each figure follows one drone on straight tracks across the receiver's pointing direction at 15 mph (Figures 1 and 2). The crossing tables come from `docs/dow_results/fs_crossing.csv` and `fss_crossing.csv`.

**Fixed P-P link**

| Crossing | Height | Peak I/N | Time above the long-term criterion | Time above the short-term criterion |
| --- | --- | --- | --- | --- |
| 80 m out, in the beam | 54.8 m | +19.9 dB | 10.7 s | 0.15 s |
| 2 km out, in the beam | 50.5 m | −8.1 dB | 16.3 s | 0 s |
| 6 km out, in the beam | 43.0 m | −17.6 dB | 21.9 s | 0 s |
| 2 km out, at 400 ft | 121.92 m | −21.4 dB | 0 s | 0 s |

**FSS earth station**

| Crossing | Height | Peak I/N | Time above the long-term criterion | Time above the short-term criterion |
| --- | --- | --- | --- | --- |
| 198 m out, in the beam | 60 m | +4.6 dB | 17.0 s | 1.65 s |
| 550 m out, in the beam | 121.92 m (400 ft) | −4.3 dB | 20.9 s | 0 s |
| 250 m out, below the beam | 121.92 m | −18.4 dB | 9.0 s | 0 s |
| 1.5 km out, below the beam | 121.92 m | −27.2 dB | 0 s | 0 s |

What the crossings show:

- **The fixed link's beam is at drone height.** The beam is 1.5° wide and centered near 55 m. Below about 100 m, a drone is inside the region above the long-term criterion at every distance out to about 7 km. From 3.6 to 5.4 km, that region fills the whole band from the ground to 400 ft. Closer than 3.6 km, a drone at 400 ft passes just over it (Figure 1, panel a).
- **The FSS beam climbs out of the drone band.** At 10° elevation, the beam centerline passes 400 ft at 550 m. Beyond 1.0 km, nothing below 400 ft exceeds the long-term criterion (Figure 2, panel a).
- **The short-term allowances are seconds to minutes a year.** The fixed-link short-term allowance is 0.00045% of a year, or 142 s (derived). A crossing 80 m from the receiver uses 0.15 s of it while the drone transmits. At a 1% duty cycle, that's about 95,000 crossings that close to the receiver before the allowance is gone (derived). The FSS short-term allowance is 0.005% of a year, or 26 minutes (derived).

# Recreating ECC Reports 251 and 327

The analysis reproduces the published ECC results before applying the method to drones. The code is `matlab/ecc/example_ecc_recreate_rev1.m`. The outputs, including the run log, are in `docs/ecc_recreate/`.

**ECC Report 251, section 2.1.5 (UWB aboard aircraft into FS)**[^ecc251]

| Case | Recreated | Published | Difference |
| --- | --- | --- | --- |
| Stationary aircraft (long term) | 13.627 km | 13.627 km | 0.003% |
| Aircraft in motion (short term) | 0.1529 km | 0.153 km | −0.06% |

**ECC Report 327, Table 14 (outdoor UWB into FS, 6 GHz, required attenuation 133.3 dB)**[^ecc327]

| Case | Recreated | Published | Difference |
| --- | --- | --- | --- |
| Line of sight | 11,347 m | 11,226 m | +1.1% |
| Clutter, 1% of locations | 939 m | 1,484 m | −37% |
| Clutter, 10% of locations | 693 m | 780 m | −11% |
| Clutter, 50% of locations | 462 m | 464 m | −0.5% |
| Clutter, 90% of locations | 306 m | 305 m | +0.2% |

**ECC Report 327, Figures 42 and 43 (outdoor UWB into FSS, 7.575 GHz)**[^ecc327]

| Dish | Value | Recreated, N = k·T0·(F − 1)·B | Recreated, N = k·T0·F·B | Published |
| --- | --- | --- | --- | --- |
| 9 m | Circle and peak radius | 34.6 m | 0 m | 34 m |
| 9 m | Main beam to main beam, line of sight | 23,237 m | 17,608 m | 25,386 m |
| 9 m | Main beam to main beam, 50% clutter | 929 m | 559 m | 1,428 m |
| 1.2 m | Peak radius | 233 m | 22 m | 156 m |
| 1.2 m | Main beam to main beam, line of sight | 3,716 m | 1,975 m | 5,356 m |

What the recreation shows:

- **ECC Report 251 reproduces exactly.**
- **The ECC Report 327 FS line-of-sight case reproduces to 1.1%.** That misses the plan's 1% check. The likely cause, not proven, is that this analysis uses P.452-18 and the report used P.452-16. The 50% and 90% clutter cases reproduce within 0.5%. The 1% and 10% cases don't, likely because of P.2108-1 against P.2108-0 (the report prints 31.6 dB at 1 km and 50% of locations; P.2108-1 gives 32.2 dB).
- **The FSS figures reproduce only in part.** With the noise floor written as k·T0·F·B, which is how Table 14 states the FS criterion, the 9 m dish exceeds nowhere. With the receiver excess noise k·T0·(F − 1)·B, the 9 m circle and peak radii match: 34.6 m against 34 m. That suggests ECC's figure tool used excess noise; the report doesn't say so. Neither convention reproduces the 1.2 m dish or the main-beam distances. This paper uses k·T0·F·B, the physical receiver noise, for its own results.

# From I/N to link performance

The criteria above, and the −6 dB or −10 dB I/N criteria used in other federal studies, assume interference that acts like added Gaussian noise: a steady rise in the noise floor (1 dB at I/N = −6 dB). HRP UWB is pulsed. This section tests that assumption step by step, from I/N to what the link actually delivers.

## The analysis ladder

| Rung | Method | What it answers | In this paper |
| --- | --- | --- | --- |
| 1 | I/N against the ITU-R criterion | Does interference exceed the sharing criterion? | Link budget, Figures 1-2 |
| 2 | Threshold degradation, 10 log10(1 + I/N) | How much fade margin does it cost? | Table below |
| 3 | SINR against a fixed modulation | Does the link stay above its receiver threshold? | Wanted-link budget |
| 4 | Adaptive coding and modulation (ACM) | How much throughput is lost, and for how long? | Figures 3-4 |
| 5 | Is the UWB signal noise-like inside the victim receiver? | Is the I/N criterion the right yardstick? | Figure 5, panels a-b |
| 6 | Uncoded symbol errors with the real waveform | How much worse than Gaussian noise of equal power? | Table below |
| 7 | Forward error correction (FEC) | Does coding absorb the pulses? | Figure 5, panels c-d; Figure 6 |
| 8 | Availability and error performance (ITU-R P.530 fades, ITU-R F.1668 objectives) | Added outage time and errored seconds a year | Planned |
| 9 | Aggregate drone traffic | Throughput lost over a year | Planned |
| 10 | Hardware measurement | Measured BER, errored seconds, and ACM steps with a real 802.15.4z signal | Recommended |

## Rungs 2-4: fade margin, SINR, and adaptive modulation

Fixed links in this band run adaptive modulation: the radio steps down from its highest modulation as the signal fades or interference rises, trading throughput for reliability. The paper models the Cambium PTP 820C NTIA, an all-outdoor radio for the federal 7 GHz and 8 GHz bands, from its public specification sheet.[^ptp820c]

**Wanted link** (40 km, 7400 MHz, CommScope VHLP6-7W at both ends, 30 MHz channel)

| Mode | Transmit power | Clear-sky receive level | Threshold | Clear-sky margin | Implied C/N | Throughput |
| --- | --- | --- | --- | --- | --- | --- |
| QPSK | 28 dBm | -34.1 dBm | -87.0 dBm | 52.9 dB | 7.2 dB | 42 Mbit/s |
| 8PSK | 28 dBm | -34.1 dBm | -81.5 dBm | 47.4 dB | 12.7 dB | 61 Mbit/s |
| 16 QAM | 27 dBm | -35.1 dBm | -80.0 dBm | 44.9 dB | 14.2 dB | 86 Mbit/s |
| 32 QAM | 26 dBm | -36.1 dBm | -76.5 dBm | 40.4 dB | 17.7 dB | 113 Mbit/s |
| 64 QAM | 26 dBm | -36.1 dBm | -73.5 dBm | 37.4 dB | 20.7 dB | 139 Mbit/s |
| 128 QAM | 26 dBm | -36.1 dBm | -70.5 dBm | 34.4 dB | 23.7 dB | 168 Mbit/s |
| 256 QAM | 26 dBm | -36.1 dBm | -67.5 dBm | 31.4 dB | 26.7 dB | 193 Mbit/s |
| 512 QAM | 24 dBm | -38.1 dBm | -65.5 dBm | 27.4 dB | 28.7 dB | 206 Mbit/s |
| 1024 QAM strong FEC | 24 dBm | -38.1 dBm | -62.0 dBm | 23.9 dB | 32.2 dB | 224 Mbit/s |
| 1024 QAM light FEC | 24 dBm | -38.1 dBm | -61.0 dBm | 22.9 dB | 33.2 dB | 238 Mbit/s |
| 2048 QAM | 22 dBm | -40.1 dBm | -57.5 dBm | 17.4 dB | 36.7 dB | 260 Mbit/s |

The path loss is 142.3 dB: free space (141.9 dB) plus gaseous absorption (0.44 dB, from the MATLAB `gaspl` function). The receiver noise in 30 MHz is -94.2 dBm (−109 dBm/MHz). The implied C/N in the table is each threshold minus that noise. The specification sheet doesn't state a bit error rate or whether the thresholds are typical or guaranteed.

In clear sky the link runs at 2048 QAM with 17.4 dB of margin. Noise-like interference raises every threshold by 10 log10(1 + I/N): 0.04 dB at I/N = −20 dB, 1 dB at −6 dB, 3 dB at 0 dB.

**What a crossing does**

| Crossing | Fade | Mode without the drone | Lowest mode during the crossing | Time at a lower mode | Data lost |
| --- | --- | --- | --- | --- | --- |
| 80 m out | 0 dB | 2048 QAM (260 Mbit/s) | 1024 QAM light FEC | 0.35 s | 7.7 Mbit |
| 80 m out | 20 dB | 1024 QAM light FEC (238 Mbit/s) | 32 QAM | 1.75 s | 98.8 Mbit |
| 80 m out | 30 dB | 256 QAM (193 Mbit/s) | QPSK | 2.55 s | 160.3 Mbit |
| 2 km out | 0 dB | 2048 QAM (260 Mbit/s) | No change | 0.00 s | 0.0 Mbit |
| 2 km out | 20 dB | 1024 QAM light FEC (238 Mbit/s) | No change | 0.00 s | 0.0 Mbit |
| 2 km out | 30 dB | 256 QAM (193 Mbit/s) | No change | 0.00 s | 0.0 Mbit |

- A drone 80 m out, in the beam, raises the thresholds by about 19.9 dB at its peak. In clear sky the link drops one step, from 260 to 238 Mbit/s, for 0.35 s. During a 30 dB fade, it drops from 256 QAM to QPSK for 2.55 s. It never loses the link in these cases.
- A drone 2 km out, in the beam, raises the thresholds by 0.6 dB. That changes the mode only if a fade happens to sit within 0.6 dB of a step. At the fade depths in the table, it never does.

![Figure 3: A drone crossing an adaptive-modulation fixed link: margin of each mode, throughput against time, and throughput against fade depth.](figures/viz/viz13_fs_acm.png){width=6.3in}

**A drone flying toward the receiver.** Figure 4 follows one drone as it flies in from 10 km: along the link at a fixed height, and across the link at three distances. It uses the same link, antenna, and radio as Figure 3.

| Drone path | I/N reaches −20 dB | I/N reaches −6 dB | I/N reaches 0 dB |
| --- | --- | --- | --- |
| On the beam centreline | 7.9 km | 1.6 km | 791 m |
| Level at 60 m height | 7.8 km | 1.5 km | 659 m |
| Level at 122 m (400 ft, the Part 107 ceiling) | 5.3 km | Not reached | Not reached |

- **Along the beam centreline,** I/N rises 6 dB each time the distance halves (free space at constant gain). The drone reaches the long-term criterion 7.9 km out and I/N = 0 dB at 791 m.
- **At a fixed height,** the drone falls outside the narrow beam as it nears the receiver, because the beam is 1.5° wide and centered at 55 m. At 60 m, I/N peaks at +2.6 dB about 330 m out and then falls. At 122 m, the drone never reaches I/N = −6 dB.
- **Across the link,** I/N is above the long-term criterion only within 35-54 m of the link path at 80 m to 2 km out (Figure 4, panel b).
- **Throughput.** On the centreline, the radio first steps down 108 m from the receiver in clear sky. In a 20 dB fade it steps down from 819 m, and in a 30 dB fade from 1.3 km (Figure 4, panel c). The clear-sky distance is inside the antenna's far-field distance (2D²/λ = 160 m). There, the far-field gain overstates the real gain, so this distance is an upper bound.

![Figure 4: A drone flying toward the fixed-link receiver: I/N along and across the link, and throughput on the beam centreline.](figures/viz/viz15_fs_approach.png){width=6.3in}

## Rungs 5-7: the pulsed nature of UWB

**Rung 5: is it noise-like?** The analysis generates a full IEEE 802.15.4z HRP ranging packet with the MATLAB Communications Toolbox (`lrwpanWaveformGenerator`, BPRF mode, 62.4 MHz mean pulse repetition frequency, 20-byte payload, scrambled timestamp sequence). It shifts the packet to the victim channel and passes it through a 0.25 roll-off receive filter (the roll-off is assumed; the datasheet doesn't give it).

| Receiver | Offset from the UWB center | Symbol rate | 99.99% peak-to-average, HRP | Same, Gaussian | Symbols >10 dB above the mean, HRP | Same, Gaussian | Longest run of hit symbols |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Fixed link, 7400 MHz, 30 MHz | -88 MHz | 24 Msps | 15.2 dB | 9.6 dB | 0.59% | 0.0045% | 3 |
| FSS earth station, 7575 MHz, 25 MHz | +87 MHz | 20 Msps | 15.4 dB | 9.6 dB | 0.48% | 0.0045% | 2 |

Inside both receivers, the packet has a heavier tail than Gaussian noise: the 99.99% peak-to-average ratio is about 15 dB against 9.6 dB, and 0.48-0.59% of symbols land more than 10 dB above the mean, against 0.005% for Gaussian noise. But each hit lasts at most 3 symbols. The mean pulse rate (62.4 MHz) is above the receiver bandwidth (25 MHz or 30 MHz), so the pulses mostly overlap into noise, as theory predicts;[^chiani] the spikes come from the packet's burst structure.

**Rung 6: uncoded symbol errors.** With the HRP waveform and with Gaussian noise of equal mean power, the analysis runs each modulation 3 dB above its threshold C/N and finds the Gaussian I/N that gives the same symbol error rate (the noise-equivalent I/N).

| Modulation | C/N | I/N | SER, HRP | SER, Gaussian | Noise-equivalent I/N of the HRP waveform | Penalty |
| --- | --- | --- | --- | --- | --- | --- |
| 256 QAM | 29.7 dB | -20 dB | 1.71e-03 | 1.76e-03 | -24.1 dB | Not resolved (thermal noise sets the SER) |
| 256 QAM | 29.7 dB | -10 dB | 3.02e-03 | 2.81e-03 | -9.4 dB | +0.63 dB |
| 256 QAM | 29.7 dB | -6 dB | 6.49e-03 | 5.51e-03 | -5.3 dB | +0.68 dB |
| 256 QAM | 29.7 dB | 0 dB | 3.77e-02 | 3.49e-02 | 0.2 dB | +0.22 dB |
| 1024 QAM light FEC | 36.2 dB | -20 dB | 9.31e-04 | 9.30e-04 | -19.9 dB | Not resolved (thermal noise sets the SER) |
| 1024 QAM light FEC | 36.2 dB | -10 dB | 1.73e-03 | 1.55e-03 | -9.2 dB | +0.80 dB |
| 1024 QAM light FEC | 36.2 dB | -6 dB | 4.19e-03 | 3.20e-03 | -5.1 dB | +0.95 dB |
| 1024 QAM light FEC | 36.2 dB | 0 dB | 2.88e-02 | 2.53e-02 | 0.3 dB | +0.32 dB |
| 2048 QAM | 39.7 dB | -20 dB | 3.90e-04 | 2.90e-04 | -12.8 dB | Not resolved (thermal noise sets the SER) |
| 2048 QAM | 39.7 dB | -10 dB | 6.90e-04 | 5.80e-04 | -9.1 dB | +0.92 dB |
| 2048 QAM | 39.7 dB | -6 dB | 2.03e-03 | 1.42e-03 | -5.1 dB | +0.92 dB |
| 2048 QAM | 39.7 dB | 0 dB | 1.89e-02 | 1.51e-02 | 0.4 dB | +0.44 dB |

At I/N of −10 dB and −6 dB, the HRP waveform causes the symbol errors of Gaussian noise 0.6-0.9 dB stronger. At I/N = 0 dB the penalty shrinks, because the interference is large enough that its mean power, not its spikes, sets the errors. At I/N = −20 dB thermal noise sets the error rate, and the run can't resolve a difference. These are uncoded symbols; the radio's FEC comes next.

**Rung 7: forward error correction.** Fixed-link radios and FSS modems use FEC with interleaving. The analysis first recreates the one public measurement of pulses into a coded digital earth station receiver, NTIA TR-02-393:[^tr02393] a QPSK receiver at about 20 Msps with Viterbi decoding, Reed-Solomon coding, and interleaving. The model uses the public DVB-S chain (ETSI EN 300 421):[^dvbs] RS(204,188), a Forney interleaver (I = 12), and the rate-1/2, K = 7 convolutional code with soft-decision Viterbi decoding, at an assumed C/N of 6 dB.

| One-symbol pulse every | Share of symbols hit | First post-FEC error, recreated (peak I/C) | Measured, NTIA TR-02-393 |
| --- | --- | --- | --- |
| 10 symbols | 10% | +7.5 dB | About +0 dB |
| 100 symbols | 1% | +12.5 dB | About +20 dB |
| 1000 symbols | 0.1% | No errors up to +80 dB | About +70 dB |

The recreation follows the measured trend: the rarer the pulses, the higher they can be before FEC fails, and pulses on 0.1% of symbols cause no errors at any level the model reaches. The recreated thresholds are 7.5 dB higher than measured at one pulse in 10 and 7.5 dB lower at one in 100. TR-02-393 doesn't state its C/N or code rate, and its highest threshold was set by receiver overload, which the model doesn't include, so the match is in trend, not in decibels. [CONFIRM: TR-02-393 operating point.]

The same chain with the HRP waveform from the FSS receiver, against Gaussian interference of equal power:

Both are error-free after FEC up to I/N = +1 dB at C/N = 6 dB. At I/N = +2 dB, the post-FEC bit error rate is 8.0e-03 with the HRP waveform and 2.1e-04 with Gaussian noise: the HRP cliff comes slightly earlier, by about half a dB. Before FEC the two give nearly the same bit error rate.

![Figure 5: Is HRP UWB noise-like inside the victim receivers, and does FEC help?](figures/viz/viz14_pulsed_fec.png){width=6.3in}

**DVB-S2 LDPC.** Most current FSS modems use the DVB-S2 low-density parity-check (LDPC) code.[^dvbs2] The analysis builds it from the standard's parity-check matrices (MATLAB `dvbsLDPCPCM`, `ldpcEncode`, and `ldpcDecode`; normal 64,800-bit frames; layered belief propagation; 50 iterations). The BCH outer code isn't modeled, so the frame error rates are conservative. The model first reproduces the standard's waterfall in Gaussian noise:

| Code rate | EN 302 307-1 Table 13 (QEF, packet error rate 10⁻⁷) | Simulated, error-free in 20 frames from | Difference |
| --- | --- | --- | --- |
| QPSK 1/2 | 1.00 dB | 0.80 dB | -0.20 dB |
| QPSK 3/4 | 4.03 dB | 3.88 dB | -0.15 dB |

The simulation is error-free slightly below the Table 13 values, as expected: 20 frames can't see the rare frame errors that the 10⁻⁷ target counts.

With the real HRP waveform in the 25 MHz FSS receiver at Es/N0 = 6 dB (the same operating point as the DVB-S run), the LDPC code fails at the same I/N as with Gaussian noise of equal power, to within the 0.5 dB step of the run. Two receiver designs bracket how the decoder weighs each symbol: one that estimates its noise from the signal (thermal plus mean interference), and one that tracks only the thermal floor between bursts.

| Interference | QPSK 1/2: first failing I/N | QPSK 3/4: first failing I/N |
| --- | --- | --- |
| Gaussian interference | +4.0 dB | −2.0 dB |
| HRP, noise-estimating receiver | +4.0 dB | −2.0 dB |
| HRP, floor-tracking receiver | +3.0 dB | −2.0 dB |
| HRP, blanking 6 dB above the mean | +4.0 dB | −2.0 dB |
| Gaussian prediction from Table 13 | +3.3 dB | −2.4 dB |

The floor-tracking receiver fails 1 dB sooner at rate 1/2. Blanking neither helps nor hurts, because few HRP symbols stand far above the mean in this receiver. At rate 1/2, the LDPC link holds to I/N = +3.5 dB, about 2.5 dB more than the DVB-S chain at the same C/N (error-free to +1 dB).

Rare, strong pulses are a different matter. With one-symbol pulses (the TR-02-393 test), the LDPC decoder fails at much lower peak levels than the DVB-S chain once pulses are rare, and blanking removes the problem:

| Pulse on | LDPC (either noise estimate) | LDPC, blanking | DVB-S chain (model) | Measured, NTIA TR-02-393 |
| --- | --- | --- | --- | --- |
| 10% of symbols | +10 dB | +10 dB (recovers above, once blanked) | +7.5 dB | About 0 dB |
| 1% of symbols | +15 dB | No failure to +80 dB | +12.5 dB | About +20 dB |
| 0.1% of symbols | +20 dB | No failure to +80 dB | No failure to +80 dB | About +70 dB |

This matches the literature on belief-propagation decoders in impulsive noise:[^ldpc] a few symbols with large, confidently wrong soft values can stop the decoder. It isn't what the HRP packet does in a 25-30 MHz receiver. It would matter for a low-rate impulse radio, or for a narrower receiver in which HRP bursts resolve into separate pulses. In those cases, an LDPC receiver without blanking is more vulnerable than the older DVB-S design.

![Figure 6: The DVB-S2 LDPC code against the real HRP UWB waveform, Gaussian noise, and rare strong pulses, with and without blanking.](figures/viz/viz16_ldpc.png){width=6.3in}

**Does FEC help?** Yes, for the kind of pulses HRP UWB produces in these receivers. Coding spreads short bursts across many codewords, so a few hard-hit symbols cost almost nothing. Coding fails when hits are long or frequent: NTIA measured failure once more than about 5% of symbols were hit continuously. Two cautions:

- **Modern LDPC decoders.** For the HRP packet, LDPC behaves as with Gaussian noise. For rare strong pulses, it needs blanking (see the DVB-S2 LDPC results above and Figure 6).
- **Unknown modems.** The X-band FSS earth stations DoW operates may use other modems. [CONFIRM: modem and FEC.]

**The satellite downlink.** The FSS earth station receives a weak downlink, typically at low C/N, with long-frame FEC. That combination is the most sensitive to raised noise, and the least sensitive to short, rare spikes. NTIA's C-band measurements found that some UWB signal types act like Gaussian noise and some are more harmful, and that burst duration, burst interval, on-time, and peak-to-average ratio predict which.[^tr06437] Other measurements point the same way: in public safety radios, average UWB power in the receiver bandwidth predicted interference regardless of signal type,[^tr03402] and a generated 28 MHz QAM link showed no measurable impact from pulsed UWB radar at I/N = −20 dB.[^jrc] For the HRP packet modeled here, the I/N criterion is close to the right yardstick, and slightly optimistic for uncoded symbols.

**Is −6 dB (or −20 dB) the right I/N for pulsed UWB?** For the receivers modeled here, mostly yes:

- The mean pulse rate is above the receiver bandwidth, so most of the packet arrives as noise.
- The residual spikes are short enough for FEC to absorb.
- ITU-R and CEPT add a separate peak criterion for fixed links, I_P50/N_A50 ≤ +5 dB in 50 MHz, because the mean criterion alone doesn't cover pulses. Report ITU-R SM.2057 found that both criteria are needed.[^ecc327]

The answer would differ for a narrower receiver (a few MHz), where HRP bursts resolve into separate pulses, or for a low-rate impulse radio below the receiver bandwidth.

# Drone displays: many drones in a small area

Large drone displays put hundreds or thousands of drones in a volume a few hundred meters across. A natural question is whether 100 drones in one place add 20 dB to the interference. They don't necessarily. How much a display adds depends on how the swarm finds its position, more than on how many drones it has.

**How displays position themselves today.**

- **Outdoor shows use satellite positioning, not UWB.** Standard GPS isn't accurate enough for tight formations, so outdoor show drones use real-time kinematic (RTK) corrections from a fixed ground base station.[^verge] They carry no UWB transmitter.
- **Indoor shows use radio positioning.** Indoor show companies use their own radio positioning systems, because GPS doesn't work well indoors.[^verity] Building walls attenuate those emissions toward outdoor receivers.

**How UWB swarms use the channel.** When a swarm does use UWB, its design sets how much it emits:

- **Listen-only mode.** In time-difference-of-arrival (TDoA) mode, fixed ground anchors transmit and the drones only listen. Adding drones adds no emissions, so any number can fly.[^bitcraze] The anchors are ground UWB devices, not airborne ones.
- **Two-way ranging mode.** Each drone transmits to the anchors in time slots on a shared channel. More drones means less ranging per drone, not more power in the air.[^bitcraze] The swarm acts like at most one drone transmitting continuously on each UWB channel and network in use.
- **Uncoordinated transmitters.** N drones transmitting independently, each active a fraction a of the time, add 10·log10(N × a) dB over one drone transmitting continuously.

**Bounding numbers.** These use the paper's fixed link, on the beam centerline, in free space (derived from the one-drone result: I/N = −8.05 dB at 2 km, rising 6 dB per halving of distance).

| Display | Equivalent to | I/N reaches −20 dB | I/N reaches +19 dB (short-term) |
| --- | --- | --- | --- |
| One drone transmitting continuously; 100 drones at 1% activity; or a swarm taking turns on one channel | One continuous drone | 7.9 km | 89 m |
| 100 drones transmitting independently and continuously, all in the beam | One continuous drone + 20 dB | 79 km, beyond the 76 km radio horizon for 122 m and 55 m antennas, so anywhere in line of sight | 890 m |
| Listen-only (TDoA) swarm | No airborne emission | Not applicable | Not applicable |

Two facts limit the worst row:

- **Beam width.** The fixed link's beam is 52 m wide at 2 km, 209 m at 8 km, and 524 m at 20 km. A whole display fits inside the beam only several kilometers out.
- **Show length.** A show lasts minutes, a few times a year at any one place. It can't exceed a 20%-of-time criterion by itself. The question is whether one show close to a receiver uses up the short-term allowance (142 s a year for the fixed link under ECC Report 251).

**How others treat many devices.**

- ITU-R SM.1757 gives integral, Monte Carlo, and summation methods for the aggregate of many UWB devices, including an airborne aggregate model.[^sm1757]
- ECC Report 64 studied aggregates of multiple UWB devices into fixed links and set aggregate protection objectives for the 7 and 8 GHz bands, apportioned under ITU-R F.1094.[^ecc64]
- ECC Report 327 models outdoor UWB by device density and activity factor, for example up to 400 devices per km² for fixed outdoor installations.[^ecc327]
- Academic work on drone swarms sharing the 6 GHz band with fixed links and FSS found no closed-form model for the swarm's aggregate interference, and used simulation instead.[^swarmshare]

**Planned analysis.** The plan in `plan_further_analyses_fs_fss_rev1.md` (section G) places displays of 100, 500, and 2,000 drones around each receiver under each of the four swarm designs. It also tests whether one show can use up the short-term allowance, and cross-checks the result against the SM.1757 methods. The display size, show duration, and shows per year at a site are fixed jointly with DoW before the runs.

# Terrestrial UWB devices

UWB devices on the ground, such as a phone or a tag in someone's hand, are legal today under 47 CFR 15.519 (handheld) and 15.517 (indoor).[^cfr519][^cfr517] They set a baseline: the share of each criterion already used before any drone flies. This section applies paper 2's two receivers to them, following `plan_terrestrial_uwb_fs_fss_rev1.md`.

**Devices.** One device or a population of devices at 1.5 m, at −41.3 dBm/MHz, on channel 8. Handheld devices are outdoors at street level. Indoor devices are on the ground floor. Populations use paper 1's urban densities: 7 handheld devices per km² outdoors and 500 per km² indoors (ECC Report 327, as summarized by FiRa). Paper 1 codes these as active devices, so no activity factor is applied. ECC Report 327's Table 1 lists density and activity factor separately, so the densities may count all devices, not only active ones. If so, the aggregate results below fall by 10·log10(1/activity), for example 13 dB at 5% activity. [CONFIRM: active or total.]

**Propagation.**

- **ITM over flat terrain.** NTIA's Irregular Terrain Model (ITM) v1.4, point-to-point mode, from a MATLAB port matched to the NTIA C++ reference,[^itm] over a flat profile, with climate 5, N₀ = 301, vertical polarization, and 50% confidence. ITM's location variability is turned off because the clutter model supplies location statistics. The loss is never allowed below free space. Below 1 km, ITM's minimum distance, free space is used. ITU-R P.452 isn't used.
- **Clutter at the device end.** ITU-R P.2108 section 3.2, from a validated MATLAB port,[^p2108] for paths of 0.25 km or more. Both receivers sit above the clutter. Below 0.25 km the model doesn't apply, so two rules bracket every result: no clutter loss (paper 1's conservative rule), or the 0.25 km loss held.
- **Building entry loss.** ITU-R P.2109, drawn per device, from a MATLAB port,[^p2109] for traditional buildings and for a 50/50 mix of traditional and thermally efficient buildings.
- **Short-term criteria.** ITM at the criterion's own time percentage, and free space plus clutter as a bound, both at in-packet power 7.3 dB above the 1 ms average. Neither includes multipath or anomalous-propagation enhancement. ITM flags these percentages as far in the tail of its distribution (60 flags per receiver in this run).
- **Aggregate method.** Monte Carlo out to 5 km (1,000 realizations of device positions and clutter and building draws), and the ITU-R SM.1757 integral method beyond, to 60 km. The time percentage is shared by every device, because atmospheric variability is common to all paths. Moving the Monte Carlo boundary from 5 km to 10 km changed the median by 0.7 dB.

**What ITM adds.** Over flat terrain, ITM equals free space (with the floor) out to about 10 km at 20% of time for both receivers. It adds 6 dB at 30 km for the fixed link and 9 dB at 20 km for the FSS earth station, near their radio horizons (35.6 km and 25.7 km). So for these paths the clutter model, not ITM, decides the result.

**One device (long-term, if it transmits at least 20% of the time).**

| Receiver | Case | I/N reaches −20 dB |
| --- | --- | --- |
| Fixed link | No clutter, on the link's azimuth | Out to 7.4 km |
| Fixed link | P.2108 clutter, either short-path rule; or indoors | Never |
| Fixed link | Device 30 m up with line of sight (hill or upper floor), free space | Out to 7.7 km (peak −8.9 dB at 1.4 km) |
| FSS earth station | No clutter, or within 0.25 km under the no-clutter rule | Within 185 m |
| FSS earth station | Clutter with the 0.25 km loss held; or indoors | Never |
| FSS earth station | Device 30 m up with line of sight | Within 400 m |

**Aggregate.** Upper end of the 95% interval over location realizations, against each criterion:

| Receiver | Population | Short-path rule | Long-term (−20 dB) | Short-term |
| --- | --- | --- | --- | --- |
| Fixed link | Handheld, 7/km² | No clutter < 0.25 km | −22.0 dB, pass | −14.7 dB against +19 dB, pass |
| Fixed link | Indoor, traditional, 500/km² | No clutter < 0.25 km | −20.0 dB, pass by 0.02 dB | −12.5 dB, pass |
| Fixed link | Indoor, 50/50 mix | No clutter < 0.25 km | −21.8 dB, pass | −14.3 dB, pass |
| Fixed link | All three | 0.25 km loss held | −27.2 dB or lower, pass | −18.9 dB or lower, pass |
| FSS earth station | Handheld | No clutter < 0.25 km | −17.2 dB, inconclusive (median −28.1 dB) | −9.9 dB against −1.33 dB, pass |
| FSS earth station | Indoor, traditional | No clutter < 0.25 km | −15.7 dB, inconclusive (median −18.5 dB) | −8.4 dB, pass |
| FSS earth station | Indoor, 50/50 mix | No clutter < 0.25 km | −17.5 dB, inconclusive (median −21.1 dB) | −10.2 dB, pass |
| FSS earth station | All three | 0.25 km loss held | −29.5 dB or lower, pass | −22.1 dB or lower, pass |

The ITM estimate and the free-space bound differ by at most 0.3 dB on every short-term row, so the short-term verdicts don't depend on that choice. With 10 dB of apportionment, every row under the no-clutter rule fails the long-term criterion, and with the 0.25 km loss held three of six rows fail by 0.5 to 2.8 dB (fixed link indoor traditional and mix, FSS indoor traditional).

**What this means.** Ground devices legal today use most of the long-term criterion at both receivers when devices within 250 m get no clutter loss, and they can reach it at the FSS earth station. The result turns on that short-path assumption: holding the 0.25 km clutter loss puts every case at least 7.2 dB below. Drones differ in two ways: they get no clutter loss, and they can fly into the main beam (sections above). The drone results should be judged against what ground devices leave of each criterion.

**Not done yet.** The regression check against paper 1's ground baseline (plan T6) and the aggregate comparison with drones on a common propagation basis (T3, which needs the drone aggregate, plan B3) haven't run.

![Figure 7: Terrestrial UWB devices into the fixed link and the FSS earth station: one device against distance, and the aggregate of handheld and indoor populations.](figures/viz/viz17_ground_uwb.png){width=6.3in}

# Scope and limitations

- **Generic FEC.** The FEC runs use the public DVB-S and DVB-S2 (LDPC, without the BCH outer code) chains at an assumed Es/N0 of 6 dB, not the vendor's or DoW's modems.
- **No hysteresis.** Adaptive-modulation switching delay and hysteresis aren't in the datasheet, so a mode change is instant in the model.
- **Ground densities.** The 7 and 500 per km² densities are treated as active devices; if they count all devices, the ground aggregate falls by about 13 dB at 5% activity.
- **Flat terrain.** Real terrain can give a nearby device a clear path; the 30 m elevated case shows the effect for one device.
- **One drone at a time.** The aggregate Monte Carlo analysis isn't in this revision. Drone displays are bounded by arithmetic only ("Drone displays" section).
- **Co-channel only.** The drone's emission is assumed to fill the victim's reference bandwidth (both receivers here are inside channel 8). The channel 9 skirt into 7250-7737.6 MHz isn't computed.
- **Free space and worst-case pointing.** The UWB antenna is isotropic at the limit, and the receiver points its boresight along the link or azimuth. There is no clutter or terrain shielding.
- **Generic geometry.** The fixed link is a smooth-earth example with commercial equipment, not a federal assignment. The FSS earth station is ECC's receiver, not a U.S. military terminal.
- **Antenna pattern.** The fixed-link pattern is the ITU-R F.699 envelope, not the CommScope radiation pattern envelope. F.699 puts the back lobe at −6.5 dBi; the datasheet's 67 dB front-to-back ratio implies about −27 dBi. The steps visible in Figures 1 and 2 are where these envelope patterns change form.

# Open items

- IEEE Std 802.15.4-2020 channel 8 center frequency and the transmit mask breakpoints.
- Whether DoW uses its own short-term criterion for FSS earth stations.
- **Fixed-link short-term criterion.** ECC Report 327 (sec. 4.1.2) uses 4.5×10⁻⁵% of the time, 10 times below the ECC Report 251 value used here (0.00045%), possibly per month. If it applies, the fixed-link short-term statements need revision. The further-analyses plan runs both.
- Whether a public, cleared source of U.S. military X-band terminal parameters exists (for example, MIL-STD-188-164).
- The CommScope radiation pattern envelope (RPE 7081D) in machine-readable form, to replace the F.699 envelope.
- The FSS recreation gap for the 1.2 m dish and the main-beam distances: ECC's own inputs or code, or P.452-16 and P.2108-0, would settle it.
- Aggregate drones, the channel 9 skirt, and the U.S. allocation rows for 7125-8500 MHz (NTIA Manual, Chapter 4), as in the plan.

- **The fixed-link radio's FEC.** The PTP 820C specification sheet names only "strong" and "light" FEC at 1024 QAM; no public document found gives the code type or block length. The PTP 820C HP datasheet states receive sensitivity at BER 10⁻⁶; the NTIA sheet used here doesn't state its BER.[^ptp820chp]
- **The DoW FSS modem and operating point.** WGS-certified modems support Viterbi, turbo product, and LDPC codes and DVB-S2/S2X with ACM,[^slm5650b] so the DVB-S2 LDPC run is a fair stand-in. No public source gives a DoW earth station's operating Es/N0. With ACM there isn't one fixed operating point; the link runs with 1-2 dB of margin and steps down instead of failing at a cliff.
- **DVB-S2 BCH outer code.** EN 302 307-1 Table 5a gives t = 12 for normal frames at rates 1/2 and 3/4.[^dvbs2] Adding it to the LDPC runs is a small change; failure points aren't expected to move, because LDPC failures leave far more than 12 errors per frame.
- Availability and errored seconds from P.530 fade statistics and drone occupancy (rung 8), aggregate traffic (rung 9), and drone displays (plan section G). All further analyses, with decision rules set jointly with DoW before the runs, are in `plan_further_analyses_fs_fss_rev1.md`.
- A laboratory measurement: an 802.15.4z signal injected into a PTP 820C-class radio and an FSS modem (rung 10).

# References

[^cfr519]: 47 CFR 15.519, https://www.ecfr.gov/current/title-47/chapter-I/subchapter-A/part-15/subpart-F/section-15.519.
[^nprm]: FCC, *Modernization of Ultra-Wideband Technology Rules*, Notice of Proposed Rulemaking, ET Docket No. 26-245, FCC 26-66 (2026), https://public-inspection.federalregister.gov/2026-22337.pdf.
[^ecc251]: ECC Report 251, *The impact of UWB applications on board aircraft in the band 6-8.5 GHz on FS links used around airports and on EESS earth stations* (April 29, 2016), sections 2.1.1 and 2.1.5 and Table 2, https://docdb.cept.org/download/1267.
[^ecc327]: ECC Report 327, *Technical studies for the update of the Ultra Wide Band (UWB) regulatory framework in the band 6.0 GHz to 8.5 GHz* (October 1, 2021): sections 4.1.2-4.1.4 and 5.2.1, Tables 8, 9, 13, and 14 (pages 35-44); sections 5.3.1-5.3.2, Tables 37 and 38, and Figures 42-43 (pages 70-75), https://docdb.cept.org/download/3511.
[^f758]: Recommendation ITU-R F.758-8 (02/2025), *System parameters and considerations in the development of criteria for sharing or compatibility between digital fixed wireless systems in the fixed service and systems in other services and other sources of interference*, Table 4 and Table 9, https://www.itu.int/rec/R-REC-F.758/en.
[^sm1757]: Recommendation ITU-R SM.1757-0 (05/2006), *Impact of devices using ultra-wideband technology on systems operating within radiocommunication services*, https://www.itu.int/rec/R-REC-SM.1757/en.
[^s1432]: Recommendation ITU-R S.1432-1 (04/2006), *Apportionment of the allowable error performance degradations to fixed-satellite service (FSS) hypothetical reference digital paths arising from time invariant interference for systems operating below 30 GHz*, recommends 2-4, https://www.itu.int/rec/R-REC-S.1432/en.
[^s465]: Recommendation ITU-R S.465-6 (01/2010), *Reference radiation pattern of earth station antennas in the fixed-satellite service for use in coordination and interference assessment in the frequency range from 2 to 31 GHz*, https://www.itu.int/rec/R-REC-S.465/en.
[^f699]: Recommendation ITU-R F.699, *Reference radiation patterns for fixed wireless system antennas for use in coordination studies and interference assessment in the frequency range from 100 MHz to about 86 GHz*, https://www.itu.int/rec/R-REC-F.699/en.
[^p452]: Recommendation ITU-R P.452-18; MATLAB port at https://github.com/nicklasorte/matlab_itu_p452 (commit cf2b6db), adapted from the ITU-R reference code by I. Stevanovic, https://github.com/eeveetza/p452.
[^p2108]: Recommendation ITU-R P.2108-1, section 3.2 (unchanged in P.2108-2, November 2026); MATLAB port at https://github.com/nicklasorte/itu_p2108 of the NTIA reference implementation.
[^commscope]: CommScope, VHLP6-7W, 1.8 m (6 ft) ValuLine High Performance Low Profile Antenna, 7.125-8.500 GHz, product datasheet (revised March 12, 2025), https://www.commscope.com/globalassets/digizuite/471785-p360-vhlp6-7w-4wh-d-external.pdf; radiation pattern envelope RPE 7081D, https://Commscope.com/globalassets/digizuite/46707-7081d-pdf.pdf.
[^aviat]: Aviat Networks, WTM 4000 all-outdoor radio datasheet (ANSI), https://aviat-store.aviatnetworks.com/amfile/file/download/file/299/product/15240; WTM 4100 7 GHz model W41-7H06-DP2, https://aviat-store.aviatnetworks.com/W41-7H06-DP2.
[^ptp820c]: Cambium Networks, NTIA PTP 820C Specification Sheet, Rev08152018, transmit power, receive sensitivity (30 MHz), and Ethernet throughput tables, https://www.cambiumnetworks.com/wp-content/uploads/2017/05/PTP-820C-NTIA-FIPS-Jan-2019.pdf.
[^tr02393]: F. H. Sanders, *Measurements of Pulsed Co-Channel Interference in a 4-GHz Digital Earth Station Receiver*, NTIA Report TR-02-393 (May 2002), https://its.ntia.gov/publications/download/TR-02-393.pdf.
[^tr06437]: M. Cotton, R. Achatz, J. Wepman, and R. Dalke, *Interference Potential of Ultrawideband Signals, Part 3: Measurement of Ultrawideband Interference to C-Band Satellite Digital Television Receivers*, NTIA Report TR-06-437 (February 2006), https://its.ntia.gov/publications/download/06-437.pdf; Part 1, NTIA Report TR-05-419 (February 2005), https://its.ntia.gov/publications/download/TR-05-419.pdf.
[^ldpc]: Belief-propagation decoding in impulsive interference: A. Savard et al., PIMRC 2018 and WCNC 2019, https://pro.univ-lille.fr/fileadmin/user_upload/pages_pros/anne_savard/publi/pimrc_2018.pdf; *An optimized initialization for LDPC decoding over GF(q) in impulsive noise environments*, PLOS One (2021), https://doi.org/10.1371/journal.pone.0250930.
[^tr03402]: NTIA Report TR-03-402, UWB interference to public safety P25 and analog radios (June 2003), https://its.ntia.gov/publications/download/TR-03-402.pdf.
[^jrc]: D. Fuehrer, E. Cano-Pons, and J. Fortuny-Guasch, *Interference from Low-Duty Cycle 26 GHz Automotive Short Range Radar (SRR)*, European Commission Joint Research Centre, EUR 24833 EN (2011), https://core.ac.uk/download/38621443.pdf.
[^chiani]: M. Chiani and A. Giorgetti, "Coexistence between UWB and narrow-band wireless communication systems," *Proceedings of the IEEE*, vol. 97, no. 2, pp. 231-254 (2009), doi:10.1109/JPROC.2008.2008778.
[^dvbs]: ETSI EN 300 421, *Digital Video Broadcasting (DVB); Framing structure, channel coding and modulation for 11/12 GHz satellite services* (DVB-S).
[^dvbs2]: ETSI EN 302 307-1, *Digital Video Broadcasting (DVB); Second generation framing structure, channel coding and modulation systems for Broadcasting, Interactive Services, News Gathering and other broadband satellite applications; Part 1: DVB-S2*, Table 13 (ideal Es/N0 for quasi-error-free operation, normal frames, AWGN).
[^verge]: Verge Aero, "How drone shows work: an overview" and "RTK GPS," drone show technology documentation, https://docs.verge.aero/drone-show-technology/how-drone-shows-work-an-overview and https://docs.verge.aero/drone-show-technology/gps-gnss/rtk-gps.
[^verity]: Robohub, "Micro drones swarm above Metallica" (2017), https://robohub.org/micro-drones-swarm-above-metallica/; Commercial Integrator, "Drones Over Broadway: UAVs Play Big Role in Paramour Musical" (December 6, 2016).
[^bitcraze]: Bitcraze, Loco Positioning System documentation (TWR, TDoA2, and TDoA3 modes), https://www.bitcraze.io/documentation/system/positioning/loco-positioning-system/; "First Crazyflie swarm flying with TDoA" (November 2016), https://www.bitcraze.io/2016/11/first-crazyflie-swarm-flying-with-tdoa-in-loco-positioning-sytem/.
[^ecc64]: ECC Report 64, *The protection requirements of radiocommunications systems below 10.6 GHz from generic UWB applications* (2005), Annex 1, https://docdb.cept.org/download/359.
[^swarmshare]: J. Hu et al., "SwarmShare: Mobility-Resilient Spectrum Sharing for Swarm UAV Networking in the 6 GHz Band," IEEE (2021), https://par.nsf.gov/servlets/purl/10294460.
[^ptp820chp]: Cambium Networks, PTP 820C HP datasheet (2021), receive sensitivity at BER 10⁻⁶, https://www.alliancecorporation.ca/wp-content/uploads/2026/02/Cambium-Networks-PTP-820C-HP-Datasheet.pdf.
[^slm5650b]: Comtech, SLM-5650B satellite modem datasheet (2025), https://comtech.com/wp-content/uploads/2025/05/ds-SLM5650B-13625.pdf.
[^cfr517]: 47 CFR 15.517, technical requirements for indoor UWB systems, https://www.ecfr.gov/current/title-47/chapter-I/subchapter-A/part-15/subpart-F/section-15.517.
[^itm]: NTIA Irregular Terrain Model v1.4 (https://github.com/NTIA/itm); MATLAB port at https://github.com/nicklasorte/matlab_itm (`itm_p2p_rev1`).
[^p2109]: Recommendation ITU-R P.2109, *Prediction of building entry loss*; MATLAB port at https://github.com/nicklasorte/BEL_itu_p2109 (`bel_itu_p2109_rev1`).

DRAFT//PRE-DECISIONAL
