%% Şekil 8.20 - PID ve LQR kontrol altında açısal tepki karşılaştırması
clc;

%% Zaman vektörleri
t_pid = out_pid.tout;
t_lqr = out_lqr.tout;

%% PID açısal çıkışları
phi_pid   = getVec(out_pid.roll);    % Yuvarlanma
theta_pid = getVec(out_pid.pitch);   % Yunuslama
psi_pid   = getVec(out_pid.yaw);     % Sapma

%% LQR açısal çıkışları
phi_lqr   = getVec(out_lqr.phi_out);     % Yuvarlanma
theta_lqr = getVec(out_lqr.theta_out);   % Yunuslama
psi_lqr   = getVec(out_lqr.psi_out);     % Sapma

%% Grafik
figure('Color','w','Name','Şekil 8.20 PID ve LQR kontrol altında açısal tepki karşılaştırması');

%% Yuvarlanma açısı
subplot(3,1,1)
h1 = plot(t_pid, phi_pid, 'LineWidth', 1.5); hold on;
h2 = plot(t_lqr, phi_lqr, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('Yuvarlanma Açısı (\phi)');
legend([h1 h2], 'PID', 'LQR', 'Location', 'best');

% Grafiği 0 rad etrafında ortala
centerAroundZero([phi_pid; phi_lqr]);

%% Yunuslama açısı
subplot(3,1,2)
h1 = plot(t_pid, theta_pid, 'LineWidth', 1.5); hold on;
h2 = plot(t_lqr, theta_lqr, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('Yunuslama Açısı (\theta)');
legend([h1 h2], 'PID', 'LQR', 'Location', 'best');

% Grafiği 0 rad etrafında ortala
centerAroundZero([theta_pid; theta_lqr]);

%% Sapma açısı
subplot(3,1,3)
h1 = plot(t_pid, psi_pid, 'LineWidth', 1.5); hold on;
h2 = plot(t_lqr, psi_lqr, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('Sapma Açısı (\psi)');
legend([h1 h2], 'PID', 'LQR', 'Location', 'best');

% Grafiği 0 rad etrafında ortala
centerAroundZero([psi_pid; psi_lqr]);

sgtitle('PID ve LQR Kontrol Altında Açısal Tepki Karşılaştırması');

% Yüksek çözünürlüklü kaydet
exportgraphics(gcf, 'Sekil_8_20_PID_LQR_Acisal_Tepki_Karsilastirmasi.png', 'Resolution', 300);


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