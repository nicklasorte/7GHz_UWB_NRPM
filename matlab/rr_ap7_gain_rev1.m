function g_dBi = rr_ap7_gain_rev1(phi_deg, diam_m, f_MHz, g_max_dBi)
%RR_AP7_GAIN_REV1 Earth station antenna gain, Radio Regulations Appendix 7 (Annex 3) reference pattern.
%   g_dBi = RR_AP7_GAIN_REV1(phi_deg, diam_m, f_MHz, g_max_dBi) returns the
%   gain at off-axis angle phi_deg (0-180 deg) for a dish of diameter
%   diam_m at f_MHz with peak gain g_max_dBi. ECC Report 327, Table 37,
%   uses this pattern family for FSS earth stations (Appendix 7 for 3 m and
%   larger, Appendix 8 for 1.8 m and 1.2 m; the two share these forms).
%
%   D/lambda >= 100:
%     G = Gmax - 2.5e-3 (D/lambda phi)^2      0 <= phi < phi_m
%     G = G1 = 2 + 15 log10(D/lambda)         phi_m <= phi < phi_r
%     G = 29 - 25 log10(phi)                  phi_r <= phi < 36 deg
%     G = -10                                 36 <= phi <= 180 deg
%     phi_r = 15.85 (D/lambda)^-0.6
%   D/lambda < 100:
%     G = Gmax - 2.5e-3 (D/lambda phi)^2      0 <= phi < phi_m
%     G = G1 = 2 + 15 log10(D/lambda)         phi_m <= phi < 100 lambda/D
%     G = 52 - 10 log10(D/lambda) - 25 log10(phi)   100 lambda/D <= phi < 48 deg
%     G = 10 - 10 log10(D/lambda)             48 <= phi <= 180 deg
%   phi_m = 20 (lambda/D) sqrt(Gmax - G1).
%   Check against ECC Report 327, Figures 42 and 43: Ghor at 10 deg off
%   axis is 12.2 dBi for 1.2 m and 4.0 dBi for 9 m at 7.575 GHz.
%   [CONFIRM: edition of RR Appendix 7 Annex 3 against the ITU-R text.]
%
%   Built-ins considered: phased.CustomAntennaElement stores a pattern but
%   doesn't compute an ITU-R envelope, so the envelope is written here.
arguments
    phi_deg double {mustBeInRange(phi_deg, 0, 180)}
    diam_m (1,1) double {mustBePositive}
    f_MHz (1,1) double {mustBePositive}
    g_max_dBi (1,1) double
end
lambda_m = 299.792458 / f_MHz;
d_lam = diam_m / lambda_m;
g1 = 2 + 15 * log10(d_lam);
if g_max_dBi <= g1
    error('rr_ap7_gain_rev1:gmax', 'Gmax (%.2f dBi) must exceed G1 (%.2f dBi).', g_max_dBi, g1);
end
phi_m = 20 / d_lam * sqrt(g_max_dBi - g1);
g_dBi = zeros(size(phi_deg));
main = phi_deg < phi_m;
g_dBi(main) = g_max_dBi - 2.5e-3 * (d_lam * phi_deg(main)).^2;
if d_lam >= 100
    phi_r = 15.85 * d_lam^-0.6;
    k = phi_deg >= phi_m & phi_deg < phi_r;  g_dBi(k) = g1;
    k = phi_deg >= phi_r & phi_deg < 36;     g_dBi(k) = 29 - 25 * log10(phi_deg(k));
    g_dBi(phi_deg >= 36) = -10;
else
    phi_s = 100 / d_lam;
    k = phi_deg >= phi_m & phi_deg < phi_s;  g_dBi(k) = g1;
    k = phi_deg >= phi_s & phi_deg < 48;     g_dBi(k) = 52 - 10 * log10(d_lam) - 25 * log10(phi_deg(k));
    g_dBi(phi_deg >= 48) = 10 - 10 * log10(d_lam);
end
end
