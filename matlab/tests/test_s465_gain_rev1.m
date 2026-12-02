classdef test_s465_gain_rev1 < matlab.unittest.TestCase
    %TEST_S465_GAIN_REV1 Hand-worked checks of the ITU-R S.465-6 earth station pattern.

    methods (TestClassSetup)
        function add_path(tc)
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(fileparts(mfilename('fullpath')), '..')));
        end
    end

    methods (Test)
        function sidelobe_at_10_deg(tc)
            % 32 - 25*log10(10) = 7 dBi (S.465-6, phi_min <= phi < 48 deg)
            tc.verifyEqual(s465_gain_rev1(10, 3, 7500, 0.6), 7, 'AbsTol', 1e-12);
        end

        function backlobe_at_60_deg(tc)
            % -10 dBi for 48 <= phi <= 180 deg
            tc.verifyEqual(s465_gain_rev1([48 60 180], 3, 7500, 0.6), [-10 -10 -10], 'AbsTol', 1e-12);
        end

        function boresight_is_gmax(tc)
            % lambda = 299.792458/7500 = 0.0399723 m; D/lambda = 75.052
            % Gmax = 10*log10(0.6*(pi*75.052)^2) = 10*log10(33354) = 45.231 dBi
            tc.verifyEqual(s465_gain_rev1(0, 3, 7500, 0.6), 45.231, 'AbsTol', 1e-3);
        end

        function small_dish_phi_min(tc)
            % 1.2 m at 7500 MHz: D/lambda = 30.02 < 50, phi_min = 100/30.02 = 3.331 deg
            % at 3.331 deg: 32 - 25*log10(3.331) = 18.94 dBi
            tc.verifyEqual(s465_gain_rev1(3.331, 1.2, 7500, 0.6), 18.94, 'AbsTol', 1e-2);
        end

        function never_above_gmax_and_falls(tc)
            phi = 0:0.01:180;
            g = s465_gain_rev1(phi, 3, 7500, 0.6);
            tc.verifyLessThanOrEqual(g, s465_gain_rev1(0, 3, 7500, 0.6) + 1e-12);
            % S.465-6 itself steps up 0.03 dB at 48 deg: 32 - 25*log10(48) = -10.03 dBi, then -10 dBi.
            lo = phi < 48;
            gl = g(lo);
            tc.verifyTrue(all(gl(2:end) <= gl(1:end-1) + 1e-12));   % non-increasing below 48 deg; compared directly, not via diff
            tc.verifyEqual(g(~lo), -10 * ones(1, nnz(~lo)), 'AbsTol', 1e-12);
        end

        function rejects_bad_angle(tc)
            tc.verifyError(@() s465_gain_rev1(-1, 3, 7500, 0.6), 'MATLAB:validators:mustBeInRange');
        end
    end
end
