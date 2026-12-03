classdef test_acm_select_rev1 < matlab.unittest.TestCase
    %TEST_ACM_SELECT_REV1 Hand-worked checks of ACM mode selection with UWB interference.
    %   Radio: Cambium PTP 820C NTIA, 7 GHz, 30 MHz (Rev08152018 spec sheet).
    %   Path: 40 km, 7400 MHz, 40.1 dBi at each end, free space only
    %   (gas_dB = 0 here so the hand numbers are exact):
    %   FSPL = 32.45 + 20*log10(7400) + 20*log10(40) = 141.876 dB.

    methods (TestClassSetup)
        function add_path(tc)
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(fileparts(mfilename('fullpath')), '..')));
        end
    end

    methods (Test)
        function clear_sky_top_mode(tc)
            % 2048 QAM: RSL = 22 + 80.2 - 141.876 = -39.676 dBm; threshold -57.5 -> margin 17.82 dB
            r = acm_select_rev1(tc.radio(), 80.2 - 141.876, 0, -inf);
            tc.verifyEqual(r.mode, "2048 QAM");
            tc.verifyEqual(r.throughput_Mbps, 260);
            tc.verifyEqual(r.margin_dB, 17.824, 'AbsTol', 1e-3);
        end

        function fade_20_dB_no_interference(tc)
            % 20 dB fade: 2048 QAM needs 17.82 -> fails; 1024 QAM light FEC: 24 + 80.2 - 141.876 - 20 = -57.676 >= -61 -> 238 Mbit/s
            r = acm_select_rev1(tc.radio(), 80.2 - 141.876, 20, -inf);
            tc.verifyEqual(r.mode, "1024 QAM light FEC");
            tc.verifyEqual(r.throughput_Mbps, 238);
        end

        function drone_80m_clear_sky(tc)
            % I/N = +19.9 dB -> threshold rise 10*log10(1+10^1.99) = 19.94 dB > 17.82 -> leaves 2048 QAM;
            % 1024 QAM light FEC margin 23.32 - 19.94 = 3.38 dB -> 238 Mbit/s
            r = acm_select_rev1(tc.radio(), 80.2 - 141.876, 0, 19.9);
            tc.verifyEqual(r.mode, "1024 QAM light FEC");
            tc.verifyEqual(r.margin_dB, 23.324 - 19.943, 'AbsTol', 2e-3);
        end

        function drone_80m_deep_fade_outage(tc)
            % 35 dB fade + 19.94 dB rise: QPSK margin 53.32 - 35 - 19.94 = -1.62 -> outage
            r = acm_select_rev1(tc.radio(), 80.2 - 141.876, 35, 19.9);
            tc.verifyEqual(r.mode, "outage");
            tc.verifyEqual(r.throughput_Mbps, 0);
        end

        function vectorized_over_inputs(tc)
            % Fade as a row, I/N as a column: implicit expansion gives a 2-by-3 grid
            r = acm_select_rev1(tc.radio(), 80.2 - 141.876, [0 20 35], [-inf; 19.9]);
            tc.verifySize(r.throughput_Mbps, [2 3]);
            tc.verifyEqual(r.throughput_Mbps, [260 238 139; 238 113 0]);
        end
    end

    methods (Static)
        function radio = radio()
            p = uwb_fs_fss_params_rev1();
            radio = p.fs.radio;
        end
    end
end
