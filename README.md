# 7GHz_UWB_NRPM

Analysis of drone-borne IEEE 802.15.4 HRP UWB, channel 9 (7737.6-8236.8 MHz), into federal space-to-Earth receivers: NASA EESS (8025-8400 MHz) and JPSS/MetSat (7750-7900 MHz). Supports review of the FCC UWB modernization NPRM, ET Docket No. 26-245.

DRAFT//PRE-DECISIONAL. Public sources only.

## Start here

- [Working paper, Rev 1 (Markdown)](docs/working_paper_uwb_ch9_eess_rev1.md), also as `docs/working_paper_uwb_ch9_eess_rev1.docx`: adds a New York City station example, FAA-based drone density, confidence intervals, both time bases, the validated P.2108 clutter model, and intermediate calculations for NASA review
- [Working paper, Rev 0](docs/working_paper_uwb_ch9_eess_rev0.md)
- [Assumptions register and NASA red-team review](docs/assumptions_and_red_team_rev0.md), also as `.docx`
- [Results](docs/results.md), including the next-steps analysis (P.528, real passes, ground UWB baseline, mitigations, risk)
- [Next-steps results addendum](docs/next_steps_results_rev0.md)
- Agreement path with NASA: [joint assumptions agreement](docs/joint_assumptions_agreement_rev0.md), [pre-registration protocol](docs/preregistration_protocol_rev0.md), [NTIA ITS test plan](docs/its_test_plan_rev0.md)
- [Problem map](docs/problem_map.md)
- [Sources](docs/sources.md)

## Headline numbers

| Question | Answer |
| --- | --- |
| Free-space distance for one main-beam drone to reach the long-term criterion | 42 km (NASA NEN 11.3 m), 37 km (Landsat 10 m), 6 km (JPSS HRD 3 m) |
| Where a 400 ft drone can actually be on boresight | Within 1.28 km (5° pass) or 0.48 km (13° pass) |
| Excess there | 30 dB (NEN), 29 dB (Landsat), 13 dB (JPSS) at 5° |
| Single hovering drone, real antenna pattern, 121.92 m | 1.7 km separation at 5° pointing |
| Aggregate geofence for the short-term criterion | 0.3 km at 0.1 active drones/km², 1.3 km at 1/km² |
| Combined NASA-skeptic case, single drone at 243.84 m | 5.4 km separation at 5° pointing |
| With P.528 and real pass statistics, geofence for the short-term criterion | None at 0.1 active drones/km²; 0.4 km (WG1) and 0.2 km (AS1) at 1/km² |

## MATLAB (R2025b)

```matlab
cd matlab
simplified_main_beam_rev1      % bounding LOS main-beam distances + pulse metrics
main_uwb_ch9_eess_rev1         % single-entry and aggregate Monte Carlo (about 5 minutes)
red_team_sensitivity_rev1      % NASA-skeptic sensitivity cases for NEN WG1 (Wallops)
next_steps_analysis_rev1       % P.528 loss, SGP4 pass statistics, ground UWB baseline, mitigation menu, risk (about 15 minutes)
example_station_ccny_rev1      % site example: CCNY NOAA-CREST 2.4 m X-band station, New York City (about 20 minutes)
runtests('tests/test_uwb_eess_rev1.m')
```

| File | Purpose |
| --- | --- |
| `uwb_eess_params_rev1.m` | All inputs, each with its source or a TODO |
| `victim_systems_rev1.m` | JPSS HRD, generic NASA NEN, and Landsat receive parameters |
| `victim_systems_rev2.m` | Adds NEN AS1 (Fairbanks) and WG1 (Wallops) from the NEN Users' Guide |
| `red_team_sensitivity_rev1.m` | One-at-a-time and combined skeptic cases |
| `p528_loss_table_rev1.m` | Cached ITU-R P.528-5 loss table and interpolant (needs [itu_p528](https://github.com/nicklasorte/itu_p528) cloned next to this repo) |
| `pass_statistics_rev1.m` | Dish pointing time series from SGP4 passes (Aqua, Terra, Landsat 8/9) |
| `aggregate_drone_mc_rev2.m` | Monte Carlo with P.528 loss, random time percentage per device, real pointing, and device populations |
| `aggregate_drone_mc_rev3.m` | Same model as rev2, about 1.6 times faster (Threefry generator, cheaper geometry), optional parfor |
| `single_entry_p528_rev1.m` | Single-drone separation with P.528 loss |
| `p2108_terrestrial_clutter_rev1.m` | Superseded: early P.2108 sec. 3.2 reconstruction (caps distance at 2 km); rev4 uses the validated itu_p2108 port |
| `next_steps_analysis_rev1.m` | Runs the next-steps analysis |
| `example_station_ccny_rev1.m` | Site example at CCNY, New York City: passes, link budget, single-drone map, FAA density, aggregate with 95% intervals and a 20 dB apportionment sensitivity, footprint check, time-basis graph, ground baseline, clutter swap, ECC Report 327 calibration, and AirTag checks; outputs in `output/ccny/`, with a copy of the published run in `docs/ccny_results/` |
| `example_bridge_rev1.m` | Barbell analysis at NEN WG1 Wallops (NASA) and CCNY: boresight worst case, normal conditions, the bridge between them, crossing budget, and ranking chart; outputs in `output/bridge/`, published copy in `docs/bridge_results/` |
| `beam_dwell_rev1.m` | How long the tracking beam stays on a hovering drone placed on boresight, from SGP4 pass samples |
| `region_chord_rev1.m` | Area, perimeter, and mean chord of a single-drone exceedance region |
| `crossing_budget_rev1.m` | Turns the short-term allowance into allowed drone density, dwell per crossing, and crossings per year |
| `bridge_steps_rev1.m`, `bridge_chart_rev1.m` | Bridge table and waterfall chart from the worst case to normal conditions |
| `tornado_chart_rev1.m` | Ranking chart of what moves the result |
| `aggregate_drone_mc_rev4.m` | Monte Carlo with the validated P.2108 port (needs [itu_p2108](https://github.com/nicklasorte/itu_p2108) next to this repo), pattern by antenna size, and confidence intervals |
| `device_interference_rev1.m` | Per-device link physics shared by the Monte Carlo and the footprint check |
| `exceedance_footprint_rev1.m` | Single-device exceedance area and the Poisson cross-check |
| `mc_tail_ci_rev1.m` | Order-statistic and Clopper-Pearson 95% intervals |
| `drone_density_faa_rev1.m` | Active UWB drone density from FAA 2025 flight hours and Census population |
| `link_budget_walkthrough_rev1.m` | Single-drone link budget, one row per step, with sources |
| `es_gain_rev1.m`, `f699_gain_rev1.m` | Earth station pattern by size: SA.509-3, or F.699-5 for D/lambda <= 100 |
| `ecc327_consistency_rev1.m` | Calibration against ECC Report 327 (Tables 62 and 65 replicas) and consistency runs with this paper's stations |
| `uwb_power_in_band_rev1.m` | UWB EIRP in a victim bandwidth (IEEE mask or FCC envelope) |
| `uwb_pulse_metrics_rev1.m` | Average, in-packet, and peak power; noise-like vs. pulse-resolved |
| `main_beam_distance_rev1.m` | Free-space boresight distance and the height needed to be on boresight |
| `sa509_gain_rev1.m` | ITU-R SA.509-3 single- and multiple-entry patterns |
| `air_to_ground_geometry_rev1.m` | Slant range, elevation, and horizon on a 4/3 Earth |
| `uwb_to_es_interference_rev1.m` | Single-drone link budget |
| `single_entry_separation_rev1.m` | Separation sweep for one drone |
| `aggregate_drone_mc_rev1.m` | Poisson Monte Carlo aggregate vs. geofence radius |
| `required_exclusion_radius_rev1.m` | Smallest passing radius |
| `eess_criteria_rev1.m` | ITU-R SA.1026-5 / SA.1027-6 criteria lookup |

## Figures for the barbell analysis

The 10 figures in Working Paper Rev 1.1 are in `docs/figures/viz/` (PNG, PDF, alt text). The plan is in `docs/dataviz_plan_rev0.md`.

- Python figures 1, 2, 6, 7, 8, 9, and 10: `pip install -r python/viz/requirements.txt`, then `python python/viz/run_all.py` from the repository root.
- MATLAB figures 3, 4, and 5: `matlab -batch "run('matlab/viz/run_all_viz_rev1.m')"`. Requires `itu_p528` cloned next to this repository.

Every figure reads its numbers from `docs/bridge_results/`, written by `matlab/example_bridge_rev1.m`.

## Paper 2: FSS earth stations and fixed P-P links (DoW concerns)

- Plan: `docs/plan_dow_fss_fs_rev0.md`. Working paper: `docs/working_paper_uwb_fs_fss_rev0.md` and `.docx`.
- ECC recreation: `matlab -batch "run('matlab/ecc/example_ecc_recreate_rev1.m')"`, writing `docs/ecc_recreate/`. Requires `nicklasorte/matlab_itu_p452` (set `MATLAB_P452_DIR` and `MATLAB_P452_ITM_DIR`) and `itu_p2108` next to this repository.
- Crossing figures: `matlab/viz/viz11_fs_crossing_rev1.m` (fixed link) and `matlab/viz/viz12_fss_crossing_rev1.m` (FSS earth station), writing `docs/dow_results/` and `docs/figures/viz/`.
- Adaptive modulation: `matlab/acm_select_rev1.m` with the Cambium PTP 820C NTIA mode table in `uwb_fs_fss_params_rev1.m`; `matlab/viz/viz13_fs_acm_rev1.m` writes `docs/dow_results/acm_*.csv`.
- Pulsed UWB and FEC: `uwb_hrp_fs_rx_rev1.m` (real 802.15.4z HRP waveform through the victim receiver filter), `pulsed_vs_gaussian_ser_rev1.m` (uncoded penalty over equal-power Gaussian noise), `fec_pulsed_dvbs_rev1.m` (DVB-S RS + Viterbi chain, also recreates NTIA TR-02-393); run `matlab/example_pulsed_uwb_rev1.m`, figure `matlab/viz/viz14_pulsed_fec_rev1.m`, results in `docs/dow_results/pulsed/`.
- Drone approach: `matlab/fs_drone_approach_rev1.m` (I/N at the fixed-link receiver for any drone position) and `matlab/viz/viz15_fs_approach_rev1.m` (flying in along and across the link, with ACM); results in `docs/dow_results/approach_*.csv`.
- DVB-S2 LDPC: `matlab/ldpc_pulsed_dvbs2_rev1.m` (LDPC with blanking and two noise estimators, validated against EN 302 307-1 Table 13); run `matlab/example_ldpc_uwb_rev1.m` (about 20 minutes), figure `matlab/viz/viz16_ldpc_rev1.m`, results in `docs/dow_results/ldpc/`.
- Terrestrial UWB devices: `matlab/ground_path_loss_rev1.m` (ITM over flat terrain with a free-space floor, P.2108 clutter, P.2109 building loss; needs sibling clones of nicklasorte/matlab_itm, itu_p2108, and BEL_itu_p2109), `ground_victim_interference_rev1.m`, `ground_aggregate_rev1.m`; run `matlab/example_ground_uwb_rev1.m`, figure `matlab/viz/viz17_ground_uwb_rev1.m`, results in `docs/dow_results/ground/`.
- Terrestrial UWB working paper: `docs/working_paper_terrestrial_uwb_rev0.md` and `.docx`, ten step-by-step figures (`matlab/viz/tg01`-`tg10`, written to `docs/figures/ground/`) from `matlab/example_ground_figures_rev1.m` (data in `docs/dow_results/ground_fig/`); the paper's numbers are filled from the data by `tools/build_terrestrial_paper_rev1.py`. Step 9 is split into five figures (`tg09a`-`tg09e`, one per receiver and criterion). Ten plain-language, slide-ready figures (`matlab/viz/nv01`-`nv10`, data from `matlab/example_ground_plain_data_rev1.m`) each write a data-driven headline to `<stem>.headline.txt`, which the generator uses as the figure's takeaway. Run any figure script with `run_figure_rev1` so it can't overwrite the caller's workspace. Rev 2 of the paper (`tools/build_terrestrial_paper_rev2.py`, template `tools/terrestrial_paper_template_rev2.md`) numbers figures automatically and adds: one figure per receiver for every step (`tg01`-`tg10` `_fs`/`_fss`), the antenna patterns (`tg02p`), paper 2's Figure 7 split by receiver (`tg00`), a worst-case assumptions table, the ECC Report 327 density check (`matlab/example_ground_ecc327_rev1.m`, note `docs/ecc327_density_note_rev1.md`), the I/N-to-link-performance rungs for ground devices (`matlab/example_ground_link_rev1.m`, figures `lp_link_rev1.m`), and earlier CEPT studies with a recreation of ECC Report 327 Study B (`matlab/ecc/ecc327_studyb_rev1.m`, `f1245_gain_rev1.m`, `p2108_extended_rev1.m`; results `docs/ecc_recreate/ecc327_studyb.csv`).
