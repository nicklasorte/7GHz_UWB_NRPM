function out = ecc251_fs_distance_rev1(opts)
%ECC251_FS_DISTANCE_REV1 Recreate the FS protection distances of ECC Report 251, section 2.1.5.
%   out = ECC251_FS_DISTANCE_REV1() returns the free-space protection
%   distance between UWB aboard an aircraft and a fixed service receiver,
%   for the long-term (stationary aircraft) and short-term (aircraft in
%   motion) criteria, with the inputs of ECC Report 251, Table 2.
%
%   ECC Report 251 (April 2016), section 2.1.5:
%     D (km) = 10^((PA + G + AB - N - I/N - 20 log10(F) - 92.4)/20)
%     PA = P - AS + 10 log10(n_dev)   (Table 2 rounds PA to -48.3 dBm/MHz)
%   Published results (section 2.1.5.1): 0.153 km in motion, 13.627 km
%   stationary. https://docdb.cept.org/download/1267
%
%   Name-value options (defaults are ECC Report 251, Table 2):
%     f_ghz 6.77, n_dBm_MHz -109, ab_dB 6, g_dBi 45, in_lt_dB -20,
%     in_st_dB 19, p_dBm_MHz -41.3, n_dev 2, as_dB 10, pa_dBm_MHz [] (if
%     given, used in place of P - AS + 10 log10(n_dev)).
%
%   The formula is free-space loss solved for distance, so it is written
%   out here; fspl (Communications Toolbox) computes loss from distance,
%   not distance from loss.
arguments
    opts.f_ghz (1,1) double {mustBePositive} = 6.77           % ECC 251 Table 2
    opts.n_dBm_MHz (1,1) double = -109                         % ECC 251 Table 2, from ITU-R F.758
    opts.ab_dB (1,1) double = 6                                % ECC 251 Table 2, aircraft blocking factor (Norwegian measurements)
    opts.g_dBi (1,1) double = 45                               % ECC 251 Table 2, from ITU-R F.758
    opts.in_lt_dB (1,1) double = -20                           % ECC 251 Table 2, from ITU-R F.758
    opts.in_st_dB (1,1) double = 19                            % ECC 251 Table 2, from ITU-R SF.1650
    opts.p_dBm_MHz (1,1) double = -41.3                        % ECC 251 Table 2, from ECC Decision (06)04
    opts.n_dev (1,1) double {mustBePositive} = 2               % ECC 251 Table 2
    opts.as_dB (1,1) double = 10                               % ECC 251 Table 2, from Report ITU-R M.2283
    opts.pa_dBm_MHz double = []                                % ECC 251 Table 2 prints -48.3
end
if isempty(opts.pa_dBm_MHz)
    pa = opts.p_dBm_MHz - opts.as_dB + 10 * log10(opts.n_dev);
else
    pa = opts.pa_dBm_MHz;
end
dist_km = @(in_dB) 10.^((pa + opts.g_dBi + opts.ab_dB - opts.n_dBm_MHz - in_dB ...
    - 20 * log10(opts.f_ghz) - 92.4) / 20);
out.pa_dBm_MHz = pa;
out.d_stationary_km = dist_km(opts.in_lt_dB);
out.d_in_motion_km = dist_km(opts.in_st_dB);
out.published_stationary_km = 13.627;
out.published_in_motion_km = 0.153;
end
