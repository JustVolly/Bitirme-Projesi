%% Şekil 8.21 - PID ve LQR toplam itki girişlerinin karşılaştırılması
clc;

%% Zaman vektörleri
t_pid = out_pid.tout;
t_lqr = out_lqr.tout;

%% Toplam itki girişleri
U1_pid = getVec(out_pid.U1_out);
U1_lqr = getVec(out_lqr.U1_out);

%% Grafik
figure('Color','w','Name','Şekil 8.21 PID ve LQR toplam itki girişlerinin karşılaştırılması');

plot(t_pid, U1_pid, 'LineWidth', 1.5); hold on;
plot(t_lqr, U1_lqr, 'LineWidth', 1.5);
grid on;

xlabel('Zaman (s)');
ylabel('Toplam İtki (N)');
title('PID ve LQR Toplam İtki Girişlerinin Karşılaştırılması');
legend('PID', 'LQR', 'Location', 'best');

xlim([min([t_pid(1), t_lqr(1)]) max([t_pid(end), t_lqr(end)])]);

% Y eksenine otomatik boşluk bırak
addYAxisPadding([U1_pid; U1_lqr]);

% Yüksek çözünürlüklü kaydet
exportgraphics(gcf, 'Sekil_8_21_PID_LQR_U1_Karsilastirma.png', 'Resolution', 300);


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

function addYAxisPadding(signal)
    ymin = min(signal);
    ymax = max(signal);

    padding = 0.08 * (ymax - ymin);

    if padding < 1e-9
        padding = max(abs(ymax)*0.05, 0.1);
    end

    ylim([ymin - padding, ymax + padding]);
end