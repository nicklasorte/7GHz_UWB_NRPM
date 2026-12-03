function [w, wp] = tg_upper_rev1(D, rx, prop, rule)
%TG_UPPER_REV1 Worst (largest) 97.5th-percentile aggregate I/N over the populations, and which population.
sel = D.receiver == rx & D.propagation == prop & D.short_path_rule == rule;
g = groupsummary(D(sel, :), 'population', @(x) prctile(x, 97.5), 'IN_dB');
[w, i] = max(g{:, end});
wp = g.population(i);
end
