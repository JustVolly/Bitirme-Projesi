%% =========================================================
% ROBOT KOL VE KÜTLE MERKEZİ GRAFİKLERİ
% PID / LQR / SMC için 4 ayrı figure üretir.
%
% Çıktılar:
% 1) figures/sekil_8_26_kutle_merkezi.png
% 2) figures/kutle_merkezi_degisim_grafigi.png
% 3) figures/sekil_8_24_robot_kol_aci.png
% 4) figures/sekil_8_25_uc_eleman_konumu.png
%
% Gerekli workspace değişkenleri:
% out_pid, out_lqr, out_nominal
% =========================================================

clc;
close all;

%% Çıkış klasörü
outFolder = 'figures';
if ~exist(outFolder, 'dir')
    mkdir(outFolder);
end

%% SMC çıkışını isimlendirme
out_smc = out_nominal;

%% =========================================================
% Zaman vektörleri
% =========================================================

t_pid = getVec(out_pid.tout);
t_lqr = getVec(out_lqr.tout);
t_smc = getVec(out_smc.tout);

%% =========================================================
% PID sinyalleri
% =========================================================

XKM_pid = signalToTime(out_pid.X_KM_PID, t_pid);
ZKM_pid = signalToTime(out_pid.Z_KM_PID, t_pid);

xE_pid = signalToTime(out_pid.efectorx, t_pid);
zE_pid = signalToTime(out_pid.efectorz, t_pid);

theta_pid = atan2(zE_pid, xE_pid);

%% =========================================================
% LQR sinyalleri
% =========================================================

XKM_lqr = signalToTime(out_lqr.X_KM_LQR, t_lqr);
ZKM_lqr = signalToTime(out_lqr.Z_KM_LQR, t_lqr);

xE_lqr = signalToTime(out_lqr.efectorx, t_lqr);
zE_lqr = signalToTime(out_lqr.efectorz, t_lqr);

theta_lqr = atan2(zE_lqr, xE_lqr);

%% =========================================================
% SMC sinyalleri
% =========================================================

XKM_smc = signalToTime(out_smc.X_KM_SMC, t_smc);
ZKM_smc = signalToTime(out_smc.Z_KM_SMC, t_smc);

xE_smc = signalToTime(out_smc.efectorx, t_smc);
zE_smc = signalToTime(out_smc.efectorz, t_smc);

theta_smc = atan2(zE_smc, xE_smc);

%% =========================================================
% 1) Şekil 8.26 - Kütle Merkezi Zaman Değişimi
% Dosya: figures/sekil_8_26_kutle_merkezi.png
% =========================================================

fig1 = figure('Color','w', ...
    'Name','Şekil 8.26 Kütle Merkezi Değişimi', ...
    'Units','normalized', ...
    'Position',[0.10 0.05 0.62 0.85]);

subplot(3,1,1)
plot(t_pid, XKM_pid, 'LineWidth', 1.5); hold on;
plot(t_pid, ZKM_pid, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('PID - Kütle Merkezi Değişimi');
legend('X_{KM}', 'Z_{KM}', 'Location', 'best');

subplot(3,1,2)
plot(t_lqr, XKM_lqr, 'LineWidth', 1.5); hold on;
plot(t_lqr, ZKM_lqr, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('LQR - Kütle Merkezi Değişimi');
legend('X_{KM}', 'Z_{KM}', 'Location', 'best');

subplot(3,1,3)
plot(t_smc, XKM_smc, 'LineWidth', 1.5); hold on;
plot(t_smc, ZKM_smc, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('Kayan Kipli Kontrol - Kütle Merkezi Değişimi');
legend('X_{KM}', 'Z_{KM}', 'Location', 'best');

sgtitle('Kütle Merkezi Değişimi');

exportgraphics(fig1, fullfile(outFolder, 'sekil_8_26_kutle_merkezi.png'), 'Resolution', 300);

%% =========================================================
% 2) Kütle Merkezi Düzlem Değişimi
% Dosya: figures/kutle_merkezi_degisim_grafigi.png
% =========================================================

fig2 = figure('Color','w', ...
    'Name','Kütle Merkezi Düzlem Değişimi', ...
    'Units','normalized', ...
    'Position',[0.10 0.05 0.62 0.85]);

subplot(3,1,1)
plot(XKM_pid, ZKM_pid, 'LineWidth', 1.5); hold on;
plot(XKM_pid(1), ZKM_pid(1), 'o', 'MarkerSize', 6, 'LineWidth', 1.2);
plot(XKM_pid(end), ZKM_pid(end), 's', 'MarkerSize', 6, 'LineWidth', 1.2);
grid on;
xlabel('X_{KM} (m)');
ylabel('Z_{KM} (m)');
title('PID - Kütle Merkezi Düzlem Değişimi');
legend('Yörünge', 'Başlangıç', 'Bitiş', 'Location', 'best');
axis equal;

subplot(3,1,2)
plot(XKM_lqr, ZKM_lqr, 'LineWidth', 1.5); hold on;
plot(XKM_lqr(1), ZKM_lqr(1), 'o', 'MarkerSize', 6, 'LineWidth', 1.2);
plot(XKM_lqr(end), ZKM_lqr(end), 's', 'MarkerSize', 6, 'LineWidth', 1.2);
grid on;
xlabel('X_{KM} (m)');
ylabel('Z_{KM} (m)');
title('LQR - Kütle Merkezi Düzlem Değişimi');
legend('Yörünge', 'Başlangıç', 'Bitiş', 'Location', 'best');
axis equal;

subplot(3,1,3)
plot(XKM_smc, ZKM_smc, 'LineWidth', 1.5); hold on;
plot(XKM_smc(1), ZKM_smc(1), 'o', 'MarkerSize', 6, 'LineWidth', 1.2);
plot(XKM_smc(end), ZKM_smc(end), 's', 'MarkerSize', 6, 'LineWidth', 1.2);
grid on;
xlabel('X_{KM} (m)');
ylabel('Z_{KM} (m)');
title('Kayan Kipli Kontrol - Kütle Merkezi Düzlem Değişimi');
legend('Yörünge', 'Başlangıç', 'Bitiş', 'Location', 'best');
axis equal;

sgtitle('Kütle Merkezi Düzlem Değişimi');

exportgraphics(fig2, fullfile(outFolder, 'kutle_merkezi_degisim_grafigi.png'), 'Resolution', 300);

%% =========================================================
% 3) Şekil 8.24 - Robot Kol Açısı
% Dosya: figures/sekil_8_24_robot_kol_aci.png
%
% Not:
% Output içinde doğrudan robot kol açısı olmadığı için
% theta = atan2(Z_effector, X_effector) ile hesaplanmıştır.
% =========================================================

fig3 = figure('Color','w', ...
    'Name','Şekil 8.24 Robot Kol Açısı', ...
    'Units','normalized', ...
    'Position',[0.10 0.05 0.62 0.85]);

subplot(3,1,1)
plot(t_pid, theta_pid, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('PID - Robot Kol Açısı');
legend('\theta_{arm}', 'Location', 'best');

subplot(3,1,2)
plot(t_lqr, theta_lqr, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('LQR - Robot Kol Açısı');
legend('\theta_{arm}', 'Location', 'best');

subplot(3,1,3)
plot(t_smc, theta_smc, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('Kayan Kipli Kontrol - Robot Kol Açısı');
legend('\theta_{arm}', 'Location', 'best');

sgtitle('Robot Kol Açısı');

exportgraphics(fig3, fullfile(outFolder, 'sekil_8_24_robot_kol_aci.png'), 'Resolution', 300);

%% =========================================================
% 4) Şekil 8.25 - Uç Eleman Düzlem Konumu
% Dosya: figures/sekil_8_25_uc_eleman_konumu.png
% =========================================================

fig4 = figure('Color','w', ...
    'Name','Şekil 8.25 Uç Eleman Düzlem Konumu', ...
    'Units','normalized', ...
    'Position',[0.10 0.05 0.62 0.85]);

subplot(3,1,1)
plot(xE_pid, zE_pid, 'LineWidth', 1.5); hold on;
plot(xE_pid(1), zE_pid(1), 'o', 'MarkerSize', 6, 'LineWidth', 1.2);
plot(xE_pid(end), zE_pid(end), 's', 'MarkerSize', 6, 'LineWidth', 1.2);
grid on;
xlabel('X_{effector} (m)');
ylabel('Z_{effector} (m)');
title('PID - Uç Eleman Düzlem Konumu');
legend('Yörünge', 'Başlangıç', 'Bitiş', 'Location', 'best');
axis equal;

subplot(3,1,2)
plot(xE_lqr, zE_lqr, 'LineWidth', 1.5); hold on;
plot(xE_lqr(1), zE_lqr(1), 'o', 'MarkerSize', 6, 'LineWidth', 1.2);
plot(xE_lqr(end), zE_lqr(end), 's', 'MarkerSize', 6, 'LineWidth', 1.2);
grid on;
xlabel('X_{effector} (m)');
ylabel('Z_{effector} (m)');
title('LQR - Uç Eleman Düzlem Konumu');
legend('Yörünge', 'Başlangıç', 'Bitiş', 'Location', 'best');
axis equal;

subplot(3,1,3)
plot(xE_smc, zE_smc, 'LineWidth', 1.5); hold on;
plot(xE_smc(1), zE_smc(1), 'o', 'MarkerSize', 6, 'LineWidth', 1.2);
plot(xE_smc(end), zE_smc(end), 's', 'MarkerSize', 6, 'LineWidth', 1.2);
grid on;
xlabel('X_{effector} (m)');
ylabel('Z_{effector} (m)');
title('Kayan Kipli Kontrol - Uç Eleman Düzlem Konumu');
legend('Yörünge', 'Başlangıç', 'Bitiş', 'Location', 'best');
axis equal;

sgtitle('Uç Eleman Düzlem Konumu');

exportgraphics(fig4, fullfile(outFolder, 'sekil_8_25_uc_eleman_konumu.png'), 'Resolution', 300);

disp('İstenen 4 grafik başarıyla oluşturuldu:');
disp('1) figures/sekil_8_26_kutle_merkezi.png');
disp('2) figures/kutle_merkezi_degisim_grafigi.png');
disp('3) figures/sekil_8_24_robot_kol_aci.png');
disp('4) figures/sekil_8_25_uc_eleman_konumu.png');

%% =========================================================
% Yardımcı Fonksiyonlar
% =========================================================

function y = getVec(sig)

    if isa(sig, 'timeseries')
        y = sig.Data;

    elseif isa(sig, 'Simulink.SimulationData.Signal')
        y = sig.Values.Data;

    else
        y = sig;
    end

    y = squeeze(y);
    y = y(:);
end

function yout = signalToTime(sig, t)

    t = t(:);

    if isa(sig, 'timeseries')
        tin = sig.Time;
        y = sig.Data;

    elseif isa(sig, 'Simulink.SimulationData.Signal')
        tin = sig.Values.Time;
        y = sig.Values.Data;

    else
        tin = t;
        y = sig;
    end

    tin = squeeze(tin);
    tin = tin(:);

    y = squeeze(y);
    y = y(:);

    if isempty(y)
        yout = zeros(size(t));
        return;
    end

    if isscalar(y)
        yout = y * ones(size(t));
        return;
    end

    if numel(tin) ~= numel(y)
        tin = linspace(t(1), t(end), numel(y))';
    end

    if numel(y) == numel(t) && numel(tin) == numel(t)
        if max(abs(tin - t)) < 1e-9
            yout = y;
            return;
        end
    end

    yout = interp1(tin, y, t, 'linear', 'extrap');
    yout = yout(:);
end