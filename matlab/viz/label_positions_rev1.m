function y = label_positions_rev1(y0, gap)
%LABEL_POSITIONS_REV1 Spread label heights so neighbours are at least gap apart, keeping their order.
%   y = LABEL_POSITIONS_REV1(y0, gap) starts from the desired heights y0
%   and pushes labels up from the lowest so that consecutive labels (in
%   sorted order) are at least gap apart. Built-ins considered: none
%   places text without overlap in MATLAB axes, so this is a short sweep.
arguments
    y0 (:,1) double
    gap (1,1) double {mustBePositive}
end
[ys, idx] = sort(y0);
for k = 2:numel(ys)
    ys(k) = max(ys(k), ys(k-1) + gap);
end
y = zeros(size(y0));
y(idx) = ys;
end
