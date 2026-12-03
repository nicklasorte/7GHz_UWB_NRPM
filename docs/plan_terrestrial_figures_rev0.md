---
title: "Plan: ten figures for the terrestrial UWB working paper"
subtitle: "Rev 0 — DRAFT//PRE-DECISIONAL"
date: "December 3, 2026"
---

DRAFT//PRE-DECISIONAL

A step-by-step walk through terrestrial UWB devices into the fixed link and the FSS earth station, one figure per step. Data: `matlab/example_ground_figures_rev1.m` (writes `docs/dow_results/ground_fig/`). Figures: `matlab/viz/tg01`-`tg10`, written to `docs/figures/ground/`. Paper: `docs/working_paper_terrestrial_uwb_rev0.md`.

| # | Figure | Takeaway it tests | Check |
| --- | --- | --- | --- |
| 1 | Geometry: side views of both receivers and a device at 1.5 m | Where a ground device sits relative to each beam | Heights and angles from `uwb_fs_fss_params_rev1` |
| 2 | Receiver gain toward a ground device against distance, on azimuth and 90° off | The fixed link sees ground devices in its main beam beyond about 4 km; the FSS dish never does | Gain at 10 km on azimuth within 3 dB of 40.1 dBi (test) |
| 3 | Basic loss: ITM over flat terrain against free space (50%, 20%, 0.005%) | ITM adds loss only near the radio horizon | ITM never below the floor (test) |
| 4 | P.2108 clutter loss against distance (5, 50, 95% of locations), both short-path rules | Clutter is the largest loss, and undefined below 0.25 km | 32.17 dB at 1 km, 50% (test) |
| 5 | P.2109 building entry loss CDF (traditional, thermally efficient; 0° and 30°) | Indoor devices add a wide spread, median about 17 dB | Median within 15-19 dB (test) |
| 6 | Link budget waterfall: one device at 1 km on azimuth, both receivers | How each term moves I/N | Sum of steps equals the computed I/N |
| 7 | Plan view: single-device I/N around each receiver, criterion contours | Exceedance is confined to the azimuth and the nearest devices | Contour levels from the criteria table |
| 8 | Cumulative share of the aggregate against distance, both rules | Devices within 250 m dominate under the no-clutter rule | Share reaches 1 at the outer radius |
| 9 | Aggregate CDFs over location realizations against every criterion | Which populations reach which criterion | Percentiles match `ground_aggregate.csv` style results |
| 10 | Sensitivity tornado and verdict margins | The short-path rule and the density basis decide the answer | Base values match figure 9 |

FSS criteria include, as specified by Nick on December 3, 2026: I/N −10.5 dB not exceeded more than 20% of the time (80%), and I/N −6 dB not exceeded more than 0.03% of the time (99.97%) [CONFIRM: source document], beside −20 dB at 20% and −1.33 dB at 0.005%.

DRAFT//PRE-DECISIONAL
