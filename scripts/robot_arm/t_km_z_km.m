%% Şekil 8.X - Kütle merkezi değişimi grafiği
clc; close all;

% Simülasyon çıktısı
simOut = out;

% Zaman vektörü
t = simOut.tout;
t = t(:);

% Kütle merkezi sinyalleri
X_KM = getVec(simOut.X_KM);
Z_KM = getVec(simOut.Z_KM);

% Uzunlukları eşitle
[t, X_KM, Z_KM] = makeSameLength(t, X_KM, Z_KM);

% Grafik
figure('Color','w');

plot(t, X_KM, 'LineWidth', 1.8); hold on;
plot(t, Z_KM, 'LineWidth', 1.8);
grid on;

xlabel('Zaman (s)');
ylabel('Kütle merkezi değişimi (m)');
title('Robot Kol ve Yük Etkisiyle Kütle Merkezi Değişimi');
legend('X_{KM}', 'Z_{KM}', 'Location', 'best');

xlim([t(1), t(end)]);
centerYLim([X_KM; Z_KM]);   % grafiği ortalar

% Kaydet
exportgraphics(gcf, 'Sekil_8X_Kutle_Merkezi_Degisimi.png', 'Resolution', 300);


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
        margin = 0.05;
        ylim([ymin - margin, ymax + margin]);
    else
        ymid = (ymax + ymin) / 2;
        yspan = ymax - ymin;
        ylim([ymid - 0.6*yspan, ymid + 0.6*yspan]);
    end
end