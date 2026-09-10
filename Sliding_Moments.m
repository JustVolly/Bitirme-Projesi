%% Şekil 8.13 - Kayan Mod Kontrol altında moment girişleri U2, U3, U4
clc;

% Zaman vektörü
t = smc_normal.tout;

% Moment girişleri
U2 = getVec(smc_normal.U2);
U3 = getVec(smc_normal.U3);
U4 = getVec(smc_normal.U4);

% Grafik
figure('Color','w','Name','Şekil 8.13 Kayan Kipli Kontrol altında moment girişleri');

plot(t, U2, 'LineWidth', 1.5); hold on;
plot(t, U3, 'LineWidth', 1.5);
plot(t, U4, 'LineWidth', 1.5);
grid on;

xlabel('Zaman (s)');
ylabel('Moment (N·m)');
title('Kayan Kipli Kontrol Altında Moment Girişleri U_2, U_3, U_4');
legend('U_2', 'U_3', 'U_4', 'Location', 'best');

% Moment girişlerini daha net göstermek için y eksenini sabitle
ylim([-2 2]);

% x eksenini simülasyon süresine göre sabitle
xlim([t(1) t(end)]);

% Yüksek çözünürlüklü kaydetmek için
exportgraphics(gcf, 'Sekil_8_13_Kayan_Mod_U2_U3_U4_moment_girisleri.png', 'Resolution', 300);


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