classdef test_ecc327_studyb_rev1 < matlab.unittest.TestCase
    %TEST_ECC327_STUDYB_REV1 Checks of the ECC Report 327 Study B recreation (extended P.2108 and the Monte Carlo).

    methods (TestClassSetup)
        function add_path(tc)
            here = fileparts(mfilename('fullpath'));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(here, '..')));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(here, '..', 'ecc')));
        end
    end

    methods (Test)
        function p2108_extension_matches_port(tc)
            % From 0.25 km up, the extended loss must equal the validated port exactly.
            ground_uwb_deps_rev1(string(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))))), false, true, false);
            d = [0.25 0.5 1 3]; p = [5 50 50 95];
            tc.verifyEqual(p2108_extended_rev1(6.5, d, p), p2108_terrestrial_rev1(6.5, d, p), 'AbsTol', 1e-12);
        end

        function p2108_extension_hand_values(tc)
            % Same equations below 0.25 km (ECC Report 327 Table 35 extends P.2108 to 40 m).
            % f = 6.5 GHz, p = 50% (Q^-1 = 0): L_l = 32.460 dB;
            % d = 0.04 km: L_s = 32.98 + 23.9 log10(0.04) + 3 log10(6.5) = 2.008 dB -> L = 2.008 dB
            % d = 0.10 km: L_s = 12.519... -> L = 11.519 dB (combination with L_l)
            % d < 0.04 km: no clutter loss (0 dB).
            ground_uwb_deps_rev1(string(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))))), false, true, false);
            tc.verifyEqual(p2108_extended_rev1(6.5, [0.03 0.04 0.10], 50), [0 2.008 11.519], 'AbsTol', 2e-3);
        end

        function no_devices_no_interference(tc)
            % With every density scaled to zero there is no interference:
            % exceedance 0 in every deployment and I/N = -Inf.
            o = ecc327_studyb_rev1(density_scale = 0, n_dep = 2, n_time = 100, seed = 1);
            tc.verifyEqual(o.exceed_lt, zeros(2, 1));
            tc.verifyTrue(all(isinf(o.in_dB_p50) & o.in_dB_p50 < 0));
        end
    end
end
