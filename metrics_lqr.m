function Results = metrics_lqr(out)
%METRICS_LQR LQR için X-Y-Z performans metrikleri

t = out.tout(:);
assert(numel(t) >= 2, "tout en az 2 örnek içermeli.");

% Çıkışlar (ortak)
x  = local_to_vec(out.x_data_lqr, t);
y  = local_to_vec(out.y_data_lqr, t);
z  = local_to_vec(out.z_data_lqr, t);

% Referanslar (LQR)
xd = local_to_vec(out.x_desired_lqr, t);
yd = local_to_vec(out.y_desired_lqr, t);
zd = local_to_vec(out.z_desired_lqr, t);

Results = compute_metrics_table(t, x, y, z, xd, yd, zd, "LQR");
end


%% ================= LOCAL HELPERS =================
function v = local_to_vec(sig, t)
t = t(:);

if isa(sig,'timeseries')
    tt = sig.Time(:);
    dd = sig.Data(:);

    if isempty(tt)
        v = zeros(size(t));
        return;
    end
    if numel(tt) < 2
        v = dd(end) * ones(size(t));
        return;
    end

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

ex = xd - x;  ey = yd - y;  ez = zd - z;
T  = max(t(end) - t(1), eps);

ISE  = [trapz(t, ex.^2);       trapz(t, ey.^2);       trapz(t, ez.^2)];
IAE  = [trapz(t, abs(ex));     trapz(t, abs(ey));     trapz(t, abs(ez))];
RMSE = sqrt(ISE / T);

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

r0 = r(1);
rf = r(end);
A  = rf - r0;

if abs(A) < 1e-9
    tr = NaN; ts = NaN; Mp = NaN;
    return;
end

th0 = 0.02 * abs(A);
idx0 = find(abs(r - r0) > th0, 1, 'first');
if isempty(idx0), idx0 = 1; end

tt = t(idx0:end);
yy = y(idx0:end);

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

band = max(0.02*abs(A), 1e-3);
e = r(idx0:end) - yy;

idxLast = find(abs(e) > band, 1, 'last');
if isempty(idxLast)
    ts = 0;
else
    ts = tt(idxLast) - tt(1);
end

if A > 0
    Mp = max(0, (max(yy) - rf)/abs(A) * 100);
else
    Mp = max(0, (rf - min(yy))/abs(A) * 100);
end
end