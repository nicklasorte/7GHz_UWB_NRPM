classdef test_ground_path_loss_rev1 < matlab.unittest.TestCase
    %TEST_GROUND_PATH_LOSS_REV1 Hand-worked checks of the ground-device path loss (ITM flat + P.2108).
    %   Device at 1.5 m, receiver at 55 m, 7400 MHz unless noted.
    %   Dependencies are sibling clones: matlab_itm, itu_p2108, BEL_itu_p2109.

    methods (TestClassSetup)
        function add_path(tc)
            here = fileparts(mfilename('fullpath'));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(here, '..')));
        end
    end

    methods (Test)
        function free_space_at_1km(tc)
            % slant = sqrt(1000^2 + 53.5^2) = 1001.43 m; FSL = 32.45 + 20log10(7400) + 20log10(1.00143) = 109.842 dB
            L = ground_path_loss_rev1(1, 7400, 55, 20, 50, model = "fs", clutter = false);
            tc.verifyEqual(L, 109.842, 'AbsTol', 0.01);
        end

        function free_space_7575(tc)
            % FSS: receiver 25 m; slant = sqrt(1000^2 + 23.5^2) = 1000.28 m; FSL = 110.04 + 0.002 = 110.04 dB
            L = ground_path_loss_rev1(1, 7575, 25, 20, 50, model = "fs", clutter = false);
            tc.verifyEqual(L, 110.04, 'AbsTol', 0.01);
        end

        function free_space_below_1km_with_itm(tc)
            % ITM is valid from 1 km; below it the model falls back to free space:
            % 0.5 km: slant 502.85 m, FSL = 103.81 + 20log10(1.0057) = 103.86 dB
            L = ground_path_loss_rev1(0.5, 7400, 55, 20, 50, model = "itm", clutter = false);
            tc.verifyEqual(L, 103.86, 'AbsTol', 0.01);
        end

        function itm_never_below_free_space(tc)
            % Floor rule: max(ITM, free space) at every distance and time percentage
            d = logspace(0, log10(35), 25)';
            t = [0.005 0.00045 20 50];
            Li = ground_path_loss_rev1(d, 7400, 55, t, 50, model = "itm", clutter = false);
            Lf = ground_path_loss_rev1(d, 7400, 55, t, 50, model = "fs", clutter = false);
            tc.verifyGreaterThanOrEqual(Li - Lf, -1e-9);
        end

        function continuity_at_1km(tc)
            % The step from free space (just below 1 km) to ITM (at 1 km) is under 3 dB
            a = ground_path_loss_rev1(0.999, 7400, 55, 20, 50, model = "itm", clutter = false);
            b = ground_path_loss_rev1(1.0, 7400, 55, 20, 50, model = "itm", clutter = false);
            tc.verifyLessThan(abs(b - a), 3);
        end

        function p2108_at_1km(tc)
            % P.2108 sec. 3.2, 7.4 GHz, 1 km: L_l = 32.677, L_s = 35.588 -> 50%: 32.17 dB;
            % sigma_cb = 4.488 dB -> 5%: 32.17 - 1.645 * 4.488 = 24.79 dB
            L0 = ground_path_loss_rev1(1, 7400, 55, 20, [50; 5], model = "fs", clutter = false);
            L1 = ground_path_loss_rev1(1, 7400, 55, 20, [50; 5], model = "fs", clutter = true);
            tc.verifyEqual(L1 - L0, [32.17; 24.79], 'AbsTol', 0.02);
        end

        function short_path_rules(tc)
            % Below 0.25 km: rule "none" adds no clutter; rule "hold" adds the 0.25 km loss:
            % L_s(0.25) = 32.98 + 23.9 log10(0.25) + 3 log10(7.4) = 21.199 -> 50%: 21.19 dB
            L0 = ground_path_loss_rev1(0.2, 7400, 55, 20, 50, model = "fs", clutter = false);
            Ln = ground_path_loss_rev1(0.2, 7400, 55, 20, 50, model = "fs", clutter = true, short_rule = "none");
            Lh = ground_path_loss_rev1(0.2, 7400, 55, 20, 50, model = "fs", clutter = true, short_rule = "hold");
            tc.verifyEqual(Ln - L0, 0, 'AbsTol', 1e-12);
            tc.verifyEqual(Lh - L0, 21.19, 'AbsTol', 0.02);
        end

        function building_entry_loss_added(tc)
            % P.2109 traditional building, median, near-horizontal path: about 17 dB at 7.4 GHz
            L0 = ground_path_loss_rev1(10, 7400, 55, 20, 50, model = "fs", clutter = false);
            Lb = ground_path_loss_rev1(10, 7400, 55, 20, 50, model = "fs", clutter = false, building = "traditional", bel_p = 0.5);
            tc.verifyGreaterThan(Lb - L0, 15);
            tc.verifyLessThan(Lb - L0, 19);
        end

        function output_shape(tc)
            % distances down the rows, time percentages across the columns
            L = ground_path_loss_rev1([1; 2; 3], 7400, 55, [20 50], 50, model = "fs");
            tc.verifySize(L, [3 2]);
        end

        function unknown_model_errors(tc)
            tc.verifyError(@() ground_path_loss_rev1(1, 7400, 55, 20, 50, model = "p452"), ...
                'MATLAB:validators:mustBeMember');
        end
    end
end
