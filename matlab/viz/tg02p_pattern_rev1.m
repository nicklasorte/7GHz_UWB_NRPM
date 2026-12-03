%TG02P_PATTERN_REV1 Step 2 companion: receiver antenna pattern, with the off-axis angles ground devices reach.
%   Fixed link: ITU-R F.699 (f699_gain_rev1, efficiency scaled so the peak
%   equals the 40.1 dBi datasheet gain, as in ground_victim_interference_rev1).
%   FSS earth station: RR Appendix 7/8 (rr_ap7_gain_rev1). The shaded band is
%   the range of off-axis angles to a 1.5 m device on the receiver's azimuth
%   between 30 m and 40 km (tg_gain.csv); the dot marks 90 degrees off azimuth.
[c, p, res, out_dir] = tg_setup_rev1();
G = readtable(fullfile(res, 'tg_gain.csv'));
phi = logspace(log10(0.01), log10(180), 2000)';
lambda_m = 299.792458 / p.fs.f_MHz;
eff = 10^(p.fs.g_dBi / 10) / (pi * p.fs.diam_m / lambda_m)^2;
gp = {f699_gain_rev1(phi, p.fs.diam_m, p.fs.f_MHz, eff), rr_ap7_gain_rev1(phi, p.fss.diam_m, p.fss.f_MHz, p.fss.g_dBi)};
rx = ["fs", "fss"]; nml = ["fixed link", "FSS earth station"];
ttl = [sprintf("ITU-R F.699, %.1f m dish, %.1f dBi, %g MHz", p.fs.diam_m, p.fs.g_dBi, p.fs.f_MHz), ...
       sprintf("RR Appendix 7/8, %.1f m dish, %.1f dBi, %g MHz", p.fss.diam_m, p.fss.g_dBi, p.fss.f_MHz)];
for q = 1:2
    pa = G.(rx(q) + "_phi_azimuth"); ga = G.(rx(q) + "_gain_dBi_azimuth");
    fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
    ax = tg_axes_rev1(fig, [0.10 0.15 0.80 0.52], c, ttl(q), 'Off-axis angle (degrees)', 'Gain (dBi)');
    patch(ax, [min(pa) max(pa) max(pa) min(pa)], [-20 -20 50 50], c.panel, 'EdgeColor', 'none');
    semilogx(ax, phi, gp{q}, '-', 'Color', c.accent, 'LineWidth', 2.2);
    p90 = G.(rx(q) + "_phi_90deg"); g90 = G.(rx(q) + "_gain_dBi_90deg");
    plot(ax, median(p90), median(g90), 'o', 'MarkerFaceColor', c.context, 'MarkerEdgeColor', 'w', 'MarkerSize', 9);
    text(ax, median(p90) * 0.55, median(g90) + 4, sprintf('Devices 90%s off azimuth', char(176)), 'FontName', c.font, 'FontSize', 10, 'Color', c.context, 'FontWeight', 'bold', 'HorizontalAlignment', 'right');
    text(ax, sqrt(min(pa) * max(pa)), 46, 'Angles to devices on the azimuth, 30 m to 40 km', 'FontName', c.font, 'FontSize', 10, 'Color', c.text, 'HorizontalAlignment', 'center');
    set(ax, 'XScale', 'log', 'XTick', [0.01 0.1 1 10 90 180], 'XTickLabel', {'0.01', '0.1', '1', '10', '90', '180'});
    xlim(ax, [0.01 180]); ylim(ax, [-20 50]);
    if q == 1
        hl = sprintf("Devices on the fixed link's azimuth sit from %.2f%s to %.0f%s off its axis: at long range they are inside the main beam, near %.0f dBi", min(pa), char(176), max(pa), char(176), max(ga));
    else
        hl = sprintf("Devices on the FSS dish's azimuth sit at least %.0f%s off its axis, in the sidelobes: at most %.1f dBi, %.1f dB below the peak", min(pa), char(176), max(ga), p.fss.g_dBi - max(ga));
    end
    tg_page_rev1(fig, hl, ...
        sprintf("Step 2, %s antenna pattern. Shaded: off-axis angles to a 1.5 m device on the receiver's azimuth from 30 m to 40 km (4/3 Earth). Dot: a device 90 degrees off azimuth.", nml(q)), ...
        "Source: nicklasorte/7GHz_UWB_NRPM, matlab/f699_gain_rev1.m, matlab/rr_ap7_gain_rev1.m, and matlab/viz/tg02p_pattern_rev1.m.", ...
        sprintf("Gain against off-axis angle for the %s. %s.", nml(q), hl), "tg02p_pattern_" + rx(q), out_dir);
    close(fig);
end
