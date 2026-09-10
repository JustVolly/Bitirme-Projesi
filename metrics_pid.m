function Results = metrics_pid(out)
%METRICS_PID PID için X-Y-Z performans metrikleri

t = out.tout(:);
assert(numel(t) >= 2, "tout en az 2 örnek içermeli.");

% Çıkışlar (ortak)
x  = local_to_vec(out.x_data_pid, t);
y  = local_to_vec(out.y_data_pid, t);
z  = local_to_vec(out.z_data_pid, t);

% Referanslar (PID)
xd = local_to_vec(out.x_desired_pid, t);
yd = local_to_vec(out.y_desired_pid, t);
zd = local_to_vec(out.z_desired_pid, t);

Results = compute_metrics_table(t, x, y, z, xd, yd, zd, "PID");
end


%% ================= LOCAL HELPERS =================
function v = local_to_vec(sig, t)
% Timeseries/array farkını güvenli şekilde vektöre çevirir.

t = t(:);

if isa(sig,'timeseries')
    tt = sig.Time(:);
    dd = sig.Data(:);

    if isempty(tt)
        v = zeros(size(t));
        return;
    end

    % Tek örnek varsa sabit kabul et
    if numel(tt) < 2
        v = dd(end) * ones(size(t));
        return;
    end

    % Tekrarlı zaman varsa unique yap
    [tt_u, ia] = unique(tt, 'stable');
    dd_u = dd(ia);

    v = interp1(tt_u, dd_u, t, 'linear', 'extrap');

else
    v = sig(:);
    if isempty(v)
        v = zeros(size(t));
        return;
    end
    if numel(v) < numel(t)
        v(end+1:numel(t),1) = v(end);
    else
        v = v(1:numel(t));
    end
end

v = fillmissing(v,'constant',0);
end


function Results = compute_metrics_table(t, x, y, z, xd, yd, zd, controllerName)

% Hatalar
ex = xd - x;  ey = yd - y;  ez = zd - z;

T  = max(t(end) - t(1), eps);

% Hata metrikleri
ISE  = [trapz(t, ex.^2);       trapz(t, ey.^2);       trapz(t, ez.^2)];
IAE  = [trapz(t, abs(ex));     trapz(t, abs(ey));     trapz(t, abs(ez))];
RMSE = sqrt(ISE / T);

% Zaman metrikleri (takip problemine uygun)
[tr_x, ts_x, Mp_x] = time_metrics_tracking(x, xd, t);
[tr_y, ts_y, Mp_y] = time_metrics_tracking(y, yd, t);
[tr_z, ts_z, Mp_z] = time_metrics_tracking(z, zd, t);

RiseTime     = [tr_x; tr_y; tr_z];
SettlingTime = [ts_x; ts_y; ts_z];
Overshoot    = [Mp_x; Mp_y; Mp_z];

Axis = ["X";"Y";"Z"];
Controller = repmat(string(controllerName),3,1);

Results = table(Controller, Axis, RMSE, ISE, IAE, RiseTime, SettlingTime, Overshoot);
end


function [tr, ts, Mp] = time_metrics_tracking(y, r, t)
% y: çıktı, r: referans, t: zaman
% tr: 10-90% rise time (referans değişimi başladıktan sonra)
% ts: settling time (hata bandı içine girme) — referans değişimi başladıktan sonra
% Mp: overshoot [%] — referans adım genliğine göre

r0 = r(1);
rf = r(end);
A  = rf - r0;

% Adım genliği yoksa metrikler anlamlı değil
if abs(A) < 1e-9
    tr = NaN; ts = NaN; Mp = NaN;
    return;
end

% Referansın "harekete başladığı" anı bul (t0)
th0 = 0.02 * abs(A);
idx0 = find(abs(r - r0) > th0, 1, 'first');
if isempty(idx0), idx0 = 1; end

tt = t(idx0:end);
yy = y(idx0:end);

% ===== Rise time (10% -> 90%) =====
lo = r0 + 0.1*A;
hi = r0 + 0.9*A;

if A > 0
    i1 = find(yy >= lo, 1, 'first');
    i2 = find(yy >= hi, 1, 'first');
else
    i1 = find(yy <= lo, 1, 'first');
    i2 = find(yy <= hi, 1, 'first');
end

if isempty(i1) || isempty(i2)
    tr = NaN;
else
    tr = tt(i2) - tt(i1);
end

% ===== Settling time (hata bandı) =====
band = max(0.02*abs(A), 1e-3);   % istersen 1e-3 yerine 0.01 yazıp daha gevşek yapabilirsin
e = r(idx0:end) - yy;

idxLast = find(abs(e) > band, 1, 'last');
if isempty(idxLast)
    ts = 0;
else
    ts = tt(idxLast) - tt(1);
end

% ===== Overshoot (%) =====
if A > 0
    Mp = max(0, (max(yy) - rf)/abs(A) * 100);
else
    Mp = max(0, (rf - min(yy))/abs(A) * 100);
end
end