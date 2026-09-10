function Results = metrics_xyz(out, nameTag, x_name, y_name, z_name, xd_name, yd_name, zd_name)
%METRICS_XYZ  X-Y-Z metrikleri: RMSE/ISE/IAE + Rise/Settling/Overshoot
% nameTag: "PID" / "LQR" / "SMC" gibi etiket
% *_name: out içindeki sinyal isimleri (string)

t = out.tout(:);
assert(numel(t) >= 2, "tout en az 2 örnek içermeli.");

x  = local_to_vec(out.(x_name),  t);
y  = local_to_vec(out.(y_name),  t);
z  = local_to_vec(out.(z_name),  t);

xd = local_to_vec(out.(xd_name), t);
yd = local_to_vec(out.(yd_name), t);
zd = local_to_vec(out.(zd_name), t);

ex = xd - x;  ey = yd - y;  ez = zd - z;
T  = max(t(end) - t(1), eps);

ISE  = [trapz(t, ex.^2);       trapz(t, ey.^2);       trapz(t, ez.^2)];
IAE  = [trapz(t, abs(ex));     trapz(t, abs(ey));     trapz(t, abs(ez))];
RMSE = sqrt(ISE / T);

% --- Rise/Settling/Overshoot: sabit ref -> stepinfo, değişken ref -> tracking metrik
[tr_x, ts_x, Mp_x] = time_metrics_axis(x, xd, t);
[tr_y, ts_y, Mp_y] = time_metrics_axis(y, yd, t);
[tr_z, ts_z, Mp_z] = time_metrics_axis(z, zd, t);

RiseTime     = [tr_x; tr_y; tr_z];
SettlingTime = [ts_x; ts_y; ts_z];
Overshoot    = [Mp_x; Mp_y; Mp_z];

Axis = ["X";"Y";"Z"];
Controller = repmat(string(nameTag),3,1);

Results = table(Controller, Axis, RMSE, ISE, IAE, RiseTime, SettlingTime, Overshoot);
end

%% =========================================================
function [tr, ts, Mp] = time_metrics_axis(y, r, t)
% Referans sabitse stepinfo; değilse tracking-metrik.

% PID'de tol çok katı olunca isConst false olabiliyor; bu tol daha güvenli:
tol = 1e-3;   % istersen 1e-4 de yapabilirsin
isConst = (max(r)-min(r)) < tol;

if isConst
    % Klasik stepinfo (referans sabit)
    S = stepinfo(y, t, r(end), ...
        "RiseTimeLimits",[0.1 0.9], ...
        "SettlingTimeThreshold",0.02);
    tr = S.RiseTime;
    ts = S.SettlingTime;
    Mp = S.Overshoot;
else
    % Tracking için metrik (referans değişken)
    [tr, ts, Mp] = time_metrics_tracking(y, r, t);
end
end

%% =========================================================
function [tr, ts, Mp] = time_metrics_tracking(y, r, t)
% Tracking metrikleri (referans değişkenken NaN/Inf üretmez)

r0 = r(1);
rf = r(end);
A  = rf - r0;

if abs(A) < 1e-9
    tr = NaN; ts = NaN; Mp = NaN;
    return;
end

% Referansın hareket etmeye başladığı an (t0)
th0  = 0.02 * abs(A);
idx0 = find(abs(r - r0) > th0, 1, 'first');
if isempty(idx0), idx0 = 1; end

tt = t(idx0:end);
yy = y(idx0:end);

% Rise time (10% -> 90%)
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

% Settling time: hata bandı (referans değişim genliğine göre)
band = max(0.02*abs(A), 1e-3);
e = r(idx0:end) - yy;

idxLast = find(abs(e) > band, 1, 'last');
if isempty(idxLast)
    ts = 0;
else
    ts = tt(idxLast) - tt(1);
end

% Overshoot (%)
if A > 0
    Mp = max(0, (max(yy) - rf)/abs(A) * 100);
else
    Mp = max(0, (rf - min(yy))/abs(A) * 100);
end
end