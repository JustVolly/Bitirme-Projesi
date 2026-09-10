%% Şekil 8.18 - Rüzgar bozucusu altında Kayan Mod Kontrol moment girişleri U2, U3, U4
clc;

% Zaman vektörü
t = out_wind.tout;

% Moment girişleri
U2 = getVec(out_wind.U2);
U3 = getVec(out_wind.U3);
U4 = getVec(out_wind.U4);

% Grafik
figure('Color','w','Name','Şekil 8.18 Rüzgar bozucusu altında Kayan Mod Kontrol moment girişleri');

plot(t, U2, 'LineWidth', 1.5); hold on;
plot(t, U3, 'LineWidth', 1.5);
plot(t, U4, 'LineWidth', 1.5);
grid on;

xlabel('Zaman (s)');
ylabel('Moment (N·m)');
title('Rüzgar Bozucusu Altında Kayan Mod Kontrol Moment Girişleri U_2, U_3, U_4');
legend('U_2', 'U_3', 'U_4', 'Location', 'best');

% Rüzgar başlangıç ve bitiş anlarını göster
xline(25, ':', 'Rüzgar Başlangıcı', ...
    'LabelVerticalAlignment','bottom', ...
    'HandleVisibility','off');

xline(40, ':', 'Rüzgar Bitişi', ...
    'LabelVerticalAlignment','bottom', ...
    'HandleVisibility','off');

% Y eksenini sabit ayarla
ylim([-2 2]);

% Yüksek çözünürlüklü kaydet
exportgraphics(gcf, 'Sekil_8_18_Ruzgar_Bozucusu_SMC_U2_U3_U4_moment_girisleri.png', 'Resolution', 300);


%% Yardımcı fonksiyon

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