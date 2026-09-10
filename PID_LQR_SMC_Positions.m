%% Şekil 8.17 - PID, LQR ve Kayan Mod Kontrol konum takibi karşılaştırması
clc;

%% Zaman vektörleri
t_pid = out_pid.tout;
t_lqr = out_lqr.tout;
t_smc = out_nominal.tout;

%% PID konum çıkışları
x_pid = getVec(out_pid.x_data_pid);
y_pid = getVec(out_pid.y_data_pid);
z_pid = getVec(out_pid.z_data_pid);

%% LQR konum çıkışları
x_lqr = getVec(out_lqr.x_data_lqr);
y_lqr = getVec(out_lqr.y_data_lqr);
z_lqr = getVec(out_lqr.z_data_lqr);

%% Kayan Mod Kontrol konum çıkışları
x_smc = getVec(out_nominal.x_out);
y_smc = getVec(out_nominal.y_out);
z_smc = getVec(out_nominal.z_out);

%% Referans sinyalleri
% Referanslar ortak olduğu için PID tarafındaki sabit referanslar kullanıldı.
x_ref = getVec(out_pid.x_des_out);
y_ref = getVec(out_pid.y_des_out);
z_ref = getVec(out_pid.z_des_out);

x_ref = makeSameLength(x_ref, t_pid);
y_ref = makeSameLength(y_ref, t_pid);
z_ref = makeSameLength(z_ref, t_pid);

%% Grafik
figure('Color','w','Name','Şekil 8.17 PID, LQR ve Kayan Mod Kontrol konum takibi karşılaştırması');

%% x ekseni
subplot(3,1,1)
h1 = plot(t_pid, x_pid, 'LineWidth', 1.5); hold on;
h2 = plot(t_lqr, x_lqr, 'LineWidth', 1.5);
h3 = plot(t_smc, x_smc, 'LineWidth', 1.5);
h4 = plot(t_pid, x_ref, '--', 'LineWidth', 1.3);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('x Ekseni Konum Takibi');
legend([h1 h2 h3 h4], 'PID', 'LQR', 'Kayan Mod Kontrol', 'x_{ref}', 'Location', 'best');
centerAroundReference([x_pid; x_lqr; x_smc], x_ref);

%% y ekseni
subplot(3,1,2)
h1 = plot(t_pid, y_pid, 'LineWidth', 1.5); hold on;
h2 = plot(t_lqr, y_lqr, 'LineWidth', 1.5);
h3 = plot(t_smc, y_smc, 'LineWidth', 1.5);
h4 = plot(t_pid, y_ref, '--', 'LineWidth', 1.3);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('y Ekseni Konum Takibi');
legend([h1 h2 h3 h4], 'PID', 'LQR', 'Kayan Mod Kontrol', 'y_{ref}', 'Location', 'best');
centerAroundReference([y_pid; y_lqr; y_smc], y_ref);

%% z ekseni
subplot(3,1,3)
h1 = plot(t_pid, z_pid, 'LineWidth', 1.5); hold on;
h2 = plot(t_lqr, z_lqr, 'LineWidth', 1.5);
h3 = plot(t_smc, z_smc, 'LineWidth', 1.5);
h4 = plot(t_pid, z_ref, '--', 'LineWidth', 1.3);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('z Ekseni Konum Takibi');
legend([h1 h2 h3 h4], 'PID', 'LQR', 'Kayan Mod Kontrol', 'z_{ref}', 'Location', 'best');
centerAroundReference([z_pid; z_lqr; z_smc], z_ref);

sgtitle('PID, LQR ve Kayan Mod Kontrol Konum Takibi Karşılaştırması');

exportgraphics(gcf, 'Sekil_8_17_PID_LQR_SMC_Konum_Karsilastirma.png', 'Resolution', 300);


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

function vout = makeSameLength(vin, t)
    if numel(vin) == 1
        vout = vin * ones(size(t));
    elseif numel(vin) == numel(t)
        vout = vin(:);
    else
        vout = vin(end) * ones(size(t));
    end
end

function centerAroundReference(signal, ref)
    ref_val = ref(end);
    max_dev = max(abs(signal - ref_val));

    if max_dev < 1e-6
        max_dev = max(abs(ref_val)*0.05, 0.1);
    end

    margin = 1.20;
    ylim([ref_val - margin*max_dev, ref_val + margin*max_dev]);
end