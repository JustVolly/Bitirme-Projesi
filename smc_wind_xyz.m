clc;
close all;

%% =========================================================
%  Veri kontrolü
% =========================================================

if ~exist('smc_normal','var')
    error('Workspace içinde smc_normal değişkeni bulunamadı.');
end

if ~exist('smc_wind','var')
    error('Workspace içinde smc_wind değişkeni bulunamadı.');
end

%% =========================================================
%  Zaman vektörleri
% =========================================================

t_normal = getTimeVector(smc_normal);
t_wind   = getTimeVector(smc_wind);

t_normal = t_normal(:);
t_wind   = t_wind(:);

% Ortak çizim zamanı olarak rüzgarlı koşum zamanı kullanılır
t = t_wind;

%% =========================================================
%  Normal SMC konum çıkışları
% =========================================================

[tx_n, x_normal] = getSignalWithTime(smc_normal, {'x_out','x','x_ts'}, t_normal);
[ty_n, y_normal] = getSignalWithTime(smc_normal, {'y_out','y','y_ts'}, t_normal);
[tz_n, z_normal] = getSignalWithTime(smc_normal, {'z_out','z','z_ts'}, t_normal);

%% =========================================================
%  Rüzgarlı SMC konum çıkışları
% =========================================================

[tx_w, x_wind] = getSignalWithTime(smc_wind, {'x_out','x','x_ts'}, t_wind);
[ty_w, y_wind] = getSignalWithTime(smc_wind, {'y_out','y','y_ts'}, t_wind);
[tz_w, z_wind] = getSignalWithTime(smc_wind, {'z_out','z','z_ts'}, t_wind);

%% =========================================================
%  Referans sinyalleri
%  Referanslar önce smc_wind içinde aranır.
%  Bulunamazsa smc_normal içinden alınır.
% =========================================================

[txr, x_ref] = getReferenceSignal(smc_wind, smc_normal, ...
    {'x_desired_sliding','x_ref','x_desired','x_d'}, t_wind, t_normal);

[tyr, y_ref] = getReferenceSignal(smc_wind, smc_normal, ...
    {'y_desired_sliding','y_ref','y_desired','y_d'}, t_wind, t_normal);

[tzr, z_ref] = getReferenceSignal(smc_wind, smc_normal, ...
    {'z_desired_sliding','z_ref','z_desired','z_d'}, t_wind, t_normal);

%% =========================================================
%  Bütün sinyalleri ortak zamana getir
% =========================================================

x_normal = resampleToTime(tx_n, x_normal, t);
y_normal = resampleToTime(ty_n, y_normal, t);
z_normal = resampleToTime(tz_n, z_normal, t);

x_wind = resampleToTime(tx_w, x_wind, t);
y_wind = resampleToTime(ty_w, y_wind, t);
z_wind = resampleToTime(tz_w, z_wind, t);

x_ref = resampleToTime(txr, x_ref, t);
y_ref = resampleToTime(tyr, y_ref, t);
z_ref = resampleToTime(tzr, z_ref, t);

%% =========================================================
%  Rüzgar bozucusu zaman aralığı
% =========================================================

wind_start = 25;
wind_end   = 40;

%% =========================================================
%  Grafik çizimi
% =========================================================

figure('Color','w', ...
       'Name','Şekil 8.15 - Normal ve Rüzgarlı SMC x-y-z Konum Takibi');

tiledlayout(3,1,'TileSpacing','compact','Padding','compact');

%% x ekseni
nexttile;
plot(t, x_normal, 'LineWidth', 1.4);
hold on;
plot(t, x_wind, '--', 'LineWidth', 1.4);
plot(t, x_ref, ':', 'LineWidth', 1.8);
addWindLines(wind_start, wind_end);
grid on;
xlabel('Zaman (s)');
ylabel('x (m)');
title('x Ekseni Konum Takibi');
legend('Normal SMC', 'Rüzgarlı SMC', 'x_{ref}', ...
       'Rüzgar Başlangıcı', 'Rüzgar Bitişi', ...
       'Location', 'best');
setNiceYLim([x_normal; x_wind; x_ref]);

%% y ekseni
nexttile;
plot(t, y_normal, 'LineWidth', 1.4);
hold on;
plot(t, y_wind, '--', 'LineWidth', 1.4);
plot(t, y_ref, ':', 'LineWidth', 1.8);
addWindLines(wind_start, wind_end);
grid on;
xlabel('Zaman (s)');
ylabel('y (m)');
title('y Ekseni Konum Takibi');
legend('Normal SMC', 'Rüzgarlı SMC', 'y_{ref}', ...
       'Rüzgar Başlangıcı', 'Rüzgar Bitişi', ...
       'Location', 'best');
setNiceYLim([y_normal; y_wind; y_ref]);

%% z ekseni
nexttile;
plot(t, z_normal, 'LineWidth', 1.4);
hold on;
plot(t, z_wind, '--', 'LineWidth', 1.4);
plot(t, z_ref, ':', 'LineWidth', 1.8);
addWindLines(wind_start, wind_end);
grid on;
xlabel('Zaman (s)');
ylabel('z (m)');
title('z Ekseni Konum Takibi');
legend('Normal SMC', 'Rüzgarlı SMC', 'z_{ref}', ...
       'Rüzgar Başlangıcı', 'Rüzgar Bitişi', ...
       'Location', 'best');
setNiceYLim([z_normal; z_wind; z_ref]);

sgtitle('Normal ve Rüzgarlı Durumda Kayan Kipli Kontrol x-y-z Konum Takibi');

%% =========================================================
%  Kaydet
% =========================================================

if ~exist('figures','dir')
    mkdir('figures');
end

exportgraphics(gcf, 'figures/sekil_8_15_smc_ruzgar_xyz_guncel.png', 'Resolution', 300);

disp('Grafik başarıyla kaydedildi:');
disp('figures/sekil_8_15_smc_ruzgar_xyz_guncel.png');

%% =========================================================
%  Yardımcı Fonksiyonlar
% =========================================================

function t = getTimeVector(simData)

    try
        t = simData.tout;
        return;
    catch
    end

    try
        t = simData.get('tout');
        return;
    catch
    end

    if isstruct(simData) && isfield(simData, 'tout')
        t = simData.tout;
        return;
    end

    error('Zaman vektörü bulunamadı.');
end

function [t_sig, y] = getSignalWithTime(simData, candidateNames, defaultTime)

    for i = 1:length(candidateNames)

        sigName = candidateNames{i};

        try
            sig = simData.(sigName);
            [t_sig, y] = unpackSignal(sig, defaultTime);
            return;
        catch
        end

        try
            sig = simData.get(sigName);
            [t_sig, y] = unpackSignal(sig, defaultTime);
            return;
        catch
        end

        if isstruct(simData) && isfield(simData, sigName)
            sig = simData.(sigName);
            [t_sig, y] = unpackSignal(sig, defaultTime);
            return;
        end
    end

    error('Sinyal bulunamadı. Aranan isimler: %s', strjoin(candidateNames, ', '));
end

function [t_ref, ref] = getReferenceSignal(primaryData, secondaryData, candidateNames, primaryTime, secondaryTime)

    try
        [t_ref, ref] = getSignalWithTime(primaryData, candidateNames, primaryTime);
        return;
    catch
    end

    try
        [t_ref, ref] = getSignalWithTime(secondaryData, candidateNames, secondaryTime);
        return;
    catch
    end

    error('Referans sinyali bulunamadı. Aranan isimler: %s', strjoin(candidateNames, ', '));
end

function [t_sig, y] = unpackSignal(sig, defaultTime)

    if isa(sig, 'timeseries')
        t_sig = sig.Time;
        y = sig.Data;

    elseif isa(sig, 'Simulink.SimulationData.Signal')
        t_sig = sig.Values.Time;
        y = sig.Values.Data;

    elseif isstruct(sig)

        if isfield(sig, 'time') && isfield(sig, 'signals') && isfield(sig.signals, 'values')
            t_sig = sig.time;
            y = sig.signals.values;

        elseif isfield(sig, 'Time') && isfield(sig, 'Data')
            t_sig = sig.Time;
            y = sig.Data;

        elseif isfield(sig, 'signals') && isfield(sig.signals, 'values')
            t_sig = defaultTime;
            y = sig.signals.values;

        elseif isfield(sig, 'Data')
            t_sig = defaultTime;
            y = sig.Data;

        elseif isfield(sig, 'Values')
            t_sig = sig.Values.Time;
            y = sig.Values.Data;

        else
            error('Struct sinyal formatı tanınmadı.');
        end

    else
        t_sig = defaultTime;
        y = sig;
    end

    t_sig = t_sig(:);
    y = squeeze(y);
    y = y(:);
end

function yout = resampleToTime(tin, yin, tout)

    tin = tin(:);
    yin = yin(:);
    tout = tout(:);

    if isempty(yin)
        yout = zeros(size(tout));
        return;
    end

    if isscalar(yin)
        yout = yin * ones(size(tout));
        return;
    end

    if numel(yin) == numel(tout) && numel(tin) == numel(tout) && max(abs(tin - tout)) < 1e-10
        yout = yin;
        return;
    end

    if numel(tin) ~= numel(yin)
        if numel(yin) == numel(tout)
            yout = yin;
        else
            yout = yin(end) * ones(size(tout));
        end
        return;
    end

    yout = interp1(tin, yin, tout, 'linear', 'extrap');
end

function addWindLines(wind_start, wind_end)

    xline(wind_start, '--k', 'Rüzgar Başlangıcı', ...
        'LineWidth', 1.0, ...
        'LabelOrientation', 'horizontal', ...
        'LabelVerticalAlignment', 'bottom');

    xline(wind_end, '--k', 'Rüzgar Bitişi', ...
        'LineWidth', 1.0, ...
        'LabelOrientation', 'horizontal', ...
        'LabelVerticalAlignment', 'bottom');
end

function setNiceYLim(values)

    values = values(:);
    values = values(isfinite(values));

    if isempty(values)
        return;
    end

    y_min = min(values);
    y_max = max(values);

    if abs(y_max - y_min) < 1e-6
        center = mean(values);
        ylim([center - 0.1, center + 0.1]);
    else
        margin = 0.15 * abs(y_max - y_min);
        ylim([y_min - margin, y_max + margin]);
    end
end