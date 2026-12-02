function g_dBi = s465_gain_rev1(phi_deg, diam_m, f_MHz, eff)
%S465_GAIN_REV1 FSS earth station antenna gain, ITU-R S.465-6 reference pattern.
%   g_dBi = S465_GAIN_REV1(phi_deg, diam_m, f_MHz, eff) returns the gain at
%   off-axis angle phi_deg (0-180 deg) of an earth station antenna of
%   diameter diam_m at f_MHz with aperture efficiency eff.
%
%   Recommendation ITU-R S.465-6 (01/2010), recommends 2:
%     G = 32 - 25 log10(phi)   phi_min <= phi < 48 deg
%     G = -10                  48 deg <= phi <= 180 deg
%     phi_min = 1 deg for D/lambda >= 50; max(1, 100 lambda/D) deg otherwise.
%   Source: https://www.itu.int/rec/R-REC-S.465/en
%
%   S.465 doesn't define the main lobe. Below phi_min this function uses
%   the main-lobe form of RR Appendix 8, Gmax - 2.5e-3 (D/lambda phi)^2,
%   floored at the side-lobe gain at phi_min (an assumption, stated in the
%   paper), with Gmax = 10 log10(eff (pi D/lambda)^2).
%   Built-ins considered: phased.CustomAntennaElement holds a pattern but
%   doesn't compute an ITU-R envelope, so the envelope is written here.
arguments
    phi_deg double {mustBeInRange(phi_deg, 0, 180)}
    diam_m (1,1) double {mustBePositive}
    f_MHz (1,1) double {mustBePositive}
    eff (1,1) double {mustBePositive, mustBeLessThanOrEqual(eff, 1)}
end
lambda_m = 299.792458 / f_MHz;               % c = 299.792458 m/us
d_lam = diam_m / lambda_m;
g_max = 10 * log10(eff * (pi * d_lam)^2);
if d_lam >= 50
    phi_min = 1;
else
    phi_min = max(1, 100 / d_lam);
end
g_side_min = 32 - 25 * log10(phi_min);
g_dBi = zeros(size(phi_deg));
lo = phi_deg < phi_min;
g_dBi(lo) = min(g_max, max(g_max - 2.5e-3 * (d_lam * phi_deg(lo)).^2, g_side_min));
mid = phi_deg >= phi_min & phi_deg < 48;
g_dBi(mid) = min(g_max, 32 - 25 * log10(phi_deg(mid)));
g_dBi(phi_deg >= 48) = -10;
end
