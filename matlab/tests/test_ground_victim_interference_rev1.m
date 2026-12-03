classdef test_ground_victim_interference_rev1 < matlab.unittest.TestCase
    %TEST_GROUND_VICTIM_INTERFERENCE_REV1 Checks of I/N from a ground device into the fixed link and FSS earth station.

    methods (TestClassSetup)
        function add_path(tc)
            here = fileparts(mfilename('fullpath'));
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(here, '..')));
        end
    end

    methods (Test)
        function matches_drone_geometry_in_free_space(tc)
            % With free space and no clutter, a device at 1.5 m must give the same I/N as the
            % (tested) drone geometry with the drone at 1.5 m
            x = [0.3 1 2 5 10];
            g = ground_victim_interference_rev1("fs", x, 0, model = "fs", clutter = false);
            d = fs_drone_approach_rev1(x, 0, 1.5);
            tc.verifyEqual(g.in_dB, d.in_dB, 'AbsTol', 1e-9);
        end

        function fs_hand_value_10km(tc)
            % 10 km on azimuth, 1.5 m: depression to device 0.306 deg + curvature 0.034 deg,
            % boresight -0.135 deg -> phi about 0.20 deg, inside the 0.75 deg half beamwidth:
            % gain within 3 dB of 40.1 dBi. FSL(10 km) = 129.83 dB.
            % I/N = -41.3 + G - 129.83 - (-109) = G - 62.13 -> G in (37.1, 40.1] gives -25.03 to -22.03 dB
            g = ground_victim_interference_rev1("fs", 10, 0, model = "fs", clutter = false);
            tc.verifyGreaterThan(g.in_dB, -25.1);
            tc.verifyLessThan(g.in_dB, -21.9);
            tc.verifyLessThan(g.phi_deg, 0.75);
        end

        function clutter_lowers_in(tc)
            % Clutter adds loss, so I/N drops by exactly the clutter loss at the same point
            a = ground_victim_interference_rev1("fss", 0, 2, model = "itm", clutter = false);
            b = ground_victim_interference_rev1("fss", 0, 2, model = "itm", clutter = true);
            tc.verifyEqual(a.in_dB - b.in_dB, b.clutter_dB, 'AbsTol', 1e-9);
            tc.verifyGreaterThan(b.clutter_dB, 0);
        end

        function in_packet_offset(tc)
            % +7.3 dB in-packet power raises I/N by 7.3 dB
            a = ground_victim_interference_rev1("fs", 2, 0, model = "fs");
            b = ground_victim_interference_rev1("fs", 2, 0, model = "fs", eirp_offset_dB = 7.3);
            tc.verifyEqual(b.in_dB - a.in_dB, 7.3, 'AbsTol', 1e-12);
        end

        function unknown_receiver_errors(tc)
            tc.verifyError(@() ground_victim_interference_rev1("eess", 1, 0), 'MATLAB:validators:mustBeMember');
        end
    end
end
