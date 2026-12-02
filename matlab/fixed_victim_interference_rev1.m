function [i_dBm, phi_deg, slant_m] = fixed_victim_interference_rev1(rx, x_km, y_km, h_m, gain_fn, budget)
%FIXED_VICTIM_INTERFERENCE_REV1 Interference from a UWB drone into a receiver with fixed pointing.
%   [i_dBm, phi_deg, slant_m] = FIXED_VICTIM_INTERFERENCE_REV1(rx, x_km, y_km, h_m, gain_fn, budget)
%   returns the interference (dBm in the reference bandwidth) at the
%   receiver input for drones at east x_km, north y_km, and height h_m
%   above ground (arrays of one size, or compatible by implicit
%   expansion), the off-axis angle at the receiver, and the slant range.
%
%   rx      struct: h_m (antenna height above ground), az_deg (boresight
%           azimuth, clockwise from north), el_deg (boresight elevation),
%           f_MHz, k_factor (4/3), re_km (6371).
%   gain_fn function handle g = gain_fn(phi_deg), receive gain in dBi.
%   budget  struct: eirp_dBm (UWB EIRP in the reference bandwidth),
%           pol_dB, feeder_dB.
%
%   Geometry: smooth earth with effective radius k*Re; the drone's height
%   relative to the receiver's horizontal plane drops by d^2/(2 k Re).
%   Loss: free space (fspl, Communications Toolbox) on the slant range,
%   valid for the line-of-sight paths of a drone within a few kilometres.
%   The gain function is called with feval so the function runs inside
%   parfor.
arguments
    rx struct
    x_km double
    y_km double
    h_m double
    gain_fn (1,1) function_handle
    budget struct
end
ae_m = 1000 * rx.k_factor * rx.re_km;
dx = 1000 * x_km;
dy = 1000 * y_km;
d_ground = hypot(dx, dy);
dz = h_m - rx.h_m - d_ground.^2 / (2 * ae_m);
slant_m = sqrt(dx.^2 + dy.^2 + dz.^2);
b = [cosd(rx.el_deg) * sind(rx.az_deg), cosd(rx.el_deg) * cosd(rx.az_deg), sind(rx.el_deg)];
cos_phi = (dx * b(1) + dy * b(2) + dz * b(3)) ./ slant_m;
phi_deg = acosd(min(max(cos_phi, -1), 1));
lambda_m = 299.792458 / rx.f_MHz;
L_fs = reshape(fspl(slant_m(:).', lambda_m), size(slant_m));   % fspl takes a vector of ranges
g = feval(gain_fn, phi_deg); %#ok<FVAL> feval keeps the handle callable inside parfor (matlab-builtin-first rule)
i_dBm = budget.eirp_dBm - budget.pol_dB - budget.feeder_dB + g - L_fs;
end
