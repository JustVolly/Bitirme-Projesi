function Results = metrics_tracking(out, controllerName, x_d_name, y_d_name, z_d_name, x_name, y_name, z_name)
% Results = metrics_tracking(out,"SMC","x_desired_sliding","y_desired_sliding","z_desired_sliding", ...
%                            "x_data_sliding","y_data_sliding","z_data_sliding");

% ===== Varsayılan çıkış isimleri =====
if nargin < 6 || isempty(x_name), x_name = "x_data"; end
if nargin < 7 || isempty(y_name), y_name = "y_data"; end
if nargin < 8 || isempty(z_name), z_name = "z_data"; end

t = out.tout(:);
Tsim = t(end) - t(1);

% ===== Sinyal çek =====
x  = local_to_vec( getOut(out, x_name), t );
y  = local_to_vec( getOut(out, y_name), t );
z  = local_to_vec( getOut(out, z_name), t );

xd = local_to_vec( getOut(out, x_d_name), t );
yd = local_to_vec( getOut(out, y_d_name), t );
zd = local_to_vec( getOut(out, z_d_name), t );

% ===== Hata metrikleri =====
ex = xd - x;  ey = yd - y;  ez = zd - z;

ISE  = [trapz(t, ex.^2); trapz(t, ey.^2); trapz(t, ez.^2)];
IAE  = [trapz(t, abs(ex)); trapz(t, abs(ey)); trapz(t, abs(ez))];
RMSE = sqrt(ISE / max(Tsim, eps));

% ===== Band (2% final step büyüklüğü) =====
eps_x = band2pct(xd);
eps_y = band2pct(yd);
eps_z = band2pct(zd);

% ===== Rise/Settling/Overshoot (final referansa göre) =====
[tr_x, ts_x, Mp_x] = tracking_step_metrics(t, x, xd, eps_x);
[tr_y, ts_y, Mp_y] = tracking_step_metrics(t, y, yd, eps_y);
[tr_z, ts_z, Mp_z] = tracking_step_metrics(t, z, zd, eps_z);

Axis = ["X";"Y";"Z"];
Controller = repmat(string(controllerName),3,1);

RiseTime     = [tr_x; tr_y; tr_z];
SettlingTime = [ts_x; ts_y; ts_z];
Overshoot    = [Mp_x; Mp_y; Mp_z];

Results = table(Controller, Axis, RMSE, ISE, IAE, RiseTime, SettlingTime, Overshoot);

end

% ===================== yardımcılar =====================

function sig = getOut(out, name)
name = string(name);
if isprop(out, name)
    sig = out.(name);
else
    disp("Bu sinyal out içinde yok: " + name);
    disp("Mevcut sinyaller:");
    disp(out.who);
    error("Sinyal bulunamadı. out.who listesinden doğru ismi gir.");
end
end

function v = local_to_vec(sig, t)
t = t(:);

if isa(sig,'timeseries')
    tt = sig.Time(:);
    dd = sig.Data(:);

    % tek nokta gelirse interp1 patlar -> sabit kabul et
    if numel(tt) < 2
        v = dd(1) * ones(size(t));
        v = fillmissing(v,'constant',0);
        return;
    end

    v = interp1(tt, dd, t, 'linear', 'extrap');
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

function epsBand = band2pct(yd)
% 2% bandı step genliğine göre seç
y0 = yd(1);
yF = yd(end);
amp = abs(yF - y0);
epsBand = max(0.02*amp, 1e-3);  % en az 1 mm
end

