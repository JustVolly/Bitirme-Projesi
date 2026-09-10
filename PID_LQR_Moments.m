%% Şekil 8.22 - PID ve LQR moment girişlerinin karşılaştırılması
clc;

%% Zaman vektörleri
t_pid = out_pid.tout;
t_lqr = out_lqr.tout;

%% PID moment girişleri
U2_pid = getVec(out_pid.U2_out);
U3_pid = getVec(out_pid.U3_out);
U4_pid = getVec(out_pid.U4_out);

%% LQR moment girişleri
U2_lqr = getVec(out_lqr.U2_out);
U3_lqr = getVec(out_lqr.U3_out);
U4_lqr = getVec(out_lqr.U4_out);

%% Grafik
figure('Color','w','Name','Şekil 8.22 PID ve LQR moment girişlerinin karşılaştırılması');

%% U2 moment girişi
subplot(3,1,1)
plot(t_pid, U2_pid, 'LineWidth', 1.5); hold on;
plot(t_lqr, U2_lqr, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Moment (N·m)');
title('U_2 Moment Girişi Karşılaştırması');
legend('PID', 'LQR', 'Location', 'best');
ylim([-2 2]);
xlim([min([t_pid(1), t_lqr(1)]) max([t_pid(end), t_lqr(end)])]);

%% U3 moment girişi
subplot(3,1,2)
plot(t_pid, U3_pid, 'LineWidth', 1.5); hold on;
plot(t_lqr, U3_lqr, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Moment (N·m)');
title('U_3 Moment Girişi Karşılaştırması');
legend('PID', 'LQR', 'Location', 'best');
ylim([-2 2]);
xlim([min([t_pid(1), t_lqr(1)]) max([t_pid(end), t_lqr(end)])]);

%% U4 moment girişi
subplot(3,1,3)
plot(t_pid, U4_pid, 'LineWidth', 1.5); hold on;
plot(t_lqr, U4_lqr, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Moment (N·m)');
title('U_4 Moment Girişi Karşılaştırması');
legend('PID', 'LQR', 'Location', 'best');
ylim([-2 2]);
xlim([min([t_pid(1), t_lqr(1)]) max([t_pid(end), t_lqr(end)])]);

sgtitle('PID ve LQR Moment Girişlerinin Karşılaştırılması');

% Yüksek çözünürlüklü kaydet
exportgraphics(gcf, 'Sekil_8_22_PID_LQR_Moment_Karsilastirma.png', 'Resolution', 300);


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