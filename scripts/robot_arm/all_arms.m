%% =========================================================
% ROBOT KOL + KÜTLE MERKEZİ GRAFİKLERİ
% PID / LQR / SMC için
% Her figure içinde 3 subplot vardır.
%
% Çıktılar:
% 1) figures/robot_kol_uc_eleman_konumu.png
% 2) figures/sekil_8_26_kutle_merkezi.png
% 3) figures/kutle_merkezi_degisim_grafigi.png
% 4) figures/sekil_8_24_robot_kol_aci.png
% 5) figures/sekil_8_25_uc_eleman_konumu.png
% =========================================================

clc;
close all;

%% SMC output adını netleştir
out_smc = out_nominal;

%% Çıkış klasörü
outFolder = 'figures';
if ~exist(outFolder, 'dir')
    mkdir(outFolder);
end

%% =========================================================
% Ortak zaman vektörleri
% =========================================================

t_pid = vec(out_pid.tout);
t_lqr = vec(out_lqr.tout);
t_smc = vec(out_smc.tout);

%% =========================================================
% PID sinyalleri
% =========================================================

[txE_pid, xE_pid_raw] = getSignalWithTime(out_pid.efectorx, t_pid);
[tzE_pid, zE_pid_raw] = getSignalWithTime(out_pid.efectorz, t_pid);

[tXKM_pid, XKM_pid_raw] = getSignalWithTime(out_pid.X_KM_PID, t_pid);
[tZKM_pid, ZKM_pid_raw] = getSignalWithTime(out_pid.Z_KM_PID, t_pid);

xE_pid   = alignToTime(txE_pid,   xE_pid_raw,   t_pid);
zE_pid   = alignToTime(tzE_pid,   zE_pid_raw,   t_pid);
XKM_pid  = alignToTime(tXKM_pid,  XKM_pid_raw,  t_pid);
ZKM_pid  = alignToTime(tZKM_pid,  ZKM_pid_raw,  t_pid);

%% =========================================================
% LQR sinyalleri
% =========================================================

[txE_lqr, xE_lqr_raw] = getSignalWithTime(out_lqr.efectorx, t_lqr);
[tzE_lqr, zE_lqr_raw] = getSignalWithTime(out_lqr.efectorz, t_lqr);

[tXKM_lqr, XKM_lqr_raw] = getSignalWithTime(out_lqr.X_KM_LQR, t_lqr);
[tZKM_lqr, ZKM_lqr_raw] = getSignalWithTime(out_lqr.Z_KM_LQR, t_lqr);

xE_lqr   = alignToTime(txE_lqr,   xE_lqr_raw,   t_lqr);
zE_lqr   = alignToTime(tzE_lqr,   zE_lqr_raw,   t_lqr);
XKM_lqr  = alignToTime(tXKM_lqr,  XKM_lqr_raw,  t_lqr);
ZKM_lqr  = alignToTime(tZKM_lqr,  ZKM_lqr_raw,  t_lqr);

%% =========================================================
% SMC sinyalleri
% =========================================================

[txE_smc, xE_smc_raw] = getSignalWithTime(out_smc.efectorx, t_smc);
[tzE_smc, zE_smc_raw] = getSignalWithTime(out_smc.efectorz, t_smc);

[tXKM_smc, XKM_smc_raw] = getSignalWithTime(out_smc.X_KM_SMC, t_smc);
[tZKM_smc, ZKM_smc_raw] = getSignalWithTime(out_smc.Z_KM_SMC, t_smc);

xE_smc   = alignToTime(txE_smc,   xE_smc_raw,   t_smc);
zE_smc   = alignToTime(tzE_smc,   zE_smc_raw,   t_smc);
XKM_smc  = alignToTime(tXKM_smc,  XKM_smc_raw,  t_smc);
ZKM_smc  = alignToTime(tZKM_smc,  ZKM_smc_raw,  t_smc);

%% =========================================================
% 1) robot_kol_uc_eleman_konumu.png
% Zaman ekseninde X_effector ve Z_effector
% =========================================================

fig1 = figure('Color','w','Name','Robot Kol Uç Eleman Konumu', ...
    'Units','normalized','Position',[0.10 0.05 0.62 0.85]);

subplot(3,1,1)
plot(t_pid, xE_pid, 'LineWidth', 1.5); hold on;
plot(t_pid, zE_pid, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('PID - Robot Kol Uç Eleman Konumu');
legend('X_{effector}','Z_{effector}','Location','best');

subplot(3,1,2)
plot(t_lqr, xE_lqr, 'LineWidth', 1.5); hold on;
plot(t_lqr, zE_lqr, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('LQR - Robot Kol Uç Eleman Konumu');
legend('X_{effector}','Z_{effector}','Location','best');

subplot(3,1,3)
plot(t_smc, xE_smc, 'LineWidth', 1.5); hold on;
plot(t_smc, zE_smc, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('Kayan Kipli Kontrol - Robot Kol Uç Eleman Konumu');
legend('X_{effector}','Z_{effector}','Location','best');

sgtitle('Robot Kol Uç Eleman Konumu');
exportgraphics(fig1, fullfile(outFolder,'robot_kol_uc_eleman_konumu.png'), 'Resolution', 300);

%% =========================================================
% 2) sekil_8_26_kutle_merkezi.png
% Zaman ekseninde X_KM ve Z_KM
% =========================================================

fig2 = figure('Color','w','Name','Kütle Merkezi Değişimi', ...
    'Units','normalized','Position',[0.10 0.05 0.62 0.85]);

subplot(3,1,1)
plot(t_pid, XKM_pid, 'LineWidth', 1.5); hold on;
plot(t_pid, ZKM_pid, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('PID - Kütle Merkezi Değişimi');
legend('X_{KM}','Z_{KM}','Location','best');

subplot(3,1,2)
plot(t_lqr, XKM_lqr, 'LineWidth', 1.5); hold on;
plot(t_lqr, ZKM_lqr, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('LQR - Kütle Merkezi Değişimi');
legend('X_{KM}','Z_{KM}','Location','best');

subplot(3,1,3)
plot(t_smc, XKM_smc, 'LineWidth', 1.5); hold on;
plot(t_smc, ZKM_smc, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('Kayan Kipli Kontrol - Kütle Merkezi Değişimi');
legend('X_{KM}','Z_{KM}','Location','best');

sgtitle('Kütle Merkezi Değişimi');
exportgraphics(fig2, fullfile(outFolder,'sekil_8_26_kutle_merkezi.png'), 'Resolution', 300);

%% =========================================================
% 3) kutle_merkezi_degisim_grafigi.png
% X_KM - Z_KM düzleminde değişim
% =========================================================

fig3 = figure('Color','w','Name','Kütle Merkezi Düzlem Hareketi', ...
    'Units','normalized','Position',[0.10 0.05 0.62 0.85]);

subplot(3,1,1)
plot(XKM_pid, ZKM_pid, 'LineWidth', 1.5); hold on;
plot(XKM_pid(1), ZKM_pid(1), 'o', 'MarkerSize', 6, 'LineWidth', 1.2);
plot(XKM_pid(end), ZKM_pid(end), 's', 'MarkerSize', 6, 'LineWidth', 1.2);
grid on;
xlabel('X_{KM} (m)');
ylabel('Z_{KM} (m)');
title('PID - Kütle Merkezi Düzlem Değişimi');
legend('Yörünge','Başlangıç','Bitiş','Location','best');
axis equal;

subplot(3,1,2)
plot(XKM_lqr, ZKM_lqr, 'LineWidth', 1.5); hold on;
plot(XKM_lqr(1), ZKM_lqr(1), 'o', 'MarkerSize', 6, 'LineWidth', 1.2);
plot(XKM_lqr(end), ZKM_lqr(end), 's', 'MarkerSize', 6, 'LineWidth', 1.2);
grid on;
xlabel('X_{KM} (m)');
ylabel('Z_{KM} (m)');
title('LQR - Kütle Merkezi Düzlem Değişimi');
legend('Yörünge','Başlangıç','Bitiş','Location','best');
axis equal;

subplot(3,1,3)
plot(XKM_smc, ZKM_smc, 'LineWidth', 1.5); hold on;
plot(XKM_smc(1), ZKM_smc(1), 'o', 'MarkerSize', 6, 'LineWidth', 1.2);
plot(XKM_smc(end), ZKM_smc(end), 's', 'MarkerSize', 6, 'LineWidth', 1.2);
grid on;
xlabel('X_{KM} (m)');
ylabel('Z_{KM} (m)');
title('Kayan Kipli Kontrol - Kütle Merkezi Düzlem Değişimi');
legend('Yörünge','Başlangıç','Bitiş','Location','best');
axis equal;

sgtitle('Kütle Merkezi Düzlem Değişimi');
exportgraphics(fig3, fullfile(outFolder,'kutle_merkezi_degisim_grafigi.png'), 'Resolution', 300);

%% =========================================================
% 4) sekil_8_24_robot_kol_aci.png
% Robot kol açısı = atan2(Z_effector, X_effector)
% =========================================================

theta_pid = atan2(zE_pid, xE_pid);
theta_lqr = atan2(zE_lqr, xE_lqr);
theta_smc = atan2(zE_smc, xE_smc);

fig4 = figure('Color','w','Name','Robot Kol Açısı', ...
    'Units','normalized','Position',[0.10 0.05 0.62 0.85]);

subplot(3,1,1)
plot(t_pid, theta_pid, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('PID - Robot Kol Açısı');
legend('\theta','Location','best');

subplot(3,1,2)
plot(t_lqr, theta_lqr, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('LQR - Robot Kol Açısı');
legend('\theta','Location','best');

subplot(3,1,3)
plot(t_smc, theta_smc, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('Kayan Kipli Kontrol - Robot Kol Açısı');
legend('\theta','Location','best');

sgtitle('Robot Kol Açısı');
exportgraphics(fig4, fullfile(outFolder,'sekil_8_24_robot_kol_aci.png'), 'Resolution', 300);

%% =========================================================
% 5) sekil_8_25_uc_eleman_konumu.png
% Uç elemanın X-Z düzlemindeki hareketi
% =========================================================

fig5 = figure('Color','w','Name','Uç Eleman Düzlem Konumu', ...
    'Units','normalized','Position',[0.10 0.05 0.62 0.85]);

subplot(3,1,1)
plot(xE_pid, zE_pid, 'LineWidth', 1.5); hold on;
plot(xE_pid(1), zE_pid(1), 'o', 'MarkerSize', 6, 'LineWidth', 1.2);
plot(xE_pid(end), zE_pid(end), 's', 'MarkerSize', 6, 'LineWidth', 1.2);
grid on;
xlabel('X_{effector} (m)');
ylabel('Z_{effector} (m)');
title('PID - Uç Eleman Düzlem Konumu');
legend('Yörünge','Başlangıç','Bitiş','Location','best');
axis equal;

subplot(3,1,2)
plot(xE_lqr, zE_lqr, 'LineWidth', 1.5); hold on;
plot(xE_lqr(1), zE_lqr(1), 'o', 'MarkerSize', 6, 'LineWidth', 1.2);
plot(xE_lqr(end), zE_lqr(end), 's', 'MarkerSize', 6, 'LineWidth', 1.2);
grid on;
xlabel('X_{effector} (m)');
ylabel('Z_{effector} (m)');
title('LQR - Uç Eleman Düzlem Konumu');
legend('Yörünge','Başlangıç','Bitiş','Location','best');
axis equal;

subplot(3,1,3)
plot(xE_smc, zE_smc, 'LineWidth', 1.5); hold on;
plot(xE_smc(1), zE_smc(1), 'o', 'MarkerSize', 6, 'LineWidth', 1.2);
plot(xE_smc(end), zE_smc(end), 's', 'MarkerSize', 6, 'LineWidth', 1.2);
grid on;
xlabel('X_{effector} (m)');
ylabel('Z_{effector} (m)');
title('Kayan Kipli Kontrol - Uç Eleman Düzlem Konumu');
legend('Yörünge','Başlangıç','Bitiş','Location','best');
axis equal;

sgtitle('Uç Eleman Düzlem Konumu');
exportgraphics(fig5, fullfile(outFolder,'sekil_8_25_uc_eleman_konumu.png'), 'Resolution', 300);

disp('Tüm grafikler başarıyla oluşturuldu.');

%% =========================================================
% Yardımcı fonksiyonlar
% =========================================================

function y = vec(x)

    if isa(x, 'timeseries')
        y = x.Data;

    elseif isa(x, 'Simulink.SimulationData.Signal')
        y = x.Values.Data;

    else
        y = x;
    end

    y = squeeze(y);
    y = y(:);
end

function [t_sig, y] = getSignalWithTime(sig, defaultTime)

    if isa(sig, 'timeseries')
        t_sig = sig.Time;
        y = sig.Data;

    elseif isa(sig, 'Simulink.SimulationData.Signal')
        t_sig = sig.Values.Time;
        y = sig.Values.Data;

    else
        t_sig = defaultTime;
        y = sig;
    end

    t_sig = squeeze(t_sig);
    t_sig = t_sig(:);

    y = squeeze(y);
    y = y(:);

    % Eğer zaman ile sinyal uzunluğu uyuşmuyorsa varsayılan zamanı kullanma.
    % Bu durumda daha sonra interpolation yerine kırpma/uzatma yapılacak.
    if numel(t_sig) ~= numel(y)
        t_sig = linspace(defaultTime(1), defaultTime(end), numel(y))';
    end
end

function yout = alignToTime(tin, yin, tout)

    tin  = tin(:);
    yin  = yin(:);
    tout = tout(:);

    if isempty(yin)
        yout = zeros(size(tout));
        return;
    end

    if isscalar(yin)
        yout = yin * ones(size(tout));
        return;
    end

    if numel(tin) ~= numel(yin)
        tin = linspace(tout(1), tout(end), numel(yin))';
    end

    if numel(yin) == numel(tout) && numel(tin) == numel(tout)
        if max(abs(tin - tout)) < 1e-9
            yout = yin;
            return;
        end
    end

    yout = interp1(tin, yin, tout, 'linear', 'extrap');
    yout = yout(:);
end