%% PID - LQR - SMC için tau_KM ve U3 karşılaştırması
% Bu kod; pid_normal, lqr_normal ve smc_normal SimulationOutput değişkenlerini kullanır.
% Çıktı dosyası: tauKM_U3_PID_LQR_SMC.png

clc; close all;

%% 1) Simülasyon çıktılarının varlığını kontrol et
if ~exist('pid_normal','var')
    error('pid_normal değişkeni workspace içinde bulunamadı.');
end

if ~exist('lqr_normal','var')
    error('lqr_normal değişkeni workspace içinde bulunamadı.');
end

if ~exist('smc_normal','var')
    error('smc_normal değişkeni workspace içinde bulunamadı.');
end

%% 2) PID sinyallerini oku
[t_pid_tau, tauKM_pid] = getSignal(pid_normal, {'tau_km','tauKM','tau_KM'}, 'PID tau_KM');
[t_pid_u3,  U3_pid]    = getSignal(pid_normal, {'U3','U3_out','u3','U_3'}, 'PID U3');

%% 3) LQR sinyallerini oku
[t_lqr_tau, tauKM_lqr] = getSignal(lqr_normal, {'tau_km','tauKM','tau_KM'}, 'LQR tau_KM');
[t_lqr_u3,  U3_lqr]    = getSignal(lqr_normal, {'U3','U3_out','u3','U_3'}, 'LQR U3');

%% 4) SMC sinyallerini oku
[t_smc_tau, tauKM_smc] = getSignal(smc_normal, {'tau_km','tauKM','tau_KM'}, 'SMC tau_KM');
[t_smc_u3,  U3_smc]    = getSignal(smc_normal, {'U3','U3_out','u3','U_3'}, 'SMC U3');

%% 5) Grafik ayarları
figure('Color','w','Position',[100 100 1350 850]);

tl = tiledlayout(3,1);
tl.TileSpacing = 'compact';
tl.Padding = 'compact';

%% PID grafiği
nexttile;
plot(t_pid_tau, tauKM_pid, '--', 'LineWidth', 1.8); hold on;
plot(t_pid_u3,  U3_pid,     '-', 'LineWidth', 1.8);
grid on;
title('PID Denetleyicisi');
ylabel('Moment (N\cdotm)');
legend('\tau_{KM}', 'U_3', 'Location', 'best');
xlim([0 maxTime(t_pid_tau, t_pid_u3)]);
centerYaxis([tauKM_pid; U3_pid]);

%% LQR grafiği
nexttile;
plot(t_lqr_tau, tauKM_lqr, '--', 'LineWidth', 1.8); hold on;
plot(t_lqr_u3,  U3_lqr,     '-', 'LineWidth', 1.8);
grid on;
title('LQR Denetleyicisi');
ylabel('Moment (N\cdotm)');
legend('\tau_{KM}', 'U_3', 'Location', 'best');
xlim([0 maxTime(t_lqr_tau, t_lqr_u3)]);
centerYaxis([tauKM_lqr; U3_lqr]);

%% SMC grafiği
nexttile;
plot(t_smc_tau, tauKM_smc, '--', 'LineWidth', 1.8); hold on;
plot(t_smc_u3,  U3_smc,     '-', 'LineWidth', 1.8);
grid on;
title('Kayan Kipli Kontrol Denetleyicisi');
xlabel('Zaman (s)');
ylabel('Moment (N\cdotm)');
legend('\tau_{KM}', 'U_3', 'Location', 'best');
xlim([0 maxTime(t_smc_tau, t_smc_u3)]);
centerYaxis([tauKM_smc; U3_smc]);

%% Genel başlık
sgtitle('PID, LQR ve Kayan Kipli Kontrol için \tau_{KM} ve U_3 Karşılaştırması');

%% 6) PNG olarak kaydet
exportgraphics(gcf, 'tauKM_U3_PID_LQR_SMC.png', 'Resolution', 300);

disp('Grafik oluşturuldu ve tauKM_U3_PID_LQR_SMC.png olarak kaydedildi.');

%% ==================================================
%% Yardımcı fonksiyonlar
%% ==================================================

function [t, y] = getSignal(simOut, possibleNames, signalLabel)

    sig = [];

    for i = 1:length(possibleNames)
        name = possibleNames{i};

        try
            sig = simOut.(name);
            break;
        catch
        end
    end

    if isempty(sig)
        fprintf('\n%s için aranan sinyal isimleri:\n', signalLabel);
        disp(possibleNames);
        fprintf('Bu SimulationOutput içindeki mevcut sinyaller:\n');
        try
            disp(simOut.who);
        catch
            disp('simOut.who okunamadı.');
        end
        error('%s sinyali bulunamadı. To Workspace adını kontrol et.', signalLabel);
    end

    [t, y] = readSignal(sig, simOut, signalLabel);
end


function [t, y] = readSignal(sig, simOut, signalLabel)

    if isa(sig, 'timeseries')
        t = sig.Time;
        y = sig.Data;

    elseif isstruct(sig) && isfield(sig, 'time') && isfield(sig, 'signals')
        t = sig.time;
        y = sig.signals.values;

    elseif isnumeric(sig)
        y = sig;

        if isprop(simOut, 'tout')
            t = simOut.tout;
        else
            t = (0:length(y)-1)';
        end

    else
        error('%s sinyal tipi okunamadı.', signalLabel);
    end

    t = squeeze(t);
    y = squeeze(y);

    t = t(:);
    y = y(:);

    if isempty(t) || isempty(y)
        error('%s sinyali boş geldi.', signalLabel);
    end

    if length(t) ~= length(y)
        if length(t) > 1
            t = linspace(t(1), t(end), length(y))';
        else
            t = (0:length(y)-1)';
        end
    end
end


function tmax = maxTime(t1, t2)
    tmax = max([t1(:); t2(:)]);
end


function centerYaxis(y)
    y = y(:);
    y = y(~isnan(y) & ~isinf(y));

    if isempty(y)
        return;
    end

    ymin = min(y);
    ymax = max(y);

    if abs(ymax - ymin) < 1e-9
        pad = 0.1;
    else
        pad = 0.15 * (ymax - ymin);
    end

    ylim([ymin - pad, ymax + pad]);
end