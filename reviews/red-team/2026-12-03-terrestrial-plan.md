# Red team review: terrestrial UWB plan

- **Date:** 2026-12-03
- **Target:** `docs/plan_terrestrial_uwb_fs_fss_rev0.md` at nicklasorte/7GHz_UWB_NRPM@594a8ce
- **Reviewer:** independent agent (no access to the drafting reasoning); same model family as the drafter, so a human or a different model should also review before a DoW-facing version
- **Verdict:** don't ship as Rev 0; fixed in Rev 1 (`docs/plan_terrestrial_uwb_fs_fss_rev1.md`, commit a8464a1)
- **Prior review:** none for this plan (related: `2026-12-03-further-analyses-plan.md`)

DRAFT//PRE-DECISIONAL

## Summary

Rev 0 applied ITM at short-term time percentages it doesn't model, counted the activity factor twice on densities that paper 1 codes as active devices, and could return less loss than free space, against the related plan's floor rule. It also lacked a Monte Carlo design, criteria, and a regression check against paper 1.

## Findings

Each was checked by the drafter against the cited file before inclusion.

| ID | Finding | Severity | Status | Drafter's check | Fixed in Rev 1 by |
| --- | --- | --- | --- | --- | --- |
| RT-01 | ITM used at 0.00045%, 4.5×10⁻⁵%, 0.005%; no time variability on short paths; port flags percentages below about 0.1% | critical | CONFIRMED | `matlab_itm` README "below about 0.1 %"; core line 826 (abs z > 3.10) | ITM long-term only; short-term free-space-plus-clutter bound; enhancement decision for the pre-registration |
| RT-02 | Activity factor applied to densities already coded as active | major | CONFIRMED | `aggregate_drone_mc_rev4.m` line 21; `next_steps_analysis_rev1.m` line 96 | Activity once; ECC 327 check before T2 |
| RT-03 | ITM can fall below free space, against the related plan's floor rule | major | CONFIRMED (mechanism); PLAUSIBLE (size) | core line 564 clips A_ref at 0 before subtracting variability | max(ITM, free space); binding frequency logged |
| RT-04 | Monte Carlo design missing (2 million indoor devices per draw; time drawn per device) | major | CONFIRMED | Horizon arithmetic; paper 1 code draws p_time per device | Loss table; shared time draw; SM.1757 integral for outer rings; counts |
| RT-05 | No criteria, apportionment, or outcome rule | major | CONFIRMED | Plan text | Criteria table, F1 cases, outcome rule, how the ground share enters the drone verdict |
| RT-06 | Near-receiver devices decide the result; short-path rule only a sensitivity | major | PLAUSIBLE | Hand values not rerun | Both rules bracket every verdict; near-field flag |
| RT-07 | P.2108 on ITM may double count near-ground loss | major | PLAUSIBLE | P.2108 sec. 3.2 caveat | T4b free space + P.2108 reported alongside |
| RT-08 | No regression to paper 1, which used P.528, not ITM | major | CONFIRMED | `device_interference_rev1.m` line 49 | T6 regression; T3 on a common basis |
| RT-09 | Fixed 17 dB building loss hides the P.2109 spread | major | PLAUSIBLE | Hand calculation not rerun | P.2109 per-device draw from `BEL_itu_p2109` |
| RT-10 | Tests weak (envelope test can't fail; no hand values) | major | CONFIRMED | itu_p2108 test file has 12 cases | Explicit values (109.83, 110.04, 97.79 dB recomputed; 32.17 and 24.79 dB from the reviewer, to be verified when the test runs), floor, continuity, step tests |
| RT-11 | Upper floors, body loss, main-beam band, elevated devices missing | minor-major | PLAUSIBLE | Plan text | Upper-floor scenario; body-loss sensitivity; main-beam band; T5 |
| RT-12 | Peak and in-packet power, time base, channel 9 skirt, single-device activity rule missing | minor | CONFIRMED | 15.519(e) via reviewer | Added |
| RT-13 | P.2108-2 is current; suburban not separated | minor | CONFIRMED (reviewer fetched) | Not re-fetched | Citation updated; suburban densities |

## Opposing filer and hardest questions

The strongest DoW rebuttal: clutter credit plus flat-earth ITM loss at the device end, short-term numbers from a model with no anomalous propagation, real towers seeing into neighborhoods in the main beam, a disputed active density, and a building loss with no spread. Rev 1 answers each: ITM long-term only with a free-space floor, a free-space short-term bound, T5 for elevated line-of-sight devices, activity applied once after checking ECC 327, and P.2109 draws.

| Question | Rev 0 | Rev 1 |
| --- | --- | --- |
| What does ITM return at 4.5×10⁻⁵% on a 2 km path? | Not answered | Not used there; bound instead |
| Are 7 and 500 per km² active or total? | Not answered | Coded active; checked against ECC 327 before T2 |
| Does P.2108 on ITM double count? | Not answered | T4b reported alongside |
| How many iterations; how is time correlated? | Not answered | Monte Carlo design section |
| Which ground result would change the drone verdict? | Not answered | Ground share subtracted from the allowance the drones are judged against |

## Checks run

| Check | Result |
| --- | --- |
| ITM time convention (reliability r = loss not exceeded r% of time) | Confirmed (reviewer; drafter checked monotone loss in README tests) |
| mdvar 13 removes location variability | Confirmed |
| Free-space values | 109.83, 110.04, 97.79 dB (drafter recomputed) |
| Radio horizons (4/3 earth) | 35.6 km fixed link, 25.7 km FSS (reviewer) |

## Not run

MATLAB wasn't available to the reviewer: ITM A_ref at 1 km, the 1 km continuity, and the P.2108 hand values weren't run; they are tests in Rev 1. ECC Report 327 densities, activity factors, and body loss, and ITU-R Report P.2402, weren't fetched.

## Refuted

8 candidate findings dropped (time convention, mdvar meaning, ITM/P.2108 location double count, 7.4 GHz outside ITM, 1.5 m height caution, the 15.519 EIRP, P.2108-2 equation change, the earth station above clutter being non-conservative).

## Lessons

Second review today that found a criterion or input inherited from earlier work without checking (ECC 251 vs ECC 327; active vs total density). Proposed rule for plans: every density, activity factor, and criterion carries a "checked against source text" flag before a run uses it.

DRAFT//PRE-DECISIONAL
