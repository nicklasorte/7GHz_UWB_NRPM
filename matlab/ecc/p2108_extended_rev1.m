function L = p2108_extended_rev1(f_ghz, d_km, p)
%P2108_EXTENDED_REV1 ITU-R P.2108 sec. 3.2 clutter loss extended below 0.25 km, as in ECC Report 327 Table 35.
%   L = P2108_EXTENDED_REV1(f_ghz, d_km, p) uses the validated port
%   (p2108_terrestrial_rev1, nicklasorte/itu_p2108) for d >= 0.25 km, the
%   same equations (P.2108 Eqns 3-5) for 0.04 <= d < 0.25 km, and 0 dB below
%   0.04 km. ECC Report 327 study B extended P.2108 to 40 m this way; P.2108
%   itself is defined only from 0.25 km. Implicit expansion of the inputs.
%   Used only to recreate ECC Report 327; this paper's own results keep the
%   two short-path rules.
arguments
    f_ghz double
    d_km double
    p double
end
f = f_ghz + zeros(size(d_km)) + zeros(size(p));
d = d_km + zeros(size(f)); pp = p + zeros(size(f));
L = zeros(size(f));
hi = d >= 0.25;
if any(hi, 'all'), L(hi) = p2108_terrestrial_rev1(f(hi), d(hi), pp(hi)); end
mid = d >= 0.04 & d < 0.25;
if any(mid, 'all')
    fm = f(mid); dm = d(mid);
    L_l = -2 * log10(10.^(-5 * log10(fm) - 12.5) + 10^(-16.5));     % Eqn 4a
    L_s = 32.98 + 23.9 * log10(dm) + 3 * log10(fm);                   % Eqn 5a
    w_l = 10.^(-0.2 * L_l); w_s = 10.^(-0.2 * L_s);
    s_cb = sqrt((16 * w_l + 36 * w_s) ./ (w_l + w_s));               % Eqn 3b, sigma_l = 4, sigma_s = 6
    L(mid) = -5 * log10(w_l + w_s) - s_cb .* p2108_inv_ccdf_rev1(pp(mid) / 100, "ntia");   % Eqn 3a
end
end
