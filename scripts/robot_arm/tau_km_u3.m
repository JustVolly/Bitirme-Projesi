%% tau_KM ve U3 karşılaştırması - PID / LQR / SMC
clc; close all;

%% Sabitler
M_drone = 0.468;
M_arm   = 0.300;
M_load  = 0.168;
g       = 9.81;

hold_value = 1;   % yük varsa 1, yoksa 0

M_tot = M_arm + M_load*hold_value;
L_KM  = (M_arm*0.15 + M_load*0.300*hold_value) / M_tot;

%% PID
[t_pid, U3_pid] = readTimeSeriesSafe(out_pid.U3_out, out_pid.tout);
[tau_t_pid, tauKM_pid] = readTauOrCompute(out_pid, 'tau_km', 'efectorx', 'efectorz', ...
    M_tot, L_KM, M_drone, g);
[t_pid_c, U3_pid_c, tauKM_pid_c] = alignSignals(t_pid, U3_pid, tau_t_pid, tauKM_pid);

%% LQR
[t_lqr, U3_lqr] = readTimeSeriesSafe(out_lqr.U3_out, out_lqr.tout);
[tau_t_lqr, tauKM_lqr] = readTauOrCompute(out_lqr, 'tau_km', 'efectorx', 'efectorz', ...
    M_tot, L_KM, M_drone, g);
[t_lqr_c, U3_lqr_c, tauKM_lqr_c] = alignSignals(t_lqr, U3_lqr, tau_t_lqr, tauKM_lqr);

%% SMC
[t_smc, U3_smc] = readTimeSeriesSafe(out_smc.U3, out_smc.tout);
[tau_t_smc, tauKM_smc] = readTauOrCompute(out_smc, 'tau_km', 'efectorx', 'efectorz', ...
    M_tot, L_KM, M_drone, g);
[t_smc_c, U3_smc_c, tauKM_smc_c] = alignSignals(t_smc, U3_smc, tau_t_smc, tauKM_smc);

%% Ortak en büyük zaman
t_end = max([t_pid_c(end), t_lqr_c(end), t_smc_c(end)]);

%% Grafik
figure('Color','w','Position',[100 100 1200 850]);
set(gcf,'Toolbar','none');

tl = tiledlayout(3,1);
tl.TileSpacing = 'compact';
tl.Padding = 'compact';

%% PID subplot
nexttile;
h1 = plot(t_pid_c, tauKM_pid_c, '--', 'LineWidth', 1.6); hold on;
h2 = plot(t_pid_c, U3_pid_c, 'LineWidth', 1.6);
grid on;
xlabel('Zaman (s)');
ylabel('Moment (N·m)');
title('PID Denetleyicisi');
legend([h1 h2], '\tau_{KM}', 'U_3', 'Location', 'best');
xlim([0 t_end]);                 % soldan 0'dan başlasın
centerPlotY(tauKM_pid_c, U3_pid_c);   % veriye göre ortala

%% LQR subplot
nexttile;
h1 = plot(t_lqr_c, tauKM_lqr_c, '--', 'LineWidth', 1.6); hold on;
h2 = plot(t_lqr_c, U3_lqr_c, 'LineWidth', 1.6);
grid on;
xlabel('Zaman (s)');
ylabel('Moment (N·m)');
title('LQR Denetleyicisi');
legend([h1 h2], '\tau_{KM}', 'U_3', 'Location', 'best');
xlim([0 t_end]);
centerPlotY(tauKM_lqr_c, U3_lqr_c);

%% SMC subplot
nexttile;
h1 = plot(t_smc_c, tauKM_smc_c, '--', 'LineWidth', 1.6); hold on;
h2 = plot(t_smc_c, U3_smc_c, 'LineWidth', 1.6);
grid on;
xlabel('Zaman (s)');
ylabel('Moment (N·m)');
title('Kayan Mod Kontrol Denetleyicisi');
legend([h1 h2], '\tau_{KM}', 'U_3', 'Location', 'best');
xlim([0 t_end]);
centerPlotY(tauKM_smc_c, U3_smc_c);

%% Kaydet
exportgraphics(gcf, 'Sekil_tauKM_U3_PID_LQR_SMC.png', 'Resolution', 300);

%% ================= YARDIMCI FONKSİYONLAR =================

function [t, y] = readTimeSeriesSafe(sig, tout)

    if isa(sig, 'timeseries')
        t = sig.Time;
        y = sig.Data;

    elseif isstruct(sig) && isfield(sig, 'time') && isfield(sig, 'signals')
        t = sig.time;
        y = sig.signals.values;

    elseif isstruct(sig) && isfield(sig, 'signals')
        y = sig.signals.values;
        t = tout;

    else
        y = sig;
        t = tout;
    end

    t = squeeze(t);
    y = squeeze(y);

    t = t(:);
    y = y(:);

    if isempty(y)
        error('Sinyal boş geldi.');
    end

    if isempty(t)
        t = linspace(0, length(y)-1, length(y))';
    end

    if length(t) ~= length(y)
        t = linspace(t(1), t(end), length(y))';
    end
end

function [t_tau, tauKM] = readTauOrCompute(simOut, tauName, xEffName, zEffName, ...
    M_tot, L_KM, M_drone, g)

    try
        [t_tau, tauKM] = readTimeSeriesSafe(simOut.(tauName), simOut.tout);

        if ~isempty(tauKM)
            return;
        end
    catch
    end

    [t_x, x_eff] = readTimeSeriesSafe(simOut.(xEffName), simOut.tout);
    [t_z, z_eff] = readTimeSeriesSafe(simOut.(zEffName), simOut.tout);

    [t_tau, x_eff, z_eff] = alignSignals(t_x, x_eff, t_z, z_eff);

    theta_arm = atan2(z_eff, x_eff);
    X_KM = (M_tot * L_KM .* sin(theta_arm)) ./ (M_drone + M_tot);
    tauKM = M_tot * g .* X_KM;
end

function [t_common, y1_i, y2_i] = alignSignals(t1, y1, t2, y2)

    t1 = t1(:); y1 = y1(:);
    t2 = t2(:); y2 = y2(:);

    t_start = max([t1(1), t2(1)]);
    t_finish = min([t1(end), t2(end)]);

    n = min([length(t1), length(t2)]);
    t_common = linspace(t_start, t_finish, n)';

    y1_i = interp1(t1, y1, t_common, 'linear', 'extrap');
    y2_i = interp1(t2, y2, t_common, 'linear', 'extrap');
end

function centerPlotY(sig1, sig2)
    y = [sig1(:); sig2(:)];
    ymin = min(y);
    ymax = max(y);

    if ymin == ymax
        pad = max(abs(ymin)*0.1, 0.01);
        ylim([ymin-pad ymax+pad]);
        return;
    end

    yrange = ymax - ymin;
    pad = 0.10 * yrange;   % %10 boşluk
    ylim([ymin-pad ymax+pad]);
end