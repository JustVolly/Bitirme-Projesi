%% Şekil 8.16 - Rüzgar bozucusu altında Kayan Mod Kontrol açısal tepkileri
clc;

% Rüzgar bozucusu zaman aralığı
t_wind_start = 25;
t_wind_end   = 40;

% Zaman vektörü
t = out_wind.tout;

% Açısal çıkışlar
phi   = getVec(out_wind.roll);    % Yuvarlanma açısı
theta = getVec(out_wind.pitch);   % Yunuslama açısı
psi   = getVec(out_wind.yaw);     % Sapma açısı

% Grafik
figure('Color','w','Name','Şekil 8.16 Rüzgar bozucusu altında Kayan Mod Kontrol açısal tepkileri');

%% Yuvarlanma açısı
subplot(3,1,1)
plot(t, phi, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('Yuvarlanma Açısı (\phi)');
legend('\phi', 'Location', 'best');

xline(t_wind_start, ':', 'Rüzgar Başlangıcı', ...
    'LabelVerticalAlignment','bottom', ...
    'HandleVisibility','off');

xline(t_wind_end, ':', 'Rüzgar Bitişi', ...
    'LabelVerticalAlignment','bottom', ...
    'HandleVisibility','off');

centerAroundZero(phi);

%% Yunuslama açısı
subplot(3,1,2)
plot(t, theta, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('Yunuslama Açısı (\theta)');
legend('\theta', 'Location', 'best');

xline(t_wind_start, ':', 'Rüzgar Başlangıcı', ...
    'LabelVerticalAlignment','bottom', ...
    'HandleVisibility','off');

xline(t_wind_end, ':', 'Rüzgar Bitişi', ...
    'LabelVerticalAlignment','bottom', ...
    'HandleVisibility','off');

centerAroundZero(theta);

%% Sapma açısı
subplot(3,1,3)
plot(t, psi, 'LineWidth', 1.5);
grid on;
xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('Sapma Açısı (\psi)');
legend('\psi', 'Location', 'best');

xline(t_wind_start, ':', 'Rüzgar Başlangıcı', ...
    'LabelVerticalAlignment','bottom', ...
    'HandleVisibility','off');

xline(t_wind_end, ':', 'Rüzgar Bitişi', ...
    'LabelVerticalAlignment','bottom', ...
    'HandleVisibility','off');

centerAroundZero(psi);

sgtitle('Rüzgar Bozucusu Altında Kayan Mod Kontrol Açısal Tepkileri');

% Yüksek çözünürlüklü kaydetmek için
exportgraphics(gcf, 'Sekil_8_16_Ruzgar_Bozucusu_SMC_Acisal_Tepkiler.png', 'Resolution', 300);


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

    % Sinyal çok küçükse grafik boş görünmesin diye minimum aralık ver
    if max_dev < 1e-6
        max_dev = 0.01;
    end

    margin = 1.20;
    ylim([-margin*max_dev, margin*max_dev]);
end