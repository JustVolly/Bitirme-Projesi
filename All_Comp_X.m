%% Şekil 8.31 - Denetleyici sonuçlarının özet karşılaştırması
% x ekseni için: normal ve rüzgar bozuculu tüm denetleyiciler
%
% NOT: Bu sinyaller artık Simulink.SimulationOutput objelerinden değil,
% workspace'te zaten hazır bulunan düz (flat) double dizilerinden okunuyor.
% (whos çıktısına göre bu diziler önceden başka bir script tarafından
% çıkarılıp kaydedilmiş durumda.)

clc;
close all;

%% Zaman vektörleri (workspace'te zaten mevcut, isimleri eşliyoruz)
t_smc_w = t_wind;      % 7001x1   - SMC rüzgarlı  (t_smc_w DEĞİL! o, uzunluğu uyuşmayan eski/artık bir değişken)
t_smc_n = t_normal;    % 7001x1   - SMC normal
% t_pid_n, t_pid_w, t_lqr_n, t_lqr_w zaten doğru isimle ve doğru uzunlukta mevcut, dokunmuyoruz.

%% x ekseni çıkışları (workspace'te zaten mevcut, isimleri eşliyoruz)
x_smc_w = x_wind;      % 7001x1
x_smc_n = x_normal;    % 7001x1
% x_pid_n, x_pid_w, x_lqr_n, x_lqr_w zaten doğru isimle ve doğru uzunlukta mevcut, dokunmuyoruz.

%% Referans sinyali
% Referansı normal modelden almak yeterlidir (PID/LQR uzunluğunda, 70001x1)
x_ref = makeSameLength(x_ref, t_pid_n);

%% Uzunluk kontrolü (erken uyarı için)
assert(numel(t_pid_n) == numel(x_pid_n), 't_pid_n / x_pid_n uzunlukları uyuşmuyor!');
assert(numel(t_pid_w) == numel(x_pid_w), 't_pid_w / x_pid_w uzunlukları uyuşmuyor!');
assert(numel(t_lqr_n) == numel(x_lqr_n), 't_lqr_n / x_lqr_n uzunlukları uyuşmuyor!');
assert(numel(t_lqr_w) == numel(x_lqr_w), 't_lqr_w / x_lqr_w uzunlukları uyuşmuyor!');
assert(numel(t_smc_n) == numel(x_smc_n), 't_smc_n / x_smc_n uzunlukları uyuşmuyor!');
assert(numel(t_smc_w) == numel(x_smc_w), 't_smc_w / x_smc_w uzunlukları uyuşmuyor!');

%% Grafik
figure('Color','w','Name','Şekil 8.31 Denetleyici Sonuçlarının Özet Karşılaştırması');
plot(t_pid_n, x_pid_n, '--', 'LineWidth', 1.6); hold on;
plot(t_pid_w, x_pid_w, '--', 'LineWidth', 1.6);
plot(t_lqr_n, x_lqr_n, '--', 'LineWidth', 1.6);
plot(t_lqr_w, x_lqr_w, '--', 'LineWidth', 1.6);
plot(t_smc_n, x_smc_n, '--', 'LineWidth', 1.6);
plot(t_smc_w, x_smc_w, '--', 'LineWidth', 1.6);
plot(t_pid_n, x_ref, '--', 'LineWidth', 1.8);
grid on;
xlabel('Zaman (s)');
ylabel('Konum (m)');
title('Denetleyici Sonuçlarının Özet Karşılaştırması (x Ekseni)');
legend( ...
    'PID Normal', ...
    'PID Rüzgarlı', ...
    'LQR Normal', ...
    'LQR Rüzgarlı', ...
    'Kayan Mod Kontrol Normal', ...
    'Kayan Mod Kontrol Rüzgarlı', ...
    'x_{ref}', ...
    'Location', 'best');

% Eğer rüzgarın uygulandığı aralığı göstermek istersen:
xline(25, ':', 'Rüzgar Başlangıcı', ...
    'LabelVerticalAlignment', 'bottom', ...
    'HandleVisibility','off');
xline(40, ':', 'Rüzgar Bitişi', ...
    'LabelVerticalAlignment', 'bottom', ...
    'HandleVisibility','off');

% Eksen sınırlarını sabit değerlere ayarla
xlim([20 43]);
ylim([0 30]);

% Kaydet
exportgraphics(gcf, 'Sekil_8_31_Ozet_Karsilastirma_X_Ekseni.png', 'Resolution', 300);

%% Yardımcı fonksiyonlar
function vout = makeSameLength(vin, t)
if numel(vin) == 1
    vout = vin * ones(size(t));
elseif numel(vin) == numel(t)
    vout = vin(:);
else
    vout = vin(end) * ones(size(t));
end
end

function setSummaryYlim(signal, refVal)
maxDev = max(abs(signal - refVal));
if maxDev < 1e-6
    maxDev = max(abs(refVal)*0.05, 0.1);
end
margin = 1.20;
ylim([refVal - margin*maxDev, refVal + margin*maxDev]);
end