%% Robot kol grafikleri
clc; close all;

% Simülasyon çıktısı
simOut = out;

% Zaman
t = simOut.tout;
t = t(:);

% Robot kol uç eleman konumları
x_eff = getVec(simOut.efectorx);
z_eff = getVec(simOut.efectorz);

% Uzunlukları eşitle
[t, x_eff, z_eff] = makeSameLength(t, x_eff, z_eff);

% Robot kol açısı
theta_arm = atan2(z_eff, x_eff);

% Referans açı yoksa son değer referans gibi gösterilir
theta_ref = theta_arm(end) * ones(size(theta_arm));

%% Şekil 8.X - Robot kol açı takibi
figure('Color','w');

plot(t, theta_ref, '--', 'LineWidth', 1.8); hold on;
plot(t, theta_arm, 'LineWidth', 1.8);
grid on;

xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('Robot Kol Açı Takibi');
legend('Referans robot kol açısı', 'Gerçek robot kol açısı', 'Location', 'best');

xlim([t(1), t(end)]);
centerYLim([theta_ref; theta_arm]);   % grafiği y ekseninde ortalar

exportgraphics(gcf, 'Sekil_8X_Robot_Kol_Aci_Takibi.png', 'Resolution', 300);


%% Şekil 8.X - Robot kol uç eleman konumu zaman grafiği
figure('Color','w');

plot(t, x_eff, 'LineWidth', 1.8); hold on;
plot(t, z_eff, 'LineWidth', 1.8);
grid on;

xlabel('Zaman (s)');
ylabel('Konum (m)');
title('Robot Kol Uç Eleman Konumu');
legend('X_{effector}', 'Z_{effector}', 'Location', 'best');

xlim([t(1), t(end)]);
centerYLim([x_eff; z_eff]);   % grafiği y ekseninde ortalar

exportgraphics(gcf, 'Sekil_8X_Robot_Kol_Uc_Eleman_Konumu.png', 'Resolution', 300);


%% İsteğe bağlı - Robot kol uç elemanının X-Z düzlemindeki hareketi
figure('Color','w');

plot(x_eff, z_eff, 'LineWidth', 1.8);
grid on;

xlabel('X_{effector} (m)');
ylabel('Z_{effector} (m)');
title('Robot Kol Uç Elemanının X-Z Düzlemindeki Hareketi');

axis equal;
axis padded;

exportgraphics(gcf, 'Sekil_8X_Robot_Kol_XZ_Duzlem_Hareketi.png', 'Resolution', 300);


%% Yardımcı fonksiyonlar
function y = getVec(sig)

    if isa(sig, 'timeseries')
        y = sig.Data;
    elseif isstruct(sig) && isfield(sig, 'signals')
        y = sig.signals.values;
    else
        y = sig;
    end

    y = squeeze(y);
    y = y(:);
end

function varargout = makeSameLength(varargin)

    minLen = inf;

    for i = 1:nargin
        minLen = min(minLen, length(varargin{i}));
    end

    varargout = cell(1, nargin);

    for i = 1:nargin
        temp = varargin{i};
        varargout{i} = temp(1:minLen);
    end
end

function centerYLim(y)

    y = y(:);
    y = y(~isnan(y));

    ymin = min(y);
    ymax = max(y);

    if abs(ymax - ymin) < 1e-9
        margin = 0.1;
        ylim([ymin - margin, ymax + margin]);
    else
        y_mid = (ymax + ymin) / 2;
        y_span = ymax - ymin;
        ylim([y_mid - 0.6*y_span, y_mid + 0.6*y_span]);
    end
end