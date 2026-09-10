%% Şekil 8.29 - Rüzgar bozucusu altında toplam itki girişlerinin karşılaştırılması
clc;

t_wind_start = 25;
t_wind_end   = 40;

%% Zaman vektörleri
t_pid = out_pid.tout;
t_lqr = out_lqr.tout;
t_smc = out_nominal.tout;

%% U1 toplam itki girişleri
U1_pid = getVec(out_pid.U1_out);
U1_lqr = getVec(out_lqr.U1_out);
U1_smc = getVec(out_nominal.U1);

%% Grafik
figure('Color','w','Name','Şekil 8.29 Rüzgar bozucusu altında toplam itki karşılaştırması');

plot(t_pid, U1_pid, 'LineWidth', 1.5); hold on;
plot(t_lqr, U1_lqr, 'LineWidth', 1.5);
plot(t_smc, U1_smc, 'LineWidth', 1.5);
grid on;

xlabel('Zaman (s)');
ylabel('Toplam İtki (N)');
title('Rüzgar Bozucusu Altında Toplam İtki Girişlerinin Karşılaştırılması');
legend('PID', 'LQR', 'Kayan Mod Kontrol', 'Location', 'best');

% Rüzgar başlangıç ve bitiş çizgileri
addWindLines(t_wind_start, t_wind_end);

% Y eksenini okunaklı hale getir
addYAxisPadding([U1_pid; U1_lqr; U1_smc]);

% X eksenini simülasyon süresine göre sabitle
xlim([min([t_pid(1), t_lqr(1), t_smc(1)]), ...
      max([t_pid(end), t_lqr(end), t_smc(end)])]);

% Yüksek çözünürlüklü kaydet
exportgraphics(gcf, 'Sekil_8_29_Ruzgar_U1_Karsilastirma.png', 'Resolution', 300);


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


function addYAxisPadding(signal)

    ymin = min(signal);
    ymax = max(signal);

    padding = 0.08 * (ymax - ymin);

    if padding < 1e-9
        padding = max(abs(ymax)*0.05, 0.1);
    end

    ylim([ymin - padding, ymax + padding]);
end


function addWindLines(t_start, t_end)

    xline(t_start, ':', 'Rüzgar Başlangıcı', ...
        'LabelVerticalAlignment','bottom', ...
        'HandleVisibility','off');

    xline(t_end, ':', 'Rüzgar Bitişi', ...
        'LabelVerticalAlignment','bottom', ...
        'HandleVisibility','off');
end