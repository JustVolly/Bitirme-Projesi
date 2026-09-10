%% Şekil 8.17 - Rüzgar bozucusu altında Kayan Mod Kontrol toplam itki girişi U1
clc;

% Rüzgar bozucusu zaman aralığı
t_wind_start = 25;
t_wind_end   = 40;

% Zaman vektörü
t = out_wind.tout;

% Toplam itki girişi
U1 = getVec(out_wind.U1);

% Grafik
figure('Color','w','Name','Şekil 8.17 Rüzgar bozucusu altında Kayan Mod Kontrol toplam itki girişi');

plot(t, U1, 'LineWidth', 1.5);
grid on;

xlabel('Zaman (s)');
ylabel('Toplam İtki (N)');
title('Rüzgar Bozucusu Altında Kayan Mod Kontrol Toplam İtki Girişi U_1');
legend('U_1', 'Location', 'best');

% Rüzgar başlangıç ve bitiş çizgileri
xline(t_wind_start, ':', 'Rüzgar Başlangıcı', ...
    'LabelVerticalAlignment','bottom', ...
    'HandleVisibility','off');

xline(t_wind_end, ':', 'Rüzgar Bitişi', ...
    'LabelVerticalAlignment','bottom', ...
    'HandleVisibility','off');

% Grafiği kendi aralığına göre düzenle
centerAroundMean(U1);

% x eksenini simülasyon süresine göre sabitle
xlim([t(1) t(end)]);

% Yüksek çözünürlüklü kaydetmek için
exportgraphics(gcf, 'Sekil_8_17_Ruzgar_Bozucusu_SMC_U1_Toplam_Itki.png', 'Resolution', 300);


%% Yardımcı fonksiyonlar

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

function centerAroundMean(signal)
    center_val = mean(signal, 'omitnan');
    max_dev = max(abs(signal - center_val));

    if max_dev < 1e-9
        max_dev = max(abs(center_val)*0.05, 0.1);
    end

    margin = 1.20;
    ylim([center_val - margin*max_dev, center_val + margin*max_dev]);
end