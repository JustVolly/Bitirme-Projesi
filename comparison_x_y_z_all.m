%% =========================================================
% Şekil 8.28 - Normal ve Rüzgarlı Durumda PID-LQR-SMC Karşılaştırması
% Tek figure, 3 subplot:
% x, y, z eksenleri
%
% Gerekli workspace değişkenleri:
% out_pid, out_lqr, out_nominal
% pid_wind, lqr_wind, smc_wind
%
% Çıktı:
% figures/sekil_8_28_ruzgar_karsilastirma_guncel.png
% =========================================================

clc;
close all;

%% Çıkış klasörü
outFolder = 'figures';
if ~isfolder(outFolder)
    mkdir(outFolder);
end

%% =========================================================
% NORMAL KOŞUM VERİLERİ
% =========================================================

% PID normal
[t_pid_n, x_pid_n] = getSignalWithTime(out_pid, 'x_data_pid');
[~,       y_pid_n] = getSignalWithTime(out_pid, 'y_data_pid');
[~,       z_pid_n] = getSignalWithTime(out_pid, 'z_data_pid');

% LQR normal
[t_lqr_n, x_lqr_n] = getSignalWithTime(out_lqr, 'x_data_lqr');
[~,       y_lqr_n] = getSignalWithTime(out_lqr, 'y_data_lqr');
[~,       z_lqr_n] = getSignalWithTime(out_lqr, 'z_data_lqr');

% SMC normal
[t_smc_n, x_smc_n] = getSignalWithTime(out_nominal, 'x_out');
[~,       y_smc_n] = getSignalWithTime(out_nominal, 'y_out');
[~,       z_smc_n] = getSignalWithTime(out_nominal, 'z_out');

%% =========================================================
% RÜZGARLI KOŞUM VERİLERİ
% =========================================================

% PID rüzgarlı
[t_pid_w, x_pid_w] = getSignalWithTime(pid_wind, 'x_data_pid');
[~,       y_pid_w] = getSignalWithTime(pid_wind, 'y_data_pid');
[~,       z_pid_w] = getSignalWithTime(pid_wind, 'z_data_pid');

% LQR rüzgarlı
[t_lqr_w, x_lqr_w] = getSignalWithTime(lqr_wind, 'x_data_lqr');
[~,       y_lqr_w] = getSignalWithTime(lqr_wind, 'y_data_lqr');
[~,       z_lqr_w] = getSignalWithTime(lqr_wind, 'z_data_lqr');

% SMC rüzgarlı
[t_smc_w, x_smc_w] = getSignalWithTime(smc_wind, 'x_out');
[~,       y_smc_w] = getSignalWithTime(smc_wind, 'y_out');
[~,       z_smc_w] = getSignalWithTime(smc_wind, 'z_out');

%% =========================================================
% REFERANS VERİLERİ
% Referans PID normal koşumundan alınır.
% =========================================================

[t_ref, x_ref] = getSignalWithTime(out_pid, 'x_des_out');
[~,     y_ref] = getSignalWithTime(out_pid, 'y_des_out');
[~,     z_ref] = getSignalWithTime(out_pid, 'z_des_out');

%% =========================================================
% GRAFİK
% =========================================================

fig = figure('Color','w', ...
    'Name','Sekil8', ...
    'Units','normalized', ...
    'Position',[0.06 0.05 0.78 0.86]);

tiledlayout(3,1,'TileSpacing','compact','Padding','compact');

%% ---------------------------------------------------------
% x ekseni
% ---------------------------------------------------------
nexttile;

plot(t_pid_n, x_pid_n, 'LineWidth', 1.35); hold on;
plot(t_pid_w, x_pid_w, '--', 'LineWidth', 1.35);

plot(t_lqr_n, x_lqr_n, 'LineWidth', 1.35);
plot(t_lqr_w, x_lqr_w, '--', 'LineWidth', 1.35);

plot(t_smc_n, x_smc_n, 'LineWidth', 1.35);
plot(t_smc_w, x_smc_w, '--', 'LineWidth', 1.35);

plot(t_ref, x_ref, 'k:', 'LineWidth', 1.8);

grid on;
xlabel('Zaman (s)');
ylabel('x (m)');
title('x Ekseni Konum Takibi');
legend( ...
    'PID Normal', 'PID Rüzgarlı', ...
    'LQR Normal', 'LQR Rüzgarlı', ...
    'SMC Normal', 'SMC Rüzgarlı', ...
    'x_{ref}', ...
    'Location','best');
setNiceYLim({x_pid_n,x_pid_w,x_lqr_n,x_lqr_w,x_smc_n,x_smc_w,x_ref});

%% ---------------------------------------------------------
% y ekseni
% ---------------------------------------------------------
nexttile;

plot(t_pid_n, y_pid_n, 'LineWidth', 1.35); hold on;
plot(t_pid_w, y_pid_w, '--', 'LineWidth', 1.35);

plot(t_lqr_n, y_lqr_n, 'LineWidth', 1.35);
plot(t_lqr_w, y_lqr_w, '--', 'LineWidth', 1.35);

plot(t_smc_n, y_smc_n, 'LineWidth', 1.35);
plot(t_smc_w, y_smc_w, '--', 'LineWidth', 1.35);

plot(t_ref, y_ref, 'k:', 'LineWidth', 1.8);

grid on;
xlabel('Zaman (s)');
ylabel('y (m)');
title('y Ekseni Konum Takibi');
legend( ...
    'PID Normal', 'PID Rüzgarlı', ...
    'LQR Normal', 'LQR Rüzgarlı', ...
    'SMC Normal', 'SMC Rüzgarlı', ...
    'y_{ref}', ...
    'Location','best');
setNiceYLim({y_pid_n,y_pid_w,y_lqr_n,y_lqr_w,y_smc_n,y_smc_w,y_ref});

%% ---------------------------------------------------------
% z ekseni
% ---------------------------------------------------------
nexttile;

plot(t_pid_n, z_pid_n, 'LineWidth', 1.35); hold on;
plot(t_pid_w, z_pid_w, '--', 'LineWidth', 1.35);

plot(t_lqr_n, z_lqr_n, 'LineWidth', 1.35);
plot(t_lqr_w, z_lqr_w, '--', 'LineWidth', 1.35);

plot(t_smc_n, z_smc_n, 'LineWidth', 1.35);
plot(t_smc_w, z_smc_w, '--', 'LineWidth', 1.35);

plot(t_ref, z_ref, 'k:', 'LineWidth', 1.8);

grid on;
xlabel('Zaman (s)');
ylabel('z (m)');
title('z Ekseni Konum Takibi');
legend( ...
    'PID Normal', 'PID Rüzgarlı', ...
    'LQR Normal', 'LQR Rüzgarlı', ...
    'SMC Normal', 'SMC Rüzgarlı', ...
    'z_{ref}', ...
    'Location','best');
setNiceYLim({z_pid_n,z_pid_w,z_lqr_n,z_lqr_w,z_smc_n,z_smc_w,z_ref});

sgtitle('Normal ve Rüzgarlı Durumda PID, LQR ve Kayan Kipli Kontrol Karşılaştırması');

%% Kaydet
exportgraphics(fig, fullfile(outFolder, 'sekil_8_28_ruzgar_karsilastirma_guncel.png'), 'Resolution', 300);

disp('Grafik başarıyla kaydedildi:');
disp(fullfile(outFolder, 'sekil_8_28_ruzgar_karsilastirma_guncel.png'));

%% =========================================================
% Yardımcı Fonksiyonlar
% =========================================================

function [t, y] = getSignalWithTime(simOut, sigName)

    % Ana zaman vektörü
    try
        tout = simOut.tout;
    catch
        tout = simOut.get('tout');
    end
    tout = vec(tout);

    % Sinyal çekme
    try
        sig = simOut.(sigName);
    catch
        sig = simOut.get(sigName);
    end

    % Sinyal formatına göre zaman ve veri alma
    if isa(sig, 'timeseries')
        t = sig.Time;
        y = sig.Data;

    elseif isa(sig, 'Simulink.SimulationData.Signal')
        t = sig.Values.Time;
        y = sig.Values.Data;

    else
        t = tout;
        y = sig;
    end

    t = vec(t);
    y = vec(y);

    % Eğer zaman ve sinyal uzunluğu farklıysa sinyalin kendi uzunluğuna göre zaman üret
    if numel(t) ~= numel(y)
        t = linspace(tout(1), tout(end), numel(y))';
    end
end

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

function setNiceYLim(signalCell)

    allValues = [];

    for i = 1:numel(signalCell)
        temp = signalCell{i};
        temp = temp(:);
        temp = temp(isfinite(temp));
        allValues = [allValues; temp];
    end

    if isempty(allValues)
        return;
    end

    yMin = min(allValues);
    yMax = max(allValues);

    if abs(yMax - yMin) < 1e-9
        center = mean(allValues);
        ylim([center - 0.1, center + 0.1]);
    else
        margin = 0.12 * abs(yMax - yMin);
        ylim([yMin - margin, yMax + margin]);
    end
end