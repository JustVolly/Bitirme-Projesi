%% Şekil 8.31 - Denetleyici sonuçlarının özet karşılaştırması
% x ekseni için PID, LQR ve Kayan Kipli Kontrol sonuçları
% Normal ve rüzgarlı durumlar aynı grafikte gösterilir.

clc; close all;

%% Eski MATLAB fonksiyon-gölgeleme hatalarına karşı
clear max min

%% SimulationOutput değişkenleri
pid_normal = out_pid;
pid_wind   = pid_wind;

lqr_normal = out_lqr;
lqr_wind   = lqr_wind;

% NOT: smc_normal / smc_wind objelerinin içinde 'x_out' / 'x_data_smc' / 'x'
% adında bir alan bulunamadığı için (whos çıktısına göre) SMC sinyalleri
% aşağıda doğrudan workspace'teki hazır flat dizilerden (x_normal, x_wind)
% okunuyor; bu objelere artık ihtiyaç yok ama referans olsun diye duruyor.
smc_normal = out_nominal;
smc_wind   = smc_wind;

%% Rüzgar başlangıç ve bitiş zamanı
if exist('t_wind_start','var')
    wind_start = t_wind_start;
else
    wind_start = 25;
end

if exist('t_wind_end','var')
    wind_end = t_wind_end;
else
    wind_end = 40;
end

%% x konum sinyallerini oku

% PID
[t_pid_normal, x_pid_normal] = getSignalWithTime(pid_normal, ...
    {'x_data_pid','x_out','x'});

[t_pid_wind, x_pid_wind] = getSignalWithTime(pid_wind, ...
    {'x_data_pid','x_out','x'});

% LQR
[t_lqr_normal, x_lqr_normal] = getSignalWithTime(lqr_normal, ...
    {'x_data_lqr','x_out','x'});

[t_lqr_wind, x_lqr_wind] = getSignalWithTime(lqr_wind, ...
    {'x_data_lqr','x_out','x'});

% Kayan Kipli Kontrol — workspace'teki hazır flat dizilerden doğrudan al
% (x_normal/t_normal = SMC normal, x_wind/t_wind = SMC rüzgarlı)
t_smc_normal = t_normal;
x_smc_normal = x_normal;

t_smc_wind = t_wind;
x_smc_wind = x_wind;

%% Referans x sinyalini oku
% x_ref zaten workspace'te hazır (70001x1), t_pid_n ile aynı uzunlukta.
t_ref = t_pid_n;
% x_ref değişkeni workspace'te zaten mevcut; yeniden atamaya gerek yok.

%% Uzunlukları eşitle
[t_pid_normal, x_pid_normal] = makeSameLength(t_pid_normal, x_pid_normal);
[t_pid_wind,   x_pid_wind]   = makeSameLength(t_pid_wind,   x_pid_wind);

[t_lqr_normal, x_lqr_normal] = makeSameLength(t_lqr_normal, x_lqr_normal);
[t_lqr_wind,   x_lqr_wind]   = makeSameLength(t_lqr_wind,   x_lqr_wind);

[t_smc_normal, x_smc_normal] = makeSameLength(t_smc_normal, x_smc_normal);
[t_smc_wind,   x_smc_wind]   = makeSameLength(t_smc_wind,   x_smc_wind);

[t_ref, x_ref] = makeSameLength(t_ref, x_ref);

%% Grafik çizimi

figure('Color','w','Position',[100 100 1350 650]);
set(gcf,'Toolbar','none');

% Normal durumlar düz çizgi
plot(t_pid_normal, x_pid_normal, '-',  'LineWidth', 2.0); hold on;

% Rüzgarlı durumlar kesikli çizgi
plot(t_pid_wind,   x_pid_wind,   '--', 'LineWidth', 2.0);

plot(t_lqr_normal, x_lqr_normal, '-',  'LineWidth', 2.0);
plot(t_lqr_wind,   x_lqr_wind,   '--', 'LineWidth', 2.0);

plot(t_smc_normal, x_smc_normal, '-',  'LineWidth', 2.0);
plot(t_smc_wind,   x_smc_wind,   '--', 'LineWidth', 2.0);

% Referans
plot(t_ref, x_ref, ':', 'LineWidth', 2.5);

grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('Denetleyici Sonuçlarının Özet Karşılaştırması (x Ekseni)');

lgd = legend('PID Normal', ...
             'PID Rüzgarlı', ...
             'LQR Normal', ...
             'LQR Rüzgarlı', ...
             'Kayan Kipli Kontrol Normal', ...
             'Kayan Kipli Kontrol Rüzgarlı', ...
             'x_{ref}', ...
             'Location','northwest');

lgd.Box = 'on';
lgd.Color = 'white';
lgd.FontSize = 9;

%% Eksen sınırları
xlim([0 180]);
ylim([-120 130]);

%% Rüzgar başlangıç ve bitiş çizgileri
addVerticalMarker(wind_start, 'Rüzgar Başlangıcı');
addVerticalMarker(wind_end,   'Rüzgar Bitişi');

%% Kaydet
exportgraphics(gcf, ...
    'Sekil_8_31_Denetleyici_Sonuclari_Ozet_Karsilastirmasi_x_Ekseni_Okunakli.png', ...
    'Resolution', 300);

disp('Grafik kaydedildi: Sekil_8_31_Denetleyici_Sonuclari_Ozet_Karsilastirmasi_x_Ekseni_Okunakli.png');


%% ===================== Yardımcı Fonksiyonlar =====================

function [t, y] = getSignalWithTime(simOut, possibleNames)

    for i = 1:length(possibleNames)
        name = possibleNames{i};

        try
            sig = simOut.(name);
            [t, y] = extractTimeData(sig, simOut);
            return;
        catch
        end

        try
            sig = simOut.get(name);
            [t, y] = extractTimeData(sig, simOut);
            return;
        catch
        end
    end

    error('Sinyal bulunamadı. Aranan isimler: %s', strjoin(possibleNames, ', '));
end


function [t, y] = extractTimeData(sig, simOut)

    try
        t_default = simOut.tout;
        t_default = t_default(:);
    catch
        t_default = [];
    end

    if isa(sig, 'timeseries')
        t = sig.Time;
        y = sig.Data;

    elseif isstruct(sig) && isfield(sig, 'time') && isfield(sig, 'signals')
        t = sig.time;
        y = sig.signals.values;

    elseif isstruct(sig) && isfield(sig, 'signals')
        y = sig.signals.values;
        t = t_default;

    else
        y = sig;
        t = t_default;
    end

    y = squeeze(y);
    y = y(:);

    if isempty(t)
        t = linspace(0, length(y)-1, length(y))';
    else
        t = squeeze(t);
        t = t(:);
    end

    if isempty(y)
        error('Sinyal boş geldi.');
    end

    if length(t) ~= length(y)
        if length(t) > 1
            t = linspace(t(1), t(end), length(y))';
        else
            t = linspace(0, length(y)-1, length(y))';
        end
    end
end


function varargout = makeSameLength(varargin)

    minLen = length(varargin{1});

    for i = 2:nargin
        minLen = builtin('min', minLen, length(varargin{i}));
    end

    varargout = cell(1, nargin);

    for i = 1:nargin
        temp = varargin{i};
        temp = temp(:);
        varargout{i} = temp(1:minLen);
    end
end


function addVerticalMarker(xValue, labelText)

    yl = ylim;
    xl = xlim;

    % Eğer marker grafik aralığı dışındaysa çizme
    if xValue < xl(1) || xValue > xl(2)
        return;
    end

    line([xValue xValue], yl, ...
        'LineStyle', ':', ...
        'Color', [0 0 0], ...
        'LineWidth', 1.1, ...
        'HandleVisibility', 'off');

    x_offset = 0.006 * (xl(2) - xl(1));
    y_pos = yl(1) + 0.08 * (yl(2) - yl(1));

    text(xValue + x_offset, y_pos, labelText, ...
        'Rotation', 90, ...
        'HorizontalAlignment', 'left', ...
        'VerticalAlignment', 'bottom', ...
        'FontSize', 9, ...
        'Color', [0 0 0], ...
        'Interpreter', 'none');
end