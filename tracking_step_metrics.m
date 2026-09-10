function [tr, ts, Mp] = tracking_step_metrics(t, y, yd, epsBand)

t = t(:); y = y(:); yd = yd(:);

% step başlangıcı: referans ilk değiştiği an
k0 = find(abs(yd - yd(1)) > 1e-6, 1, 'first');
if isempty(k0), k0 = 1; end

y0 = y(k0);
yF = yd(end);
dy = yF - y0;

seg = k0:numel(t);

% ===== Settling Time: FINAL değere göre (kritik düzeltme) =====
idx_out = find(abs(y(seg) - yF) > epsBand, 1, 'last');

if isempty(idx_out)
    ts = 0;
else
    idx_out = seg(idx_out);          % gerçek indeks
    if idx_out >= numel(t)
        ts = NaN;
    else
        ts = t(idx_out+1);           % mutlak zaman
        % İstersen step sonrası süre:
        % ts = t(idx_out+1) - t(k0);
    end
end

% ===== Overshoot: FINAL değere göre =====
amp = abs(yF - y0);
if amp < 1e-6
    Mp = 0;
else
    if dy >= 0
        Mp = 100 * max(0, (max(y(seg)) - yF)/amp);
    else
        Mp = 100 * max(0, (yF - min(y(seg)))/amp);
    end
end

% ===== Rise Time (%10-%90) =====
if abs(dy) < 1e-6
    tr = 0;
    return;
end

y10 = y0 + 0.1*dy;
y90 = y0 + 0.9*dy;

if dy > 0
    i10 = find(y(seg) >= y10, 1, 'first');
    i90 = find(y(seg) >= y90, 1, 'first');
else
    i10 = find(y(seg) <= y10, 1, 'first');
    i90 = find(y(seg) <= y90, 1, 'first');
end

if isempty(i10) || isempty(i90)
    tr = NaN;
else
    tr = t(seg(i90)) - t(seg(i10));
end

end