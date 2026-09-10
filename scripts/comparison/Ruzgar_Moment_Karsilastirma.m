%% Şekil 8.30 - Rüzgar bozucusu altında moment girişlerinin karşılaştırılması
clc;

t_wind_start = 25;
t_wind_end   = 40;

%% Zaman vektörleri
t_pid = out_pid.tout;
t_lqr = out_lqr.tout;
t_smc = out_nominal.tout;

%% PID moment girişleri
U2_pid = getVec(out_pid.U2_out);
U3_pid = getVec(out_pid.U3_out);
U4_pid = getVec(out_pid.U4_out);

%% LQR moment girişleri
U2_lqr = getVec(out_lqr.U2_out);
U3_lqr = getVec(out_lqr.U3_out);
U4_lqr = getVec(out_lqr.U4_out);

%% Kayan Mod Kontrol moment girişleri
U2_smc = getVec(out_nominal.U2);
U3_smc = getVec(out_nominal.U3);
U4_smc = getVec(out_nominal.U4);

%% Grafik
figure('Color','w','Name','Şekil 8.30 Rüzgar bozucusu altında moment girişleri karşılaştırması');

%% U2 moment girişi
subplot(3,1,1)
plot(t_pid, U2_pid, 'LineWidth', 1.5); hold on;
plot(t_lqr, U2_lqr, 'LineWidth', 1.5);
plot(t_smc, U2_smc, 'LineWidth', 1.5);
grid on;

xlabel('Zaman (s)');
ylabel('Moment (N·m)');
title('U_2 Moment Girişi Karşılaştırması');
legend('PID', 'LQR', 'Kayan Mod Kontrol', 'Location', 'best');

addWindLines(t_wind_start, t_wind_end);
ylim([-2 2]);
xlim([min([t_pid(1), t_lqr(1), t_smc(1)]), ...
      max([t_pid(end), t_lqr(end), t_smc(end)])]);

%% U3 moment girişi
subplot(3,1,2)
plot(t_pid, U3_pid, 'LineWidth', 1.5); hold on;
plot(t_lqr, U3_lqr, 'LineWidth', 1.5);
plot(t_smc, U3_smc, 'LineWidth', 1.5);
grid on;

xlabel('Zaman (s)');
ylabel('Moment (N·m)');
title('U_3 Moment Girişi Karşılaştırması');
legend('PID', 'LQR', 'Kayan Mod Kontrol', 'Location', 'best');

addWindLines(t_wind_start, t_wind_end);
ylim([-2 2]);
xlim([min([t_pid(1), t_lqr(1), t_smc(1)]), ...
      max([t_pid(end), t_lqr(end), t_smc(end)])]);

%% U4 moment girişi
subplot(3,1,3)
plot(t_pid, U4_pid, 'LineWidth', 1.5); hold on;
plot(t_lqr, U4_lqr, 'LineWidth', 1.5);
plot(t_smc, U4_smc, 'LineWidth', 1.5);
grid on;

xlabel('Zaman (s)');
ylabel('Moment (N·m)');
title('U_4 Moment Girişi Karşılaştırması');
legend('PID', 'LQR', 'Kayan Mod Kontrol', 'Location', 'best');

addWindLines(t_wind_start, t_wind_end);
ylim([-2 2]);
xlim([min([t_pid(1), t_lqr(1), t_smc(1)]), ...
      max([t_pid(end), t_lqr(end), t_smc(end)])]);

sgtitle('Rüzgar Bozucusu Altında Moment Girişlerinin Karşılaştırılması');

% Yüksek çözünürlüklü kaydet
exportgraphics(gcf, 'Sekil_8_30_Ruzgar_Moment_Karsilastirma.png', 'Resolution', 300);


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


function addWindLines(t_start, t_end)

    xline(t_start, ':', 'Rüzgar Başlangıcı', ...
        'LabelVerticalAlignment','bottom', ...
        'HandleVisibility','off');

    xline(t_end, ':', 'Rüzgar Bitişi', ...
        'LabelVerticalAlignment','bottom', ...
        'HandleVisibility','off');
end