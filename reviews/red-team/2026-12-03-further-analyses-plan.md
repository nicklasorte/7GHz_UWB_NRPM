# Red team review: further-analyses plan for FSS earth stations and fixed links

- **Date:** 2026-12-03
- **Target:** `docs/plan_no_interference_case_rev0.md` at nicklasorte/7GHz_UWB_NRPM@ceeb14f (branch dev-plan-evidence)
- **Reviewer:** independent agent (no access to the drafting reasoning). Same model family as the drafter, so a human or a different model should also review before this goes to DoW or leadership.
- **Verdict:** don't ship as Rev 0; fixed in Rev 1 (`docs/plan_further_analyses_fs_fss_rev1.md`, commit a0445b9)
- **Prior review:** none

DRAFT//PRE-DECISIONAL

## Summary

Rev 0 said it was a test but mostly wasn't one: 13 of 15 decision rules had no threshold or outcome, the framing (file name, conditions-only deliverable, one-sided conservatism table) read as advocacy, and the fixed-link short-term criterion was 10 times looser than ECC Report 327. The last point also affects the approved paper 2.

## Findings

Each finding was verified by the drafter against the cited file or source before inclusion (verification noted).

| ID | Finding | Severity | Status | Fixed in Rev 1 by |
| --- | --- | --- | --- | --- |
| RT-01 | Decision rules not operational; no rule for combining results | critical | CONFIRMED (plan text) | One outcome rule (95% interval vs threshold), verdict logic, core set |
| RT-02 | Framing presumes the outcome: file name, conditions-only deliverable, one-sided table, no joint freezing | critical | CONFIRMED (plan text) | Renamed; three verdicts incl. recommending against; two-sided table; NTIA-DoW signed pre-registration with amendment log |
| RT-03 | Fixed-link short-term 0.00045% (ECC 251) vs 4.5×10⁻⁵% (ECC 327 sec. 4.1.2), possibly per month | major | CONFIRMED for the value (`plan_dow_fss_fs_rev0.md` line 303 records it); PLAUSIBLE for the month basis (not fetched) | Both run; stricter decides; paper 2 open item |
| RT-04 | No apportionment of the criterion; no ground-UWB baseline | major | CONFIRMED (paper 1 line 460 calls it the largest lever) | F1 (0/10/20 dB), F2 |
| RT-05 | Relaxations without matching worse cases (9 m dish, −111.5 dBm/MHz, 48.6 dBi, several radios, in-packet +7.3 dB) | major | CONFIRMED (repo sources) | Two-sided table; W set as core |
| RT-06 | "Better" labels wrong for B4 (elevation can be below 10°), B5 (P.452 Es term gives less than free-space loss below 50%), C2 (ACM margin 1-2 dB) | major | CONFIRMED (5.33° at 45°N, 70° longitude difference recomputed; `p452_core.m` line 108; −5.87 dB recomputed) | Relabeled Either; free-space floor; margin sweep |
| RT-07 | B3 percentile wrong for fixed link; Monte Carlo too small; no reference density | major | CONFIRMED (recomputed 2.2 M and 22 M iterations) | Percentile per criterion; iteration minimum; three frozen densities |
| RT-08 | Activity factors are ground-use proxies; ECC Decision (06)04 excludes flying models; continuous positioning use ignored | major | CONFIRMED (research note lines 25, 32) | Labeled proxies; continuous branch; packet-length sweep |
| RT-09 | D1 points to an EESS-only test plan | major | CONFIRMED (`its_test_plan_rev0.md` title and objective) | FS/FSS annex first |
| RT-10 | Channel 9 skirt gives no attenuation above 7662.7 MHz, so "channel 9 only" doesn't protect the upper downlink band | major | CONFIRMED for arithmetic; IEEE 802.15.4-2020 dBr levels not verified | A4 as function of victim frequency; E2 caveat |
| RT-11 | Apportionment of error objectives is in ITU-R F.1094, not F.1668; threshold open | major | PLAUSIBLE (reviewer read F.1094-1; not re-fetched) | F.1094 cited; frozen in pre-registration |
| RT-12 | 3 dB polarization loss uncited; ECC 327 uses 0 dB single-entry | minor | PLAUSIBLE (ECC 327 Table 13 not re-fetched) | 0 dB single-entry; ECC 302 value for aggregate [CONFIRM] |
| RT-13 | Measured-EIRP relaxation is only 0.54 dB | minor | CONFIRMED (paper 1) | Stated as small; limit stays base case |
| RT-14 | BCH counts errors in N_bch bits, not the 64,800-bit frame | minor | CONFIRMED | Reworded |
| RT-15 | C3 lacks validation and covers only one distance | minor | PLAUSIBLE | Validate against 40.1 dBi first; apply to all cases inside 160 m |
| RT-16 | Remote ID doesn't enforce geofences; ACM-capable modem claim uncited | minor | PLAUSIBLE | Reworded |

## Opposing filer and hardest questions

Strongest DoW rebuttal from public sources: CEPT doesn't permit UWB in flying models; ECC 327 protects fixed links at 4.5×10⁻⁵%; S.1432's 1% covers all other sources; certified devices may sit at the limit with in-packet power above the average; DoW terminals can be larger, quieter, and lower in elevation; ACM links run with little margin; inspection and hovering drones aim at the sites; a conditions-only deliverable has already decided.

Rev 1 addresses each: two short-term criteria, apportionment cases, the limit as base case with +7.3 dB in-packet in the W set, larger dishes and low elevation in W, the C2 margin sweep, hovering and inspection classes in B1, and a verdict that can recommend against drone UWB.

| Question | Rev 0 | Rev 1 |
| --- | --- | --- |
| Why credit measured EIRP and duty cycle when a certified device may sit at the limit? | Not answered | Limit is the base case; credits are labeled sensitivities |
| What share of the criterion does drone UWB get? | Not answered | F1, frozen jointly |
| What about larger, lower-noise, low-elevation DoW terminals? | Not answered | W set |
| Who freezes the rules, and does DoW sign before runs? | Not answered | Signed pre-registration with amendment log |
| What result leads to recommending against drone UWB, and how do results combine? | Not answered | Verdict logic |

## Checks run

| Check | Result |
| --- | --- |
| 2D²/λ at 7400 MHz, D = 1.8 m | 159.95 m, matches |
| Channel 9 offsets and mask breakpoints | 587.2 MHz (7400), 412.2 MHz (7575); breakpoints 7662.7 and 7587.8 MHz |
| GEO elevation at 35°N and 45°N, 70° longitude difference | 7.65° and 5.33° (drafter recomputed) |
| ECC 327 4.5×10⁻⁵% fixed-link short-term | Recorded in `plan_dow_fss_fs_rev0.md` line 303 (drafter checked) |
| P.452 Es term sign below 50% | Negative (`matlab_itu_p452/private/p452_core.m` line 108, drafter checked) |
| ITS test plan scope | EESS demodulators, channel 9 only (drafter checked) |
| Monte Carlo sample sizes for fixed-link tails | 2.2 M and 22 M (drafter recomputed) |
| 1 dB ACM margin → I/N | −5.87 dB (drafter recomputed) |

## Not run

- Reviewer calibration with planted errors (the target is a plan, not a leadership product; run before a DoW-facing version).
- ECC Report 327 sec. 5.2.2 month basis, ECC Report 302 polarization value, IEEE 802.15.4-2020 final mask levels, F.1094 current edition, Part 89 text: not re-fetched; marked [CONFIRM] in Rev 1.
- A numerical near-field run (C3).

## Refuted

10 candidate findings dropped (2D²/λ, the 587 MHz offset, BCH t = 12, C3 tool feasibility, FCC test reports as a source, paper 1 density, NPRM paragraphs, 15.519 limit, C4's +5 dB basis, A3's label).

## Lessons

The FSS short-term (paper 2) and this plan both inherited ECC 251's fixed-link value without checking the newer UWB-specific ECC 327 value. Proposed rule: when two cited reports give different criteria for the same receiver, both are listed and the choice is justified in the text.

DRAFT//PRE-DECISIONAL
