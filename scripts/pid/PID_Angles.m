%% Şekil 8.3 - PID kontrol altında yuvarlanma, yunuslama ve sapma açıları

% Zaman vektörü
t = out.tout;

% Açısal çıkışlar
phi   = getVec(out.roll);    % Yuvarlanma açısı
theta = getVec(out.pitch);   % Yunuslama açısı
psi   = getVec(out.yaw);     % Sapma açısı

% Grafik
figure('Color','w','Name','Şekil 8.3 PID kontrol altında açısal tepkiler');

subplot(3,1,1)
plot(t, phi, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('Yuvarlanma Açısı (\phi)');
legend('\phi', 'Location', 'best');

subplot(3,1,2)
plot(t, theta, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('Yunuslama Açısı (\theta)');
legend('\theta', 'Location', 'best');

subplot(3,1,3)
plot(t, psi, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('Sapma Açısı (\psi)');
legend('\psi', 'Location', 'best');

sgtitle('PID Kontrol Altında Yuvarlanma, Yunuslama ve Sapma Açıları');

% Yüksek çözünürlüklü kaydetmek için
exportgraphics(gcf, 'Sekil_8_3_PID_acisal_tepkiler.png', 'Resolution', 300);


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