# ECC Report 327 device densities: active or total

DRAFT//PRE-DECISIONAL

Date: 2026-12-03. Source: ECC Report 327, *Technical studies for the update of the UWB regulatory framework in the band 6.0 GHz to 8.5 GHz*, approved 1 October 2021, https://docdb.cept.org/download/3511.

## Answer

The two densities this repository used came from different rows of ECC Report 327's density chain, and only one of them is an active count.

| Value used here | What it is in ECC Report 327 | Active devices per km² per 500 MHz channel |
| --- | --- | --- |
| 7 per km², handheld outdoors | Total outdoor devices, all classes, already active and per channel (Tables 22, 25, 43) | 7 for all classes; 0.8 for the "existing regulation" portable class at 1.5 m |
| 500 per km², indoor | 2,500 indoor devices per km² (Tables 18, 41) divided by five channels, before the 1% activity factor | 5 (existing regulation); another 5 for high-power indoor at −31.3 dBm/MHz, which 47 CFR 15.517 doesn't allow |

The chain in the report:

1. Table 18 (page 55) and Table 41 (page 76), urban: indoor existing regulation 2,500 devices/km² × 1% activity = 25 simultaneously active; outdoor existing regulation 400 × 1% = 4. Table 18 prints 0.4 for this row; Table 41 prints 4, which matches 400 × 1%.
2. Section 4 text under Table 18: devices use 500 MHz channels, so "the simulation considers 1/5 of the devices per square kilometre in each channel."
3. Table 19 and Table 42: indoor active per channel = 5 (existing regulation) + 5 (higher power) = 10.
4. Table 22 and Table 43: outdoor active per channel = 0.8 existing regulation (1.5 m), 0.2 parking, 0.03 logistics, 0.0024 PACS, 4 vehicular fixed (5-10 m), 2 vehicular mobile (1.5 m); total 7. Existing-regulation devices are 11.4% of outdoor devices.
5. Table 25: the simulation uses 7 outdoor and 10 indoor active devices per km², 17 in total (Table 31). A second simulation set doubles the devices for uneven use of the five channels.
6. ECC applies a 4 dB body loss to 50% of portable outdoor and indoor devices (page 54). This repository applies none.

## Effect on the terrestrial results

Rerun with `matlab/example_ground_ecc327_rev1.m` (results in `docs/dow_results/ground_ecc327/`). U.S. rules basis: 0.8 handheld outdoors and 5 indoor active per km². The script checks that the outer-annulus mean falls by exactly 20.00 dB for 500 to 5 per km².

Worst population, 97.5th percentile of 1,000 location realizations, no clutter loss within 250 m (cautious rule):

| Criterion | Coded densities (7, 500) | ECC 327, U.S. rules (0.8, 5) | ECC 327 ×2, uneven channels |
| --- | --- | --- | --- |
| Fixed link, long-term −20 dB | at the criterion (−20.0 dB) | 5.7 dB margin | 4.6 dB margin |
| FSS, long-term −20 dB | exceeded by 4.3 dB | 2.0 dB margin | 1.1 dB margin |
| FSS, long-term −10.5 dB | 5.2 dB margin | 11.5 dB margin | 10.6 dB margin |
| FSS, short-term −6 dB | 2.4 dB margin | 8.7 dB margin | 7.8 dB margin |
| FSS, short-term −1.33 dB | 7.1 dB margin | 13.4 dB margin | 12.5 dB margin |
| Fixed link, short-term +19 dB | 31.6 dB margin | 37.4 dB margin | 36.3 dB margin |

On ECC Report 327's own densities every criterion is met at both receivers, including under the cautious short-path rule. The worst population becomes the outdoor handheld, set by the chance of one device within about 185 m of the dish.

## Remaining questions

- **Channel spread.** Both receivers sit in UWB channel 8 (7400 and 7575 MHz). ECC spreads devices evenly over five channels. If U.S. devices concentrate in fewer channels, density in a given channel goes up or down depending on which channels are used; the ×2 column is ECC's own allowance. U.S. channel-use data would settle it [CONFIRM].
- **High-power indoor.** Omitted because U.S. rules don't allow it; relevant only if the FCC NPRM adds a higher indoor limit.
- **Paper 1.** `example_station_ccny_rev1.m` section 9 also codes indoor 500 as active, so paper 1's ground baseline at the EESS station is about 20 dB high in mean.
- **Terrestrial paper.** Step 10's "densities are totals at 5% activity" row and Figure 23's last step use 25 per km²; ECC's activity factor is 1%, giving 5.
