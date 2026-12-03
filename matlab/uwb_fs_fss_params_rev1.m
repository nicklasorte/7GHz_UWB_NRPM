function p = uwb_fs_fss_params_rev1()
%UWB_FS_FSS_PARAMS_REV1 Inputs for UWB channels 8 and 9 drones against a fixed P-P link and an FSS earth station.
%   p = UWB_FS_FSS_PARAMS_REV1() returns the parameters of the second
%   working paper (DoW concerns). Every value carries its source.
%   Generic smooth-earth geometry; no federal site or link data.

%% UWB (IEEE 802.15.4 HRP)
p.uwb.ch8_fc_MHz = 7488.0;          % IEEE 802.15.4 HRP channel 8 centre [CONFIRM: IEEE Std 802.15.4-2020 channel table]
p.uwb.ch9_fc_MHz = 7987.2;          % IEEE 802.15.4 HRP channel 9 centre (paper 1)
p.uwb.bw_MHz = 499.2;               % IEEE 802.15.4 HRP channel bandwidth
p.uwb.eirp_dBm_MHz = -41.3;         % 47 CFR 15.519(c), average EIRP in 1 MHz
p.uwb.eirp_meas_dBm_MHz = -41.84;   % AirTag measurement, paper 1 (ECC Report 327 consistency check)
p.drone.h_max_m = 400 * 0.3048;     % 14 CFR 107.51(b)
p.drone.speed_mps = 6.7;            % 15 mph, ASSURE A83 speed bin (paper 1 research note) [CONFIRM against the A83 report]

%% Fixed P-P link: generic smooth-earth link, commercial equipment
p.fs.f_MHz = 7400;                  % inside channel 8 and the Aviat WTM 4100 7 GHz tuning range 7352-7443 MHz (Aviat part W41-7H06-DP2)
p.fs.diam_m = 1.8;                  % CommScope VHLP6-7W, 1.8 m (6 ft), 7.125-8.500 GHz
p.fs.g_dBi = 40.1;                  % CommScope VHLP6-7W datasheet, gain, low band
p.fs.beamwidth_deg = 1.5;           % CommScope VHLP6-7W datasheet, horizontal and vertical beamwidth
p.fs.fb_dB = 67;                    % CommScope VHLP6-7W datasheet, front-to-back ratio (not used: F.699 pattern governs)
p.fs.pattern = "ITU-R F.699 envelope (D/lambda <= 100), Gmax set to the datasheet gain";
p.fs.feeder_dB = 0;                 % ITU-R F.758-8 sec. 4.6: 0 dB for full outdoor radios (PTP 820C and WTM 4100 are all-outdoor)
p.fs.n_dBm_MHz = -109;              % ECC Report 251 Table 2, from ITU-R F.758 (F.758-8 Table 9: -141.5 to -138.0 dBW/MHz)
p.fs.h_m = 55;                      % ECC Report 327 Tables 8-9, FS antenna height mode (6 GHz data used as a stand-in)
p.fs.link_km = 40;                  % ECC Report 327 sec. 4.1.4, link length mode (CEPT data)
p.fs.in_long_dB = -20;              % ITU-R F.758-8 Table 4, UWB compatibility 3-8.5 GHz, 20% of time
p.fs.in_short_dB = 19;              % ECC Report 251 sec. 2.1.1 (from ITU-R SF.1650), 0.00045% of time
p.fs.pct_short = 0.00045;

% ACM radio: Cambium PTP 820C NTIA (all-outdoor, NTIA 7/8 GHz), 7 GHz column, 30 MHz (ACAP) channel,
% NTIA PTP 820C Specification Sheet Rev08152018, https://www.cambiumnetworks.com/wp-content/uploads/2017/05/PTP-820C-NTIA-FIPS-Jan-2019.pdf
% The sheet gives no BER or "typical/guaranteed" label for the sensitivities; throughput is the no-compression Ethernet value.
p.fs.radio.name = "Cambium PTP 820C NTIA, 7 GHz, 30 MHz";
p.fs.radio.bw_MHz = 30;
p.fs.radio.mode = ["QPSK"; "8PSK"; "16 QAM"; "32 QAM"; "64 QAM"; "128 QAM"; "256 QAM"; "512 QAM"; ...
    "1024 QAM strong FEC"; "1024 QAM light FEC"; "2048 QAM"];
p.fs.radio.ptx_dBm = [28; 28; 27; 26; 26; 26; 26; 24; 24; 24; 22];                                % spec sheet, transmit power, 7 GHz
p.fs.radio.threshold_dBm = [-87.0; -81.5; -80.0; -76.5; -73.5; -70.5; -67.5; -65.5; -62.0; -61.0; -57.5];   % spec sheet, receive sensitivity, 30 MHz
p.fs.radio.throughput_Mbps = [42; 61; 86; 113; 139; 168; 193; 206; 224; 238; 260];               % spec sheet, Ethernet throughput, 30 MHz, no compression

%% FSS earth station: ECC Report 327 Figure 42 receiver
p.fss.f_MHz = 7575;                 % ECC Report 327 sec. 5.3.1.1 and Figure 42 (inside channel 8)
p.fss.diam_m = 1.2;                 % ECC Report 327 Figure 42
p.fss.g_dBi = 31.5;                 % ECC Report 327 Figure 42 (Table 37)
p.fss.pattern = "RR Appendix 7/8 (ECC Report 327 Table 37)";
p.fss.nf_dB = 1.5;                  % ECC Report 327 Figure 42
p.fss.feeder_dB = 2;                % ECC Report 327 sec. 5.3.1.1
p.fss.h_m = 25;                     % ECC Report 327 sec. 5.3.1.1 (urban rooftop)
p.fss.el_deg = 10;                  % ECC Report 327 sec. 5.3.1.1 (10 deg uptilt)
p.fss.n_dBm_MHz = -174 + 60 + p.fss.nf_dB;   % k T0 F B in 1 MHz (the physical receiver noise)
p.fss.in_long_dB = -20;             % ITU-R S.1432-1 recommends 4 (1% for all other sources); ECC Report 327 sec. 5.3.1.1
p.fss.in_short_dB = -1.33;          % ECC Report 327 Table 38, 0.005% of time (ECC choice, not an ITU-R Recommendation)
p.fss.in_long2_dB = -10.5;          % 20% of time (80%), as specified by Nick on 2026-12-03 [CONFIRM: source document]
p.fss.in_short2_dB = -6;            % 0.03% of time (99.97%), as specified by Nick on 2026-12-03 [CONFIRM: source document]
p.fss.pct_short2 = 0.03;            % percent of time for in_short2_dB
p.fss.pct_short = 0.005;

%% Geometry
p.geo.k_factor = 4/3;               % median effective Earth radius factor (ITU-R P.452)
p.geo.re_km = 6371;
end
