classdef test_f1245_gain_rev1 < matlab.unittest.TestCase
    %TEST_F1245_GAIN_REV1 Hand checks of the ITU-R F.1245-3 average pattern (recommends 2.1.1 and 2.2.1).

    methods (TestClassSetup)
        function add_path(tc)
            here = fileparts(mfilename('fullpath'));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(here, '..')));
        end
    end

    methods (Test)
        function small_dish_branch(tc)
            % ECC Report 327 Table 34: 1.8 m, 6500 MHz, Gmax 38.7 dBi.
            % lambda = 299.792458/6500 = 0.046122 m, D/lambda = 39.027 (<= 100: recommends 2.2.1)
            % phi = 0:  38.7
            % phi = 1:  38.7 - 2.5e-3*(39.027*1)^2 = 38.7 - 3.8078 = 34.8922   (phi_m = 1.8356 deg, below)
            % G1 = 2 + 15 log10(39.027) = 25.870; phi_m = (20/39.027) sqrt(38.7 - 25.870) = 1.8356 deg
            % phi = 10: 39 - 5 log10(39.027) - 25 log10(10) = 39 - 7.9567 - 25 = 6.0433
            % phi = 90: -3 - 5 log10(39.027) = -10.9567
            g = f1245_gain_rev1([0 1 10 90], 1.8, 6500, 38.7);
            tc.verifyEqual(g, [38.7 34.8922 6.0433 -10.9567], 'AbsTol', 2e-3);
        end

        function large_dish_branch(tc)
            % 3.0 m at 7500 MHz, Gmax 45 dBi: lambda = 0.039972 m, D/lambda = 75.05 -> still <= 100.
            % Use 6.0 m at 7500 MHz instead: D/lambda = 150.10 (> 100: recommends 2.1.1), Gmax 50 dBi.
            % G1 = 2 + 15 log10(150.10) = 34.643; phi_m = (20/150.10) sqrt(50 - 34.643) = 0.52215 deg
            % phi_r = 12.02 * 150.10^-0.6 = 0.59008 deg
            % phi = 0.55 (between phi_m and phi_r): G1 = 34.643
            % phi = 5:   29 - 25 log10(5) = 11.526
            % phi = 100: -13
            g = f1245_gain_rev1([0.55 5 100], 6.0, 7500, 50);
            tc.verifyEqual(g, [34.643 11.526 -13], 'AbsTol', 2e-3);
        end
    end
end
