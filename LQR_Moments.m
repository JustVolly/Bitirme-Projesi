%% Şekil 8.9 - LQR kontrol altında moment girişleri U2, U3, U4
clc;

% Zaman vektörü
t = out.tout;

% Moment girişleri
U2 = getVec(out.U2_out);
U3 = getVec(out.U3_out);
U4 = getVec(out.U4_out);

% Grafik
figure('Color','w','Name','Şekil 8.9 LQR kontrol altında moment girişleri');

plot(t, U2, 'LineWidth', 1.5); hold on;
plot(t, U3, 'LineWidth', 1.5);
plot(t, U4, 'LineWidth', 1.5);
grid on;

xlabel('Zaman (s)');
ylabel('Moment (N·m)');
title('LQR Kontrol Altında Moment Girişleri U_2, U_3, U_4');
legend('U_2', 'U_3', 'U_4', 'Location', 'best');

% Moment grafiğini 0 etrafında ortala
centerAroundZero([U2; U3; U4]);

% Yüksek çözünürlüklü kaydetmek için
exportgraphics(gcf, 'Sekil_8_9_LQR_U2_U3_U4_moment_girisleri.png', 'Resolution', 300);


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

function centerAroundZero(signal)
    max_dev = max(abs(signal));

    if max_dev < 1e-9
        max_dev = 0.01;
    end

    margin = 1.20;
    ylim([-margin*max_dev, margin*max_dev]);
end