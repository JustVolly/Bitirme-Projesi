clc; close all;

% --- phi ---
e_phi_num    = localGetNumeric(out.e_phi);
edot_phi_num = localGetNumeric(out.e_dot_phi);
t_phi        = localGetTime(out.e_phi);

% --- theta ---
e_theta_num    = localGetNumeric(out.e_theta);
edot_theta_num = localGetNumeric(out.e_dot_theta);
t_theta        = localGetTime(out.e_theta);

% --- psi ---
e_psi_num    = localGetNumeric(out.e_psi);
edot_psi_num = localGetNumeric(out.e_dot_psi);
t_psi        = localGetTime(out.e_psi);

%% =========================
% PHASE PLANES
%% =========================

% Phi
figure;
plotPhaseStartEnd(e_phi_num, edot_phi_num, [0 0.4470 0.7410]);
xlabel('$e_{\phi}$', 'Interpreter','latex');
ylabel('$\dot{e}_{\phi}$', 'Interpreter','latex');
title('Phase Plane: $e_{\phi}$ vs $\dot{e}_{\phi}$', 'Interpreter','latex');
grid on;

% Theta
figure;
plotPhaseStartEnd(e_theta_num, edot_theta_num, [0.8500 0.3250 0.0980]);
xlabel('$e_{\theta}$', 'Interpreter','latex');
ylabel('$\dot{e}_{\theta}$', 'Interpreter','latex');
title('Phase Plane: $e_{\theta}$ vs $\dot{e}_{\theta}$', 'Interpreter','latex');
grid on;

% Psi
figure;
plotPhaseStartEnd(e_psi_num, edot_psi_num, [0.9290 0.6940 0.1250]);
xlabel('$e_{\psi}$', 'Interpreter','latex');
ylabel('$\dot{e}_{\psi}$', 'Interpreter','latex');
title('Phase Plane: $e_{\psi}$ vs $\dot{e}_{\psi}$', 'Interpreter','latex');
grid on;

% Hepsi tek figürde
figure; hold on;
h1 = plotPhaseStartEnd(e_phi_num,   edot_phi_num,   [0 0.4470 0.7410]);
h2 = plotPhaseStartEnd(e_theta_num, edot_theta_num, [0.8500 0.3250 0.0980]);
h3 = plotPhaseStartEnd(e_psi_num,   edot_psi_num,   [0.9290 0.6940 0.1250]);

xlabel('$e$', 'Interpreter','latex');
ylabel('$\dot{e}$', 'Interpreter','latex');
title('Phase Plane Trajectories', 'Interpreter','latex');
legend([h1 h2 h3], {'$\phi$ channel','$\theta$ channel','$\psi$ channel'}, ...
    'Interpreter','latex', 'Location','best');
grid on;

%% =========================
% TIME HISTORIES
%% =========================

% Phi
rho_phi = sqrt(e_phi_num.^2 + edot_phi_num.^2);

figure;
subplot(3,1,1)
plot(t_phi, e_phi_num, 'LineWidth', 1.6);
grid on;
ylabel('$e_{\phi}$','Interpreter','latex');
title('Roll Channel Convergence','Interpreter','latex');

subplot(3,1,2)
plot(t_phi, edot_phi_num, 'LineWidth', 1.6);
grid on;
ylabel('$\dot{e}_{\phi}$','Interpreter','latex');

subplot(3,1,3)
plot(t_phi, rho_phi, 'LineWidth', 1.6);
grid on;
xlabel('Time (s)');
ylabel('$\rho_{\phi}$','Interpreter','latex');

% Theta
rho_theta = sqrt(e_theta_num.^2 + edot_theta_num.^2);

figure;
subplot(3,1,1)
plot(t_theta, e_theta_num, 'LineWidth', 1.6);
grid on;
ylabel('$e_{\theta}$','Interpreter','latex');
title('Pitch Channel Convergence','Interpreter','latex');

subplot(3,1,2)
plot(t_theta, edot_theta_num, 'LineWidth', 1.6);
grid on;
ylabel('$\dot{e}_{\theta}$','Interpreter','latex');

subplot(3,1,3)
plot(t_theta, rho_theta, 'LineWidth', 1.6);
grid on;
xlabel('Time (s)');
ylabel('$\rho_{\theta}$','Interpreter','latex');

% Psi
rho_psi = sqrt(e_psi_num.^2 + edot_psi_num.^2);

figure;
subplot(3,1,1)
plot(t_psi, e_psi_num, 'LineWidth', 1.6);
grid on;
ylabel('$e_{\psi}$','Interpreter','latex');
title('Yaw Channel Convergence','Interpreter','latex');

subplot(3,1,2)
plot(t_psi, edot_psi_num, 'LineWidth', 1.6);
grid on;
ylabel('$\dot{e}_{\psi}$','Interpreter','latex');

subplot(3,1,3)
plot(t_psi, rho_psi, 'LineWidth', 1.6);
grid on;
xlabel('Time (s)');
ylabel('$\rho_{\psi}$','Interpreter','latex');

%% =========================
% Yardımcı fonksiyonlar
%% =========================

function h = plotPhaseStartEnd(x, y, colorIn)

    x = x(:);
    y = y(:);

    % Ana eğri
    h = plot(x, y, 'Color', colorIn, 'LineWidth', 2);
    hold on;

    % Eksen çizgileri
    xline(0, '--k', 'HandleVisibility','off');
    yline(0, '--k', 'HandleVisibility','off');

    % Orijin
    plot(0, 0, 'kx', 'MarkerSize', 10, 'LineWidth', 1.5, 'HandleVisibility','off');

    % Başlangıç noktası
    plot(x(1), y(1), 'o', ...
        'MarkerSize', 7, ...
        'MarkerFaceColor', [0 0.6 0], ...
        'MarkerEdgeColor', [0 0.4 0], ...
        'HandleVisibility','off');

    % Bitiş noktası
    plot(x(end), y(end), 's', ...
        'MarkerSize', 7, ...
        'MarkerFaceColor', [0.85 0 0], ...
        'MarkerEdgeColor', [0.5 0 0], ...
        'HandleVisibility','off');
end

function x = localGetNumeric(sig)

    if isa(sig, 'timeseries')
        x = sig.Data;

    elseif isstruct(sig)
        if isfield(sig,'signals') && isfield(sig.signals,'values')
            x = sig.signals.values;
        elseif isfield(sig,'Data')
            x = sig.Data;
        else
            error('Structure format taninamadi.');
        end

    elseif isnumeric(sig)
        x = sig;

    else
        error('Desteklenmeyen veri tipi.');
    end

    x = squeeze(x);
    x = double(x(:));
end

function t = localGetTime(sig)

    if isa(sig, 'timeseries')
        t = sig.Time(:);

    elseif isstruct(sig) && isfield(sig,'time')
        t = sig.time(:);

    else
        error('Zaman bilgisi okunamadi.');
    end

    t = double(t(:));
end