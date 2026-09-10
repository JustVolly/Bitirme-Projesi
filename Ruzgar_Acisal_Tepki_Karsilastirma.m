%% Şekil 8.28 - Rüzgar bozucusu altında açısal tepki karşılaştırması
clc;

t_wind_start = 25;
t_wind_end   = 40;

%% Zaman vektörleri
t_pid = out_pid.tout;
t_lqr = out_lqr.tout;
t_smc = out_nominal.tout;

%% PID açıları
phi_pid   = getVec(out_pid.roll);
theta_pid = getVec(out_pid.pitch);
psi_pid   = getVec(out_pid.yaw);

%% LQR açıları
phi_lqr   = getVec(out_lqr.phi_out);
theta_lqr = getVec(out_lqr.theta_out);
psi_lqr   = getVec(out_lqr.psi_out);

%% Kayan Mod Kontrol açıları
phi_smc   = getVec(out_nominal.roll);
theta_smc = getVec(out_nominal.pitch);
psi_smc   = getVec(out_nominal.yaw);

%% Grafik
figure('Color','w','Name','Şekil 8.28 Rüzgar bozucusu altında açısal tepki karşılaştırması');

%% Yuvarlanma açısı
subplot(3,1,1)
h1 = plot(t_pid, phi_pid, 'LineWidth', 1.5); hold on;
h2 = plot(t_lqr, phi_lqr, 'LineWidth', 1.5);
h3 = plot(t_smc, phi_smc, 'LineWidth', 1.5);

grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('Yuvarlanma Açısı (\phi)');
legend([h1 h2 h3], 'PID', 'LQR', 'Kayan Mod Kontrol', 'Location', 'best');

addWindLines(t_wind_start, t_wind_end);
centerAroundZero([phi_pid; phi_lqr; phi_smc]);

%% Yunuslama açısı
subplot(3,1,2)
h1 = plot(t_pid, theta_pid, 'LineWidth', 1.5); hold on;
h2 = plot(t_lqr, theta_lqr, 'LineWidth', 1.5);
h3 = plot(t_smc, theta_smc, 'LineWidth', 1.5);

grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('Yunuslama Açısı (\theta)');
legend([h1 h2 h3], 'PID', 'LQR', 'Kayan Mod Kontrol', 'Location', 'best');

addWindLines(t_wind_start, t_wind_end);
centerAroundZero([theta_pid; theta_lqr; theta_smc]);

%% Sapma açısı
subplot(3,1,3)
h1 = plot(t_pid, psi_pid, 'LineWidth', 1.5); hold on;
h2 = plot(t_lqr, psi_lqr, 'LineWidth', 1.5);
h3 = plot(t_smc, psi_smc, 'LineWidth', 1.5);

grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('Sapma Açısı (\psi)');
legend([h1 h2 h3], 'PID', 'LQR', 'Kayan Mod Kontrol', 'Location', 'best');

addWindLines(t_wind_start, t_wind_end);
centerAroundZero([psi_pid; psi_lqr; psi_smc]);

sgtitle('Rüzgar Bozucusu Altında Açısal Tepki Karşılaştırması');

exportgraphics(gcf, 'Sekil_8_28_Ruzgar_Acisal_Tepki_Karsilastirma.png', 'Resolution', 300);


%% Yardımcı fonksiyonlar
% Bu fonksiyonlar dosyanın en altında kalmalı.

function v = getVec(sig)

    if isa(sig, 'timeseries')
        v = sig.Data;

    elseif isa(sig, 'Simulink.SimulationData.Signal')
        v = sig.Values.Data;

    elseif isstruct(sig)
        if isfield(sig, 'signals') && isfield(sig.signals, 'values')
            v = sig.signals.values;
        elseif isfield(sig, 'Data')
            v = sig.Data;
        else
            error('Struct sinyal formatı tanınmadı.');
        end

    else
        v = sig;
    end

    v = squeeze(v);
    v = v(:);
end


function centerAroundZero(signal)

    max_dev = max(abs(signal));

    if max_dev < 1e-9
        max_dev = 0.01;
    end

    margin = 1.20;
    ylim([-margin*max_dev, margin*max_dev]);
end


function addWindLines(t_start, t_end)

    xline(t_start, ':', 'Rüzgar Başlangıcı', ...
        'LabelVerticalAlignment','bottom', ...
        'HandleVisibility','off');

    xline(t_end, ':', 'Rüzgar Bitişi', ...
        'LabelVerticalAlignment','bottom', ...
        'HandleVisibility','off');
end