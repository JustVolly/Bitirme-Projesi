%% Şekil 8.8 - LQR kontrol altında toplam itki girişi U1
clc;

% Zaman vektörü
t = out.tout;

% Toplam itki girişi
U1 = getVec(out.U1_out);

% Grafik
figure('Color','w','Name','Şekil 8.8 LQR kontrol altında toplam itki girişi U1');

plot(t, U1, 'LineWidth', 1.5);
grid on;

xlabel('Zaman (s)');
ylabel('Toplam İtki (N)');
title('LQR Kontrol Altında Toplam İtki Girişi U_1');
legend('U_1', 'Location', 'best');

% Eksenleri daha düzgün göstermek için küçük boşluk bırak
ylim_auto = ylim;
padding = 0.05 * (ylim_auto(2) - ylim_auto(1));

if padding == 0
    padding = 0.1;
end

ylim([ylim_auto(1)-padding, ylim_auto(2)+padding]);

% Yüksek çözünürlüklü kaydetmek için
exportgraphics(gcf, 'Sekil_8_8_LQR_U1_toplam_itki.png', 'Resolution', 300);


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