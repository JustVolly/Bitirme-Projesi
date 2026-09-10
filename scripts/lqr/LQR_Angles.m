%% Şekil 8.7 - LQR kontrol altında yuvarlanma, yunuslama ve sapma açıları
clc;

% Zaman vektörü
t = out.tout;

% LQR açısal çıkışları
phi   = getVec(out.phi_out);     % Yuvarlanma açısı
theta = getVec(out.theta_out);   % Yunuslama açısı
psi   = getVec(out.psi_out);     % Sapma açısı

% Grafik
figure('Color','w','Name','Şekil 8.7 LQR kontrol altında açısal tepkiler');

%% Yuvarlanma açısı
subplot(3,1,1)
plot(t, phi, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('Yuvarlanma Açısı (\phi)');
legend('\phi', 'Location', 'best');

% Grafiği 0 etrafında ortala
centerAroundZero(phi);

%% Yunuslama açısı
subplot(3,1,2)
plot(t, theta, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('Yunuslama Açısı (\theta)');
legend('\theta', 'Location', 'best');

% Grafiği 0 etrafında ortala
centerAroundZero(theta);

%% Sapma açısı
subplot(3,1,3)
plot(t, psi, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('Sapma Açısı (\psi)');
legend('\psi', 'Location', 'best');

% Grafiği 0 etrafında ortala
centerAroundZero(psi);

sgtitle('LQR Kontrol Altında Yuvarlanma, Yunuslama ve Sapma Açıları');

% Yüksek çözünürlüklü kaydetmek için
exportgraphics(gcf, 'Sekil_8_7_LQR_acisal_tepkiler.png', 'Resolution', 300);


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
    % Açısal grafiklerde 0 rad etrafında simetrik gösterim
    max_dev = max(abs(signal));

    % Sinyal çok küçükse grafiğin boş görünmemesi için minimum aralık ver
    if max_dev < 1e-6
        max_dev = 0.01;
    end

    margin = 1.20; % biraz boşluk bırakır
    ylim([-margin*max_dev, margin*max_dev]);
end