classdef test_fs_drone_approach_rev1 < matlab.unittest.TestCase
    %TEST_FS_DRONE_APPROACH_REV1 Hand-worked checks of a drone approaching the fixed-link receiver.
    %   Link and antenna from uwb_fs_fss_params_rev1: 7400 MHz, 40.1 dBi, N = -109 dBm/MHz,
    %   UWB EIRP -41.3 dBm/MHz, receiver at 55 m.

    methods (TestClassSetup)
        function add_path(tc)
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(fileparts(mfilename('fullpath')), '..')));
        end
    end

    methods (Test)
        function on_centreline_2km_hand_value(tc)
            % FSPL(2 km) = 32.45 + 20*log10(7400) + 20*log10(2) = 115.855 dB
            % I = -41.3 + 40.1 - 115.855 = -117.055 dBm/MHz -> I/N = -8.055 dB
            r = fs_drone_approach_rev1(2, 0, NaN);
            tc.verifyEqual(r.in_dB, -8.055, 'AbsTol', 0.05);
            tc.verifyLessThan(r.phi_deg, 0.01);
        end

        function halving_range_adds_6_dB_on_centreline(tc)
            % Free space, gain constant on the centreline: 20*log10(2) = 6.02 dB per halving
            r = fs_drone_approach_rev1([4 2 1 0.5], 0, NaN);
            tc.verifyEqual(diff(r.in_dB), 6.02 * ones(1, 3), 'AbsTol', 0.02);
        end

        function rise_from_in(tc)
            % rise = 10*log10(1 + 10^(I/N/10)); at I/N = -8.055 dB: 0.6262 dB
            r = fs_drone_approach_rev1(2, 0, NaN);
            tc.verifyEqual(r.rise_dB, 10 * log10(1 + 10^(r.in_dB / 10)), 'AbsTol', 1e-12);
            tc.verifyEqual(r.rise_dB, 0.626, 'AbsTol', 0.01);
        end

        function above_the_beam_is_lower(tc)
            % At 80 m out, a drone at 120 m altitude is 65 m above the beam (39 deg off axis)
            % -> sidelobe gain, far below the on-centreline value
            on = fs_drone_approach_rev1(0.08, 0, NaN);
            up = fs_drone_approach_rev1(0.08, 0, 120);
            tc.verifyGreaterThan(up.phi_deg, 35);
            tc.verifyLessThan(up.in_dB, on.in_dB - 30);
        end

        function lateral_offset_symmetric(tc)
            a = fs_drone_approach_rev1(0.5, 50, NaN);
            b = fs_drone_approach_rev1(0.5, -50, NaN);
            tc.verifyEqual(a.in_dB, b.in_dB, 'AbsTol', 1e-9);
        end
    end
end
