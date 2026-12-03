function ax = tg_axes_rev1(fig, pos, c, ttl, xl, yl)
%TG_AXES_REV1 Axes in the NTIA figure style used by tg01-tg10.
ax = axes(fig, 'Position', pos); hold(ax, 'on');
title(ax, ttl, 'FontWeight', 'normal', 'FontSize', 10);
xlabel(ax, xl); ylabel(ax, yl);
set(ax, 'FontName', c.font, 'FontSize', 9, 'XColor', c.text, 'YColor', c.text);
box(ax, 'off');
end
