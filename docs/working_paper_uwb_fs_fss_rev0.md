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
| Radio | All-outdoor, mounted directly on the antenna | Aviat WTM 4100, 7 GHz (part W41-7H06-DP2)[^aviat] |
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

# Scope and limitations

- **One drone at a time.** The aggregate Monte Carlo analysis in the plan isn't in this revision.
- **Co-channel only.** The drone's emission is assumed to fill the victim's reference bandwidth (both receivers here are inside channel 8). The channel 9 skirt into 7250-7737.6 MHz isn't computed.
- **Free space and worst-case pointing.** The UWB antenna is isotropic at the limit, and the receiver points its boresight along the link or azimuth. There is no clutter or terrain shielding.
- **Generic geometry.** The fixed link is a smooth-earth example with commercial equipment, not a federal assignment. The FSS earth station is ECC's receiver, not a U.S. military terminal.
- **Antenna pattern.** The fixed-link pattern is the ITU-R F.699 envelope, not the CommScope radiation pattern envelope. F.699 puts the back lobe at −6.5 dBi; the datasheet's 67 dB front-to-back ratio implies about −27 dBi. The steps visible in Figures 1 and 2 are where these envelope patterns change form.

# Open items

- IEEE Std 802.15.4-2020 channel 8 center frequency and the transmit mask breakpoints.
- Whether DoW uses its own short-term criterion for FSS earth stations.
- Whether a public, cleared source of U.S. military X-band terminal parameters exists (for example, MIL-STD-188-164).
- The CommScope radiation pattern envelope (RPE 7081D) in machine-readable form, to replace the F.699 envelope.
- The FSS recreation gap for the 1.2 m dish and the main-beam distances: ECC's own inputs or code, or P.452-16 and P.2108-0, would settle it.
- Aggregate drones, the channel 9 skirt, and the U.S. allocation rows for 7125-8500 MHz (NTIA Manual, Chapter 4), as in the plan.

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
[^p2108]: Recommendation ITU-R P.2108-1, section 3.2; MATLAB port at https://github.com/nicklasorte/itu_p2108 of the NTIA reference implementation.
[^commscope]: CommScope, VHLP6-7W, 1.8 m (6 ft) ValuLine High Performance Low Profile Antenna, 7.125-8.500 GHz, product datasheet (revised March 12, 2025), https://www.commscope.com/globalassets/digizuite/471785-p360-vhlp6-7w-4wh-d-external.pdf; radiation pattern envelope RPE 7081D, https://Commscope.com/globalassets/digizuite/46707-7081d-pdf.pdf.
[^aviat]: Aviat Networks, WTM 4000 all-outdoor radio datasheet (ANSI), https://aviat-store.aviatnetworks.com/amfile/file/download/file/299/product/15240; WTM 4100 7 GHz model W41-7H06-DP2, https://aviat-store.aviatnetworks.com/W41-7H06-DP2.

DRAFT//PRE-DECISIONAL
