%% Robot kol açı takibi / açı değişimi grafiği
clc; close all;

% Simülasyon çıktısı
simOut = out;

% Zaman
t = simOut.tout;

% Robot kol uç eleman konumları
x_eff = getVec(simOut.efectorx);
z_eff = getVec(simOut.efectorz);

% Zaman ve veri uzunluklarını eşitle
[t, x_eff, z_eff] = makeSameLength(t, x_eff, z_eff);

% Robot kol açısı
theta_arm = atan2(z_eff, x_eff);

% Eğer robot kol referans açısını biliyorsan buraya gir
% Örnek: x_target = 0.15; z_target = 0.10;
% theta_ref = atan2(z_target, x_target);

% Referans bilinmiyorsa final değeri referans gibi gösterilebilir
theta_ref = theta_arm(end) * ones(size(theta_arm));

% Grafik
figure('Color','w');
plot(t, theta_ref, '--', 'LineWidth', 1.8); hold on;
plot(t, theta_arm, 'LineWidth', 1.8);
grid on;

xlabel('Zaman (s)');
ylabel('Açı (rad)');
title('Robot Kol Açı Değişimi');
legend('Referans robot kol açısı', 'Gerçek robot kol açısı', 'Location', 'best');

xlim([t(1), t(end)]);

% Kaydet
exportgraphics(gcf, 'Sekil_8X_Robot_Kol_Aci_Takibi.png', 'Resolution', 300);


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