t = out.tout(:);

x  = local_to_vec(out.x_data_sliding, t);
y  = local_to_vec(out.y_data_sliding, t);
z  = local_to_vec(out.z_data_sliding, t);

xd = local_to_vec(out.x_desired_sliding, t);
yd = local_to_vec(out.y_desired_sliding, t);
zd = local_to_vec(out.z_desired_sliding, t);

ex = xd - x;  ey = yd - y;  ez = zd - z;
T  = t(end) - t(1);

ISE  = [trapz(t, ex.^2); trapz(t, ey.^2); trapz(t, ez.^2)];
IAE  = [trapz(t, abs(ex)); trapz(t, abs(ey)); trapz(t, abs(ez))];
RMSE = sqrt(ISE / T);

% Referans sabitse stepinfo anlamlıdır
tol = 1e-6;
isConst = [(max(xd)-min(xd))<tol; (max(yd)-min(yd))<tol; (max(zd)-min(zd))<tol];

RiseTime = NaN(3,1); SettlingTime = NaN(3,1); Overshoot = NaN(3,1);

if isConst(1), S=stepinfo(x,t,xd(end)); RiseTime(1)=S.RiseTime; SettlingTime(1)=S.SettlingTime; Overshoot(1)=S.Overshoot; end
if isConst(2), S=stepinfo(y,t,yd(end)); RiseTime(2)=S.RiseTime; SettlingTime(2)=S.SettlingTime; Overshoot(2)=S.Overshoot; end
if isConst(3), S=stepinfo(z,t,zd(end)); RiseTime(3)=S.RiseTime; SettlingTime(3)=S.SettlingTime; Overshoot(3)=S.Overshoot; end

Axis = ["X";"Y";"Z"];
Results = table(Axis, RMSE, ISE, IAE, RiseTime, SettlingTime, Overshoot)
