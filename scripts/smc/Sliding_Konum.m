%% Şekil 8.10 - Kayan Mod Kontrol altında x-y-z konum takibi
clc;

% Zaman vektörü ve tüm sinyaller AYNI kaynaktan (smc_normal) alınmalı
t = smc_normal.tout;

% Kayan Mod Kontrol konum çıkışları
x = getVec(smc_normal.x_out);
y = getVec(smc_normal.y_out);
z = getVec(smc_normal.z_out);

% Referans sinyalleri
x_ref = getVec(smc_normal.x_desired_sliding);
y_ref = getVec(smc_normal.y_desired_sliding);
z_ref = getVec(smc_normal.z_desired_sliding);

% Referanslar sabit veya uzunluk farklıysa zamanla aynı uzunluğa getir
x_ref = makeSameLength(x_ref, t);
y_ref = makeSameLength(y_ref, t);
z_ref = makeSameLength(z_ref, t);

% Grafik
figure('Color','w','Name','Şekil 8.10 Kayan Kipli Kontrol altında x-y-z konum takibi');

%% x ekseni
subplot(3,1,1)
plot(t, x, 'LineWidth', 1.5); hold on;
plot(t, x_ref, '--', 'LineWidth', 1.3);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('x Ekseni Konum Takibi');
legend('x', 'x_{ref}', 'Location', 'best');
% x grafiğini referans etrafında ortala
centerAroundReference(x, x_ref);

%% y ekseni
subplot(3,1,2)
plot(t, y, 'LineWidth', 1.5); hold on;
plot(t, y_ref, '--', 'LineWidth', 1.3);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('y Ekseni Konum Takibi');
legend('y', 'y_{ref}', 'Location', 'best');
% y grafiğini referans etrafında ortala
centerAroundReference(y, y_ref);

%% z ekseni
subplot(3,1,3)
plot(t, z, 'LineWidth', 1.5); hold on;
plot(t, z_ref, '--', 'LineWidth', 1.3);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('z Ekseni Konum Takibi');
legend('z', 'z_{ref}', 'Location', 'best');
% z grafiğini referans etrafında ortala
centerAroundReference(z, z_ref);

sgtitle('Kayan Kipli Kontrol Altında x-y-z Konum Takibi');

% Yüksek çözünürlüklü kaydetmek için
exportgraphics(gcf, 'Sekil_8_10_Kayan_Mod_xyz_konum_takibi.png', 'Resolution', 300);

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
% Eğer v boşsa boş döndür, değilse sütun vektöre çevir
if isempty(v)
    v = [];
else
    v = squeeze(v);
    v = v(:);
end
end

function vout = makeSameLength(vin, t)
if isempty(vin)
    vout = zeros(size(t));
    return;
end
if isscalar(vin)
    vout = vin * ones(size(t));
elseif numel(vin) == numel(t)
    vout = vin(:);
else
    % Uzunluklar farklıysa referansın son değerini sabit kabul et
    vout = vin(end) * ones(size(t));
end
end

function centerAroundReference(signal, ref)
% Her iki girişin de uzunluklarının birbirine uyması beklenir
if isempty(signal) || isempty(ref)
    return;
end
% ref'in son değerini merkez al
ref_val = ref(end);
devs = abs(signal - ref_val);
max_dev = max(devs);
% Sapma çok küçükse grafik boş görünmesin diye minimum aralık ver
if max_dev < 1e-6
    max_dev = max(abs(ref_val)*0.05, 0.1);
end
margin = 1.20;
ylim([ref_val - margin*max_dev, ref_val + margin*max_dev]);
end