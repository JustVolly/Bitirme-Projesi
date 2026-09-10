function Results = metrics_sliding(out)
%METRICS_SLIDING  Sliding Mode için X-Y-Z performans metrikleri (RMSE, ISE, IAE, stepinfo)

t = out.tout(:);
assert(numel(t) >= 2, "tout en az 2 örnek içermeli.");

% Çıkışlar (ortak)
x  = local_to_vec(out.x_data, t);
y  = local_to_vec(out.y_data, t);
z  = local_to_vec(out.z_data, t);

% Referanslar (Sliding Mode)
xd = local_to_vec(out.x_desired_sliding, t);
yd = local_to_vec(out.y_desired_sliding, t);
zd = local_to_vec(out.z_desired_sliding, t);

[Results] = compute_metrics_table(t, x, y, z, xd, yd, zd, "SMC");

end

%% ================= LOCAL HELPERS =================
function v = local_to_vec(sig, t)
if isa(sig,'timeseries')
    tt = sig.Time(:);
    dd = sig.Data(:);

    if isempty(tt)
        v = zeros(size(t));
        return;
    end

    if numel(tt) == 1
        v = dd(1) * ones(size(t));
        return;
    end

    [tt_u, ia] = unique(tt, 'stable');
    dd_u = dd(ia);

    v = interp1(tt_u, dd_u, t, 'linear', 'extrap');
else
    v = sig(:);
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
T  = t(end) - t(1);
T  = max(T, eps);

ISE  = [trapz(t, ex.^2);       trapz(t, ey.^2);       trapz(t, ez.^2)];
IAE  = [trapz(t, abs(ex));     trapz(t, abs(ey));     trapz(t, abs(ez))];
RMSE = sqrt(ISE / T);

tol = 1e-6;
isConst = [(max(xd)-min(xd))<tol; (max(yd)-min(yd))<tol; (max(zd)-min(zd))<tol];

RiseTime = NaN(3,1); SettlingTime = NaN(3,1); Overshoot = NaN(3,1);

if isConst(1), S=stepinfo(x,t,xd(end)); RiseTime(1)=S.RiseTime; SettlingTime(1)=S.SettlingTime; Overshoot(1)=S.Overshoot; end
if isConst(2), S=stepinfo(y,t,yd(end)); RiseTime(2)=S.RiseTime; SettlingTime(2)=S.SettlingTime; Overshoot(2)=S.Overshoot; end
if isConst(3), S=stepinfo(z,t,zd(end)); RiseTime(3)=S.RiseTime; SettlingTime(3)=S.SettlingTime; Overshoot(3)=S.Overshoot; end

Axis = ["X";"Y";"Z"];
Controller = repmat(string(controllerName),3,1);

Results = table(Controller, Axis, RMSE, ISE, IAE, RiseTime, SettlingTime, Overshoot);

end