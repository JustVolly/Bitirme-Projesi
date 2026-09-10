clc; close all;

% --- phi ---
e_phi_num    = localGetNumeric(out.e_phi);
edot_phi_num = localGetNumeric(out.e_dot_phi);

% --- theta ---
e_theta_num    = localGetNumeric(out.e_theta);
edot_theta_num = localGetNumeric(out.e_dot_theta);

% --- psi ---
e_psi_num    = localGetNumeric(out.e_psi);
edot_psi_num = localGetNumeric(out.e_dot_psi);

%% 1) Phi
figure;
plotPhaseWithArrows(e_phi_num, edot_phi_num, [0 0.4470 0.7410]);
grid on;
xlabel('$e_{\phi}$', 'Interpreter','latex');
ylabel('$\dot{e}_{\phi}$', 'Interpreter','latex');
title('Phase Plane: $e_{\phi}$ vs $\dot{e}_{\phi}$', 'Interpreter','latex');

%% 2) Theta
figure;
plotPhaseWithArrows(e_theta_num, edot_theta_num, [0.8500 0.3250 0.0980]);
grid on;
xlabel('$e_{\theta}$', 'Interpreter','latex');
ylabel('$\dot{e}_{\theta}$', 'Interpreter','latex');
title('Phase Plane: $e_{\theta}$ vs $\dot{e}_{\theta}$', 'Interpreter','latex');

%% 3) Psi
figure;
plotPhaseWithArrows(e_psi_num, edot_psi_num, [0.9290 0.6940 0.1250]);
grid on;
xlabel('$e_{\psi}$', 'Interpreter','latex');
ylabel('$\dot{e}_{\psi}$', 'Interpreter','latex');
title('Phase Plane: $e_{\psi}$ vs $\dot{e}_{\psi}$', 'Interpreter','latex');

%% 4) Hepsi tek figürde
figure; hold on;
h1 = plotPhaseWithArrows(e_phi_num,   edot_phi_num,   [0 0.4470 0.7410]);
h2 = plotPhaseWithArrows(e_theta_num, edot_theta_num, [0.8500 0.3250 0.0980]);
h3 = plotPhaseWithArrows(e_psi_num,   edot_psi_num,   [0.9290 0.6940 0.1250]);

grid on;
xlabel('$e$', 'Interpreter','latex');
ylabel('$\dot{e}$', 'Interpreter','latex');
title('Phase Plane Trajectories', 'Interpreter','latex');
legend([h1 h2 h3], {'$\phi$ channel','$\theta$ channel','$\psi$ channel'}, ...
    'Interpreter','latex', 'Location','best');

%% =========================
% Yardımcı fonksiyonlar
%% =========================

function h = plotPhaseWithArrows(x, y, colorIn)

    x = x(:);
    y = y(:);

    % Sadece ana eğriyi legend'e sok
    h = plot(x, y, 'Color', colorIn, 'LineWidth', 2);
    hold on;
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