%% Şekil 8.12 - Kayan Mod Kontrol altında toplam itki girişi U1
clc;

% Zaman vektörü
t = out.tout;

% Toplam itki girişi
U1 = getVec(out.U1);

% Grafik
figure('Color','w','Name','Şekil 8.12 Kayan Mod Kontrol altında toplam itki girişi U1');

plot(t, U1, 'LineWidth', 1.5);
grid on;

xlabel('Zaman (s)');
ylabel('Toplam İtki (N)');
title('Kayan Mod Kontrol Altında Toplam İtki Girişi U_1');
legend('U_1', 'Location', 'best');

% Grafiği kendi aralığına göre ortala
centerAroundMean(U1);

% Yüksek çözünürlüklü kaydetmek için
exportgraphics(gcf, 'Sekil_8_12_Kayan_Mod_U1_toplam_itki.png', 'Resolution', 300);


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