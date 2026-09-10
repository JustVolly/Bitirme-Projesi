%% Şekil 8.18 - PID, LQR ve Kayan Mod Kontrol girişlerinin karşılaştırılması
clc;

%% Zaman vektörleri
t_pid = out_pid.tout;
t_lqr = out_lqr.tout;
t_smc = out_nominal.tout;

%% PID kontrol girişleri
U1_pid = getVec(out_pid.U1_out);
U2_pid = getVec(out_pid.U2_out);
U3_pid = getVec(out_pid.U3_out);
U4_pid = getVec(out_pid.U4_out);

%% LQR kontrol girişleri
U1_lqr = getVec(out_lqr.U1_out);
U2_lqr = getVec(out_lqr.U2_out);
U3_lqr = getVec(out_lqr.U3_out);
U4_lqr = getVec(out_lqr.U4_out);

%% Kayan Mod Kontrol girişleri
U1_smc = getVec(out_nominal.U1);
U2_smc = getVec(out_nominal.U2);
U3_smc = getVec(out_nominal.U3);
U4_smc = getVec(out_nominal.U4);

%% Grafik
figure('Color','w','Name','Şekil 8.18 PID, LQR ve Kayan Kipli Kontrol girişlerinin karşılaştırılması');

%% U1 toplam itki
subplot(4,1,1)
plot(t_pid, U1_pid, 'LineWidth', 1.5); hold on;
plot(t_lqr, U1_lqr, 'LineWidth', 1.5);
plot(t_smc, U1_smc, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Toplam İtki (N)');
title('U_1 Toplam İtki Girişi Karşılaştırması');
legend('PID', 'LQR', 'Kayan Mod Kontrol', 'Location', 'best');
addYAxisPadding([U1_pid; U1_lqr; U1_smc]);

%% U2 moment girişi
subplot(4,1,2)
plot(t_pid, U2_pid, 'LineWidth', 1.5); hold on;
plot(t_lqr, U2_lqr, 'LineWidth', 1.5);
plot(t_smc, U2_smc, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Moment (N·m)');
title('U_2 Moment Girişi Karşılaştırması');
legend('PID', 'LQR', 'Kayan Kipli Kontrol', 'Location', 'best');
ylim([-2 2]);

%% U3 moment girişi
subplot(4,1,3)
plot(t_pid, U3_pid, 'LineWidth', 1.5); hold on;
plot(t_lqr, U3_lqr, 'LineWidth', 1.5);
plot(t_smc, U3_smc, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Moment (N·m)');
title('U_3 Moment Girişi Karşılaştırması');
legend('PID', 'LQR', 'Kayan Mod Kontrol', 'Location', 'best');
ylim([-2 2]);

%% U4 moment girişi
subplot(4,1,4)
plot(t_pid, U4_pid, 'LineWidth', 1.5); hold on;
plot(t_lqr, U4_lqr, 'LineWidth', 1.5);
plot(t_smc, U4_smc, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Moment (N·m)');
title('U_4 Moment Girişi Karşılaştırması');
legend('PID', 'LQR', 'Kayan Kipli Kontrol', 'Location', 'best');
ylim([-2 2]);

sgtitle('PID, LQR ve Kayan Kipli Kontrol Girişlerinin Karşılaştırılması');

exportgraphics(gcf, 'Sekil_8_18_PID_LQR_SMC_Kontrol_Girisleri_Karsilastirma.png', 'Resolution', 300);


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