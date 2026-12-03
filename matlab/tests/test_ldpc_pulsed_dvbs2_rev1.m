classdef test_ldpc_pulsed_dvbs2_rev1 < matlab.unittest.TestCase
    %TEST_LDPC_PULSED_DVBS2_REV1 Hand-worked checks of the DVB-S2 LDPC chain under Gaussian and pulsed interference.
    %   Reference: ETSI EN 302 307-1, Table 13, ideal Es/N0 for quasi-error-free
    %   operation, normal 64800-bit frames, AWGN: QPSK 1/2 = 1.00 dB, QPSK 3/4 = 4.03 dB.

    methods (TestClassSetup)
        function add_path(tc)
            tc.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(fileparts(mfilename('fullpath')), '..')));
        end
    end

    methods (Test)
        function clean_link_error_free(tc)
            % Es/N0 = 10 dB is 9 dB above the 1.00 dB QPSK 1/2 threshold -> no errors
            r = ldpc_pulsed_dvbs2_rev1(struct('type', "gauss"), 10, -inf, n_frames = 4);
            tc.verifyEqual(r.ber_post, 0);
        end

        function waterfall_matches_table_13_rate_half(tc)
            % 0.3 dB above 1.00 dB -> error-free in 20 frames; 0.5 dB below -> frames fail (BER > 1e-3)
            hi = ldpc_pulsed_dvbs2_rev1(struct('type', "gauss"), 1.3, -inf, n_frames = 20);
            lo = ldpc_pulsed_dvbs2_rev1(struct('type', "gauss"), 0.5, -inf, n_frames = 20);
            tc.verifyEqual(hi.ber_post, 0);
            tc.verifyGreaterThan(lo.ber_post, 1e-3);
        end

        function waterfall_matches_table_13_rate_three_quarters(tc)
            % QPSK 3/4: 4.33 dB error-free, 3.53 dB failing
            hi = ldpc_pulsed_dvbs2_rev1(struct('type', "gauss"), 4.33, -inf, rate = "3/4", n_frames = 20);
            lo = ldpc_pulsed_dvbs2_rev1(struct('type', "gauss"), 3.53, -inf, rate = "3/4", n_frames = 20);
            tc.verifyEqual(hi.ber_post, 0);
            tc.verifyGreaterThan(lo.ber_post, 1e-3);
        end

        function gaussian_interference_adds_to_noise(tc)
            % Es/N0 5 dB, Gaussian I/N 0 dB -> SINR = 5 - 3.01 = 1.99 dB > 1.3 -> error-free
            % I/N +3 dB -> SINR = 5 - 10*log10(1 + 10^0.3) = 5 - 4.76 = 0.24 dB < 0.5 -> errors
            r = ldpc_pulsed_dvbs2_rev1(struct('type', "gauss"), 5, [0 3], n_frames = 10);
            tc.verifyEqual(r.ber_post(1), 0);
            tc.verifyGreaterThan(r.ber_post(2), 1e-3);
        end

        function blanking_erases_the_pulses(tc)
            % One-symbol pulse every 100 symbols at peak I/C +30 dB, Es/N0 3 dB (2 dB margin).
            % Blank above 6 dB over the mean received power: pulses are 30 dB up -> all blanked,
            % thermal-only symbols seldom exceed 6 dB -> share blanked 0.009-0.013.
            % 1% erasures cost far less than the 2 dB margin -> error-free after decoding.
            r = ldpc_pulsed_dvbs2_rev1(struct('type', "pulse", 'width_sym', 1, 'pri_sym', 100), 3, 30, ...
                blank_dB = 6, n_frames = 10);
            tc.verifyGreaterThan(r.share_blanked, 0.009);
            tc.verifyLessThan(r.share_blanked, 0.013);
            tc.verifyEqual(r.ber_post, 0);
        end

        function no_blanking_by_default(tc)
            r = ldpc_pulsed_dvbs2_rev1(struct('type', "gauss"), 10, -inf, n_frames = 1);
            tc.verifyEqual(r.share_blanked, 0);
        end

        function unknown_type_errors(tc)
            tc.verifyError(@() ldpc_pulsed_dvbs2_rev1(struct('type', "chirp"), 3, 0, n_frames = 1), ...
                'ldpc_pulsed_dvbs2_rev1:type');
        end
    end
end
