function g_dBi = f1245_gain_rev1(phi_deg, diam_m, f_MHz, g_max_dBi)
%F1245_GAIN_REV1 ITU-R F.1245-3 average radiation pattern of a point-to-point fixed-link antenna, 1-70 GHz.
%   g_dBi = F1245_GAIN_REV1(phi_deg, diam_m, f_MHz, g_max_dBi) returns the
%   gain (dBi) at off-axis angle phi_deg (degrees, any size; |phi| folded to
%   0-180).
%
%   Recommends 2.1.1 (D/lambda > 100):
%     G = Gmax - 2.5e-3 (D/lambda phi)^2      0 <= phi < phi_m
%     G = G1                                  phi_m <= phi < max(phi_m, phi_r)
%     G = 29 - 25 log10(phi)                  max(phi_m, phi_r) <= phi < 48
%     G = -13                                 48 <= phi <= 180
%   Recommends 2.2.1 (D/lambda <= 100):
%     G = Gmax - 2.5e-3 (D/lambda phi)^2      0 <= phi < phi_m
%     G = 39 - 5 log10(D/lambda) - 25 log10(phi)   phi_m <= phi < 48
%     G = -3 - 5 log10(D/lambda)              48 <= phi <= 180
%   G1 = 2 + 15 log10(D/lambda); phi_m = (20 lambda/D) sqrt(Gmax - G1);
%   phi_r = 12.02 (D/lambda)^-0.6.
%   Source: Recommendation ITU-R F.1245-3 (01/2019), recommends 2.1.1, 2.2.1.
%   Built-ins: none fit (no ITU-R pattern functions in the installed
%   toolboxes; phased.CustomAntennaElement needs the pattern as input).
arguments
    phi_deg double
    diam_m (1,1) double {mustBePositive}
    f_MHz (1,1) double {mustBeInRange(f_MHz, 1000, 70000)}
    g_max_dBi (1,1) double
end
dl = diam_m / (299.792458 / f_MHz);
phi = mod(abs(phi_deg), 360);
phi(phi > 180) = 360 - phi(phi > 180);
g1 = 2 + 15 * log10(dl);
phim = 20 / dl * sqrt(max(g_max_dBi - g1, 0));
g_dBi = g_max_dBi - 2.5e-3 * (dl * phi).^2;
if dl > 100
    phir = 12.02 * dl^-0.6;
    g_dBi(phi >= phim & phi < max(phim, phir)) = g1;
    m = phi >= max(phim, phir) & phi < 48;
    g_dBi(m) = 29 - 25 * log10(phi(m));
    g_dBi(phi >= 48) = -13;
else
    m = phi >= phim & phi < 48;
    g_dBi(m) = 39 - 5 * log10(dl) - 25 * log10(phi(m));
    g_dBi(phi >= 48) = -3 - 5 * log10(dl);
end
end
